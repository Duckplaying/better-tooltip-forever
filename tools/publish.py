#!/usr/bin/env python3
"""Publish a released version: git tag here, CurseForge upload from GitHub Actions.

    python3 -I tools/publish.py            check only: nothing is written or uploaded
    python3 -I tools/publish.py release    commit, tag v<version> and push (this triggers the upload)
    python3 -I tools/publish.py upload     upload to CurseForge (run by .github/workflows/curseforge.yml)

The version is the one in the .toc. What is uploaded is releases/<version>.zip
with changelogs/<version>.txt. The token comes from CF_API_TOKEN, or from
~/.config/btf/curseforge_token; it is never written to the repository.
"""
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
import uuid
import zipfile

API = "https://wow.curseforge.com/api/"
ADDON = "BetterTooltipForever"
TOKEN_FILE = "~/.config/btf/curseforge_token"
# the repository is public: only these are ever added (.gitignore says the same)
PUBLISHED = [".gitignore", ".github", ADDON, "changelogs", "tools/publish.py", "tools/curseforge.json"]


class PublishError(Exception):
    pass


def read_text(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def toc_field(toc, name):
    found = re.search(r"^## %s:[ \t]*(\S+)" % re.escape(name), toc, re.M)
    if not found:
        raise PublishError("the .toc has no '## %s:' line" % name)
    return found.group(1)


def load(root):
    """Everything a release needs, checked against each other."""
    toc = read_text(os.path.join(root, ADDON, ADDON + ".toc"))
    version = toc_field(toc, "Version")
    info = {"version": version, "interface": toc_field(toc, "Interface"), "tag": "v" + version,
            "zip": os.path.join(root, "releases", "%s.zip" % version),
            "changelog": os.path.join(root, "changelogs", version + ".txt")}
    for key in ("zip", "changelog"):
        if not os.path.isfile(info[key]):
            raise PublishError("missing " + os.path.relpath(info[key], root))
    if "TODO" in read_text(info["changelog"]):
        raise PublishError("changelogs/%s.txt still has TODO lines" % version)
    check_zip(root, info["zip"])
    info.update(json.loads(read_text(os.path.join(root, "tools", "curseforge.json"))))
    return info


def check_zip(root, path):
    """The zip must hold exactly the addon folder as it is now."""
    on_disk = {}
    for folder, _dirs, files in os.walk(os.path.join(root, ADDON)):
        for name in files:
            full = os.path.join(folder, name)
            with open(full, "rb") as fh:
                on_disk[os.path.relpath(full, root).replace(os.sep, "/")] = fh.read()
    with zipfile.ZipFile(path) as z:
        zipped = {n: z.read(n) for n in z.namelist() if not n.endswith("/")}
    differing = sorted(n for n in set(on_disk) | set(zipped) if on_disk.get(n) != zipped.get(n))
    if differing:
        raise PublishError("%s does not match the addon folder: %s" % (os.path.basename(path), ", ".join(differing[:5])))


def require_project(info):
    if not isinstance(info.get("project_id"), int):
        raise PublishError("tools/curseforge.json has no project_id yet")


def token():
    value = os.environ.get("CF_API_TOKEN", "").strip()
    path = os.path.expanduser(TOKEN_FILE)
    if not value and os.path.isfile(path):
        value = read_text(path).strip()
    if not value:
        raise PublishError("no CurseForge token (CF_API_TOKEN, or %s)" % TOKEN_FILE)
    return value


def call(request):
    try:
        with urllib.request.urlopen(request, timeout=120) as reply:
            return json.load(reply)
    except urllib.error.HTTPError as err:
        raise PublishError("CurseForge answered %s: %s" % (err.code, err.read()[:400].decode("utf-8", "replace")))
    except urllib.error.URLError as err:
        raise PublishError("cannot reach CurseForge: %s" % err.reason)


def game_version_id(versions, interface):
    ids = [v["id"] for v in versions if str(v.get("apiVersion")) == interface]
    if len(ids) != 1:
        raise PublishError("CurseForge has %d game versions for interface %s, expected 1" % (len(ids), interface))
    return ids[0]


def multipart(metadata, filename, data):
    boundary = uuid.uuid4().hex
    head = ('--{b}\r\nContent-Disposition: form-data; name="metadata"\r\n\r\n{m}\r\n'
            '--{b}\r\nContent-Disposition: form-data; name="file"; filename="{f}"\r\n'
            'Content-Type: application/zip\r\n\r\n').format(b=boundary, m=json.dumps(metadata), f=filename)
    body = head.encode("utf-8") + data + ("\r\n--%s--\r\n" % boundary).encode("ascii")
    return "multipart/form-data; boundary=" + boundary, body


def authorize(info, api=API):
    """Headers for the API and CurseForge's id of the .toc's interface; fails on a bad token."""
    headers = {"X-Api-Token": token(), "User-Agent": "addon-publish/1.0"}
    versions = call(urllib.request.Request(api + "game/versions", headers=headers))
    return headers, game_version_id(versions, info["interface"])


def upload(info, api=API):
    require_project(info)
    headers, game_version = authorize(info, api)
    metadata = {
        "displayName": info["version"],          # without it CurseForge shows the file name, ".zip" and all
        "changelog": read_text(info["changelog"]),
        "changelogType": "markdown",
        "gameVersions": [game_version],
        "releaseType": info.get("release_type", "release"),
        "isMarkedForManualRelease": bool(info.get("manual_release")),
    }
    with open(info["zip"], "rb") as fh:
        content_type, body = multipart(metadata, os.path.basename(info["zip"]), fh.read())
    headers["Content-Type"] = content_type
    url = "%sprojects/%d/upload-file" % (api, info["project_id"])
    return call(urllib.request.Request(url, data=body, headers=headers))["id"]


def git(root, *args):
    done = subprocess.run(["git", "-C", root] + list(args), capture_output=True, text=True)
    if done.returncode:
        raise PublishError("git %s failed: %s" % (args[0], done.stderr.strip()))
    return done.stdout.strip()


def release(root, info):
    require_project(info)
    if git(root, "ls-remote", "--tags", "origin", info["tag"]):
        raise PublishError("%s is already published" % info["tag"])
    git(root, "add", "-A", "--", *PUBLISHED)
    git(root, "add", "-f", "--", os.path.relpath(info["zip"], root))
    if git(root, "status", "--porcelain", "--untracked-files=no"):
        git(root, "commit", "-m", "Release " + info["version"])
    git(root, "tag", "-f", info["tag"])
    git(root, "push", "--atomic", "origin", "HEAD:main", info["tag"])


def main(argv, root):
    command = argv[0] if argv else "check"
    if command not in ("check", "release", "upload") or len(argv) > 1:
        print(__doc__)
        return 1
    try:
        info = load(root)
        if command == "upload":
            ref = os.environ.get("GITHUB_REF_NAME")
            if ref and ref != info["tag"]:
                raise PublishError("tag %s does not match the .toc version %s" % (ref, info["version"]))
            print("uploaded %s: CurseForge file id %s" % (os.path.basename(info["zip"]), upload(info)))
        elif command == "release":
            release(root, info)
            print("pushed %s: GitHub Actions uploads it to CurseForge" % info["tag"])
        else:
            print("version %s, interface %s: zip and changelog are ready" % (info["version"], info["interface"]))
            require_project(info)
            print("project %d, release type %s, manual release %s"
                  % (info["project_id"], info.get("release_type", "release"), bool(info.get("manual_release"))))
            print("token accepted by CurseForge, game version id %d" % authorize(info)[1])
    except PublishError as err:
        print("FAILED: %s" % err)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:], os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
