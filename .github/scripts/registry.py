#!/usr/bin/env python3
"""Query GHCR without mistaking registry/auth failures for an absent image."""
import base64
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request


def manifest_exists(owner, name, tag, username, password):
    scope = f"repository:{owner}/{name}:pull"
    query = urllib.parse.urlencode({"service": "ghcr.io", "scope": scope})
    credentials = base64.b64encode(f"{username}:{password}".encode()).decode()
    request = urllib.request.Request(
        f"https://ghcr.io/token?{query}", headers={"Authorization": f"Basic {credentials}"}
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        token = json.load(response)["token"]
    url = f"https://ghcr.io/v2/{owner}/{name}/manifests/{tag}"
    request = urllib.request.Request(url, headers={
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json, application/vnd.docker.distribution.manifest.list.v2+json",
    })
    try:
        with urllib.request.urlopen(request, timeout=30):
            return True
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return False
        raise


if __name__ == "__main__":
    try:
        owner, name = os.environ["GITHUB_REPOSITORY"].lower().split("/")
        print(str(manifest_exists(owner, name, sys.argv[1], os.environ["GITHUB_ACTOR"], os.environ["GH_TOKEN"])).lower())
    except Exception as error:
        print(f"Registry lookup failed: {error}", file=sys.stderr)
        sys.exit(1)
