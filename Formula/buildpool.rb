class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.3.1"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.3.1/buildpool-0.3.1-macos-arm64.tar.gz"
    sha256 "1a4d3ae5bf0b72c6f0a9eee0adaf542bff786ab2121a3b2dba4565ba28befe9f"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.3.1/buildpool-0.3.1-linux-arm64.tar.gz"
      sha256 "d7e64b4568a04a08f836dbf6653c53e7afaaca7ab595ff46e5c16004eda33298"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.3.1/buildpool-0.3.1-linux-amd64.tar.gz"
      sha256 "7d30e7b8b871aa8697dbb84d83babb86f621d4287edd7f6cff6647ca9c281adc"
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
