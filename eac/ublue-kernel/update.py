"""Point sources.json at Universal Blue's newest "ogc" kernel.

Run from the flake's root: python3 eac/ublue-kernel/update.py
Then rebuild with `nh os boot` (not switch) and reboot.

Adapted from https://github.com/hilorioze/nixos-dotfiles (MIT, (c) hilorioze).
"""

import json
import re
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any

SOURCES_PATH = Path(__file__).with_name("sources.json")

REGISTRY_URL = "https://ghcr.io"
IMAGE = "ublue-os/akmods"
TAG_PATTERN = re.compile(r"ogc-\d+-(.+\.x86_64)")


def open_registry_url(url: str) -> Any:
    request = urllib.request.Request(url, headers={"Accept": "application/vnd.oci.image.manifest.v1+json"})
    # ghcr wants any token even for public images; the storage it redirects to wants none
    request.add_unredirected_header("Authorization", "Bearer QQ==")
    return urllib.request.urlopen(request)


def fetch_tags() -> set[str]:
    tags: set[str] = set()
    url: str | None = f"{REGISTRY_URL}/v2/{IMAGE}/tags/list?n=1000"
    while url:
        with open_registry_url(url) as response:
            tags |= set(json.load(response)["tags"])
            next_page = re.search(r"<(.+?)>", response.headers.get("Link", ""))
        url = urllib.parse.urljoin(REGISTRY_URL, next_page[1]) if next_page else None
    return tags


def kernel_version(tag: str) -> str:
    return TAG_PATTERN.sub(r"\1", tag)


def version_numbers(tag: str) -> list[int]:
    return [int(number) for number in re.findall(r"\d+", kernel_version(tag))]


def main() -> None:
    tag = max(filter(TAG_PATTERN.fullmatch, fetch_tags()), key=version_numbers)

    with open_registry_url(f"{REGISTRY_URL}/v2/{IMAGE}/manifests/{tag}") as response:
        (layer,) = json.load(response)["layers"]

    sources = {
        "kernel": {
            "version": kernel_version(tag),
            "layerDigest": layer["digest"].removeprefix("sha256:"),
        }
    }

    SOURCES_PATH.write_text(json.dumps(sources, indent=2) + "\n")
    print(f"ublue kernel: {sources['kernel']['version']}")


if __name__ == "__main__":
    main()
