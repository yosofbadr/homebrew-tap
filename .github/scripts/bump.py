#!/usr/bin/env python3
"""Update every formula and cask to the latest GitHub release and its checksum."""
from __future__ import annotations

import hashlib
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOKEN = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")


def latest_version(repo: str) -> str:
    request = urllib.request.Request(
        f"https://api.github.com/repos/yosofbadr/{repo}/releases/latest",
        headers={
            "Accept": "application/vnd.github+json",
            "User-Agent": "yosofbadr-homebrew-tap",
            **({"Authorization": f"Bearer {TOKEN}"} if TOKEN else {}),
        },
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        tag = json.load(response)["tag_name"]
    return tag.removeprefix("v")


def sha256(url: str) -> str:
    digest = hashlib.sha256()
    request = urllib.request.Request(url, headers={"User-Agent": "yosofbadr-homebrew-tap"})
    with urllib.request.urlopen(request, timeout=120) as response:
        while chunk := response.read(1 << 20):
            digest.update(chunk)
    return digest.hexdigest()


def newer(version: str, current: str) -> bool:
    numbers = lambda text: tuple(int(part) for part in re.findall(r"\d+", text)[:3])
    return numbers(version) > numbers(current)


def sub(text: str, pattern: str, replacement: str, count: int = 1) -> str:
    updated, found = re.subn(pattern, replacement, text, count=count, flags=re.M)
    if found != count:
        raise RuntimeError(f"expected {count} match for {pattern!r}, found {found}")
    return updated


def bump_quackless(version: str) -> str | None:
    path = ROOT / "Formula/quackless.rb"
    text = path.read_text()
    current = re.search(r"/download/v([^/]+)/quackless-", text)
    if not current:
        raise RuntimeError("cannot read the Quackless version")
    if not newer(version, current.group(1)):
        return None
    url = f"https://github.com/yosofbadr/quackless/releases/download/v{version}/quackless-{version}-src.tar.gz"
    digest = sha256(url)
    text = sub(
        text,
        r'url "https://github\.com/yosofbadr/quackless/releases/download/v[^/]+/quackless-[^/]+-src\.tar\.gz"',
        f'url "{url}"',
    )
    text = sub(
        text,
        r'(url "https://github\.com/yosofbadr/quackless/[^\n]*\n  sha256 ")[0-9a-f]{64}(")',
        rf'\g<1>{digest}\g<2>',
    )
    path.write_text(text)
    return version


def bump_frameharbor_formula(version: str) -> str | None:
    path = ROOT / "Formula/frameharbor.rb"
    text = path.read_text()
    current = re.search(r'version "([^"]+)"', text)
    if not current:
        raise RuntimeError("cannot read the FrameHarbor formula version")
    if not newer(version, current.group(1)):
        return None
    arm = f"https://github.com/yosofbadr/frameharbor/releases/download/v{version}/frameharbor-{version}-macos-arm64.tar.gz"
    source = f"https://github.com/yosofbadr/frameharbor/archive/refs/tags/v{version}.tar.gz"
    digests = [sha256(arm), sha256(source)]
    text = sub(text, r'version "[^"]+"', f'version "{version}"')
    text = sub(
        text,
        r'releases/download/v[^/]+/frameharbor-[^-]+-macos-arm64\.tar\.gz',
        f'releases/download/v{version}/frameharbor-{version}-macos-arm64.tar.gz',
    )
    text = sub(text, r'archive/refs/tags/v[^/]+\.tar\.gz', f'archive/refs/tags/v{version}.tar.gz')
    pending = iter(digests)
    text, found = re.subn(r'(?<=sha256 ")[0-9a-f]{64}(?=")', lambda _: next(pending), text)
    if found != 2:
        raise RuntimeError(f"expected 2 checksums in FrameHarbor formula, found {found}")
    path.write_text(text)
    return version


def bump_cask(path: Path, repo: str, asset: str, version: str) -> str | None:
    text = path.read_text()
    current = re.search(r'version "([^"]+)"', text)
    if not current:
        raise RuntimeError(f"cannot read the {path.name} version")
    if not newer(version, current.group(1)):
        return None
    url = f"https://github.com/yosofbadr/{repo}/releases/download/v{version}/{asset.format(version=version)}"
    digest = sha256(url)
    text = sub(text, r'version "[^"]+"', f'version "{version}"')
    text = sub(text, r'sha256 "[0-9a-f]{64}"', f'sha256 "{digest}"')
    path.write_text(text)
    return version


def main() -> int:
    dry_run = "--dry-run" in sys.argv
    before = {
        path: path.read_text()
        for folder in ("Formula", "Casks")
        for path in (ROOT / folder).glob("*.rb")
    }
    jobs = [
        ("quackless", lambda v: bump_quackless(v)),
        (
            "quackless",
            lambda v: bump_cask(ROOT / "Casks/quackless.rb", "quackless", "Quackless-{version}-macos.zip", v),
        ),
        ("frameharbor", lambda v: bump_frameharbor_formula(v)),
        (
            "frameharbor",
            lambda v: bump_cask(ROOT / "Casks/frameharbor.rb", "frameharbor", "FrameHarbor-{version}.zip", v),
        ),
        ("tinyclip", lambda v: bump_cask(ROOT / "Casks/tinyclip.rb", "tinyclip", "TinyClip-{version}.zip", v)),
    ]
    releases: dict[str, str] = {}
    failed = False
    for repo, job in jobs:
        try:
            if repo not in releases:
                releases[repo] = latest_version(repo)
            updated = job(releases[repo])
            if updated:
                print(f"updated {repo} to {updated}")
            else:
                print(f"{repo} is already up to date ({releases[repo]})")
        except Exception as error:  # noqa: BLE001 - one missing asset must not block the rest
            print(f"failed to update {repo}: {error}", file=sys.stderr)
            failed = True
    if dry_run:
        for path, text in before.items():
            path.write_text(text)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
