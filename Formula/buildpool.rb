class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.1.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.1.0/buildpool-0.1.0-macos-arm64.tar.gz"
    sha256 "56d8d8bbd8b87568d7b55ccf2d6624e9a5e0ff2c2510d14dbd539b0a165c6064"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.1.0/buildpool-0.1.0-linux-arm64.tar.gz"
      sha256 "418594b8c0bc544609cb1242e30e45632c6b370961ed92adc3a6204f54a07e0a"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.1.0/buildpool-0.1.0-linux-amd64.tar.gz"
      sha256 "c98900906b99168a705ffa0cf543e54fbaadd0483efe61b1f54900380f22e8ab"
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
