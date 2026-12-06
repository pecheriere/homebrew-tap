class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.2.0/buildpool-0.2.0-macos-arm64.tar.gz"
    sha256 "0920d825f720a2dc7dfd0a942aa2406f97680dcb429204fd4206b3e65d56b5c0"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.2.0/buildpool-0.2.0-linux-arm64.tar.gz"
      sha256 "854d36e38fbde422a1eaa62bf7324069912717a68291d9fb2e8b6586a5e2c747"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.2.0/buildpool-0.2.0-linux-amd64.tar.gz"
      sha256 "9044ecc6f9f525b7095e8ec65ff301af54e291ccb9cddcabef9ecf34f0e58e28"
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
