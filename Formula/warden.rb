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
      url "https://github.com/pecheriere/warden/releases/download/v0.19.0/warden-0.19.0-macos-arm64.tar.gz"
      sha256 "d75956425a165aba6faf0c2e7563387f1805e1777c07a591a70c94af1218e435"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/warden/releases/download/v0.19.0/warden-0.19.0-linux-arm64.tar.gz"
      sha256 "d6364380510ac7016bc8843244e9f0d787d2fc960aa99a2c91ab48b468e0a463"
    end
    on_intel do
      url "https://github.com/pecheriere/warden/releases/download/v0.19.0/warden-0.19.0-linux-amd64.tar.gz"
      sha256 "4d65006ffd41930d234d1ebc42f813870f716db3ddc81507b176d081df5f82c4"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
