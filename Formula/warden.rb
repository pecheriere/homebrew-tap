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
      url "https://github.com/pecheriere/warden/releases/download/v0.21.0/warden-0.21.0-macos-arm64.tar.gz"
      sha256 "6e438d47a2a2775405549ccf0ce019f11fdab93312972ead9b839f1f036f0f84"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/warden/releases/download/v0.21.0/warden-0.21.0-linux-arm64.tar.gz"
      sha256 "7a314534e0329c43c6e4758c1a76839389fe0b1464be7c8fb1e40730b77df167"
    end
    on_intel do
      url "https://github.com/pecheriere/warden/releases/download/v0.21.0/warden-0.21.0-linux-amd64.tar.gz"
      sha256 "7395cfa39b7504529a8cceae0f49dd9cd3200307ca01a2d43762bacc6bc6073a"
    end
  end

  def install
    bin.install "warden"
  end

  test do
    assert_equal "warden #{version}", shell_output("#{bin}/warden --version").strip
  end
end
