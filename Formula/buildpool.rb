class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.2.1"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.2.1/buildpool-0.2.1-macos-arm64.tar.gz"
    sha256 "0e53a4627eb8784be3fd994e8a5567f304f4c8697de9bb44cb26f452ad1f8cc8"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.2.1/buildpool-0.2.1-linux-arm64.tar.gz"
      sha256 "edd6cb718587d0ee203d75830057923cb2a6b30ee708bb08e0269f0f04a95178"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.2.1/buildpool-0.2.1-linux-amd64.tar.gz"
      sha256 "703bb237cccd4910cd488d114210ed43b22fcf124137145b6a6bfb6054846473"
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
