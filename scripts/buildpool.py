"""Verify published Buildpool releases and render the Homebrew formula."""

from __future__ import annotations

import json
import re
import sys
import tempfile
from pathlib import Path

# The workflow runs Python in isolated mode and checks code out from the base.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import landfall

REPO = "pecheriere/buildpool"
WORKFLOW = f"https://github.com/{REPO}/.github/workflows/release.yml"
SIGNERS = Path(__file__).resolve().parent.parent / "buildpool-release-signers"
NUMBER = r"(?:0|[1-9][0-9]*)"
VERSION = re.compile(rf"({NUMBER})\.({NUMBER})\.({NUMBER})")
FORMULA = "Formula/buildpool.rb"
PLATFORMS = ("macos-arm64", "linux-amd64", "linux-arm64")


class BuildpoolError(Exception):
    pass


class UntrustedTag(BuildpoolError):
    pass


def version_key(version: str) -> tuple[int, ...]:
    match = VERSION.fullmatch(version)
    if match is None:
        raise BuildpoolError(f"invalid stable version: {version}")
    return tuple(int(part) for part in match.groups())


def release_version(release: dict) -> str | None:
    tag = release.get("tag_name", "")
    if release.get("draft") is not False or release.get("prerelease") is not False or not tag.startswith("v"):
        return None
    try:
        version_key(tag[1:])
    except BuildpoolError:
        return None
    return tag[1:]


def gh_json(endpoint: str, *args: str):
    return json.loads(landfall.run(["gh", "api", "--hostname", "github.com", *args, endpoint], f"looking up {endpoint}"))


def stable_versions() -> list[str]:
    pages = gh_json(f"repos/{REPO}/releases?per_page=100", "--paginate", "--slurp")
    versions = (release_version(release) for page in pages for release in page)
    return sorted({version for version in versions if version is not None}, key=version_key, reverse=True)


def verify_tag(version: str) -> str:
    ref = f"refs/tags/v{version}"
    with tempfile.TemporaryDirectory() as tmp:
        landfall.git(Path(tmp), "init", "--bare", "-q")
        landfall.git(Path(tmp), "fetch", "-q", "--no-tags", "--depth=1",
                     f"https://github.com/{REPO}.git", f"+{ref}:{ref}")
        if landfall.git(Path(tmp), "cat-file", "-t", ref).strip() != b"tag":
            raise UntrustedTag(f"v{version} is a lightweight tag")
        raw = landfall.git(Path(tmp), "cat-file", "tag", ref)
        try:
            commit, _, _ = landfall.split_tag(raw, version)
            landfall.git(Path(tmp), "-c", "gpg.format=ssh",
                         "-c", f"gpg.ssh.allowedSignersFile={SIGNERS}", "verify-tag", ref)
        except landfall.LandfallError as exc:
            raise UntrustedTag(f"v{version} does not have a trusted release tag signature") from exc
        return commit


def filenames(version: str) -> dict[str, str]:
    return {platform: f"buildpool-{version}-{platform}.tar.gz" for platform in PLATFORMS}


def checksums(text: str, version: str) -> dict[str, str]:
    expected = filenames(version)
    found = {}
    for line in text.splitlines():
        match = re.fullmatch(r"([0-9a-f]{64})  ([A-Za-z0-9._-]+)", line)
        if not match or match[2] not in expected.values() or match[2] in found:
            raise BuildpoolError("unexpected or duplicate entry in SHA256SUMS")
        found[match[2]] = match[1]
    if set(found) != set(expected.values()):
        raise BuildpoolError("SHA256SUMS does not contain all Buildpool archives")
    return {platform: found[name] for platform, name in expected.items()}


def verified_checksums(version: str) -> dict[str, str]:
    release = gh_json(f"repos/{REPO}/releases/tags/v{version}")
    if release_version(release) != version:
        raise BuildpoolError(f"v{version} is not a published stable release")
    commit = verify_tag(version)
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "SHA256SUMS"
        landfall.run(["gh", "release", "download", f"v{version}", "--repo", REPO,
                      "--pattern", path.name, "--dir", tmp], f"downloading v{version} checksums")
        ref = f"refs/tags/v{version}"
        landfall.run(["gh", "attestation", "verify", str(path), f"--repo={REPO}",
                      f"--cert-identity={WORKFLOW}@{ref}", f"--source-ref={ref}",
                      f"--source-digest={commit}", "--deny-self-hosted-runners"],
                     f"verifying v{version} checksums")
        return checksums(path.read_text(encoding="ascii"), version)


def render(version: str) -> bytes:
    version_key(version)
    sums = verified_checksums(version)
    assets = filenames(version)
    url = f"https://github.com/{REPO}/releases/download/v{version}"
    return f'''class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/{REPO}"
  version "{version}"

  on_macos do
    depends_on arch: :arm64
    url "{url}/{assets["macos-arm64"]}"
    sha256 "{sums["macos-arm64"]}"
  end

  on_linux do
    on_arm do
      url "{url}/{assets["linux-arm64"]}"
      sha256 "{sums["linux-arm64"]}"
    end
    on_intel do
      url "{url}/{assets["linux-amd64"]}"
      sha256 "{sums["linux-amd64"]}"
    end
  end

  def install
    bin.install "buildpool"
  end

  test do
    assert_match "Run commands on the first available compatible worker", shell_output("#{{bin}}/buildpool --help")
    assert_match "Run the persistent HTTP controller", shell_output("#{{bin}}/buildpool serve --help")
  end
end
'''.encode()


def check_floor(version: str, new: bytes, base: bytes | None, history: list[str]) -> None:
    current = version_key(version)
    if base is not None and new != base and current <= version_key(landfall.decoded_version(base, FORMULA)):
        raise BuildpoolError("Buildpool must advance to a newer release")
    if any(current < version_key(previous) for previous in history):
        raise BuildpoolError(f"the tap has already shipped a release newer than {version}")


def update() -> None:
    existing = landfall.formula_at(Path("."), "HEAD", FORMULA)
    installed = landfall.decoded_version(existing, FORMULA) if existing is not None else None
    for version in stable_versions():
        # The base commit already verified the exact formula of this version.
        if version == installed:
            return
        try:
            formula = render(version)
        except UntrustedTag as exc:
            print(f"warning: skipping {exc}", file=sys.stderr)
            continue
        check_floor(version, formula, existing, landfall.history(Path("."), "HEAD", FORMULA))
        Path(FORMULA).write_bytes(formula)
        print(version)
        return


def check_tree(change: Path, base: Path, offline: bool) -> None:
    modes = landfall.tree_modes(change, "HEAD")
    previous = landfall.formula_at(base, "HEAD", FORMULA)
    mode = modes.get(FORMULA)
    if mode is None and previous is None:
        return
    if mode != "100644":
        raise BuildpoolError(f"{FORMULA} must be a regular file")
    actual = landfall.formula_at(change, "HEAD", FORMULA)
    if offline and actual == previous:
        return
    assert actual is not None
    version = landfall.decoded_version(actual, FORMULA)
    check_floor(version, actual, previous, landfall.history(base, "HEAD", FORMULA))
    if actual != render(version):
        raise BuildpoolError(f"{FORMULA} does not match the published, attested release")


if __name__ == "__main__":
    try:
        match sys.argv[1:]:
            case ["update"]:
                update()
            case ["check-tree", change, base, mode] if mode in ("offline", "online"):
                check_tree(Path(change), Path(base), mode == "offline")
            case _:
                raise BuildpoolError("usage: buildpool.py update | check-tree CHANGE BASE offline|online")
    except (BuildpoolError, landfall.LandfallError, OSError, ValueError) as exc:
        sys.exit(f"error: {exc}")
