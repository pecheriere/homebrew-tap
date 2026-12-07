class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.3.2"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.3.2/buildpool-0.3.2-macos-arm64.tar.gz"
    sha256 "94ddc3a13adb819933f292fbdef3c72eb0d9fb9ff6112ddce7bf29abefae72ff"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.3.2/buildpool-0.3.2-linux-arm64.tar.gz"
      sha256 "14be152932e748fa24d2f3d4bf35b320c432f975fc089db50f468a5f0c797f56"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.3.2/buildpool-0.3.2-linux-amd64.tar.gz"
      sha256 "6f617f0eeac8a57b1ccf724c0e347e9bf1b80a30f5aa0f416715e2cd43530a5f"
    end
  end

  def install
    bin.install "buildpool"
  end

  test do
    assert_match "Run commands on the first available compatible worker", shell_output("#{bin}/buildpool --help")
    assert_match "Run the persistent HTTP controller", shell_output("#{bin}/buildpool serve --help")
  end
end
