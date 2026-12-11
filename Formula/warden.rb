# Written by this tap's bump workflow for each warden release, from the release's
# signed manifest: https://github.com/pecheriere/homebrew-tap/blob/main/.github/workflows/bump.yml
# This repository's CI checks every checksum here against that manifest.
class Warden < Formula
  desc "Command-line client for the warden approval broker"
  homepage "https://github.com/pecheriere/warden"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/pecheriere/warden/releases/download/v0.20.0/warden-0.20.0-macos-arm64.tar.gz"
      sha256 "5fbbc8f798f3d7db857260c4311b987a0a0bf5c438dbc0caa33985cc1a20d996"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/warden/releases/download/v0.20.0/warden-0.20.0-linux-arm64.tar.gz"
      sha256 "de171bc45fa987093007627f6bccad684809fff90b1716aed210f38bce483980"
    end
    on_intel do
      url "https://github.com/pecheriere/warden/releases/download/v0.20.0/warden-0.20.0-linux-amd64.tar.gz"
      sha256 "e234a8e37ae760f106c6e0993855f284ec6160af9b4d76c75547a38b62b96daa"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
