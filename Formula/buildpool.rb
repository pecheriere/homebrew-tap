class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.3.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.3.0/buildpool-0.3.0-macos-arm64.tar.gz"
    sha256 "c69d5a0e7c2a845e32a32d6300bc8489e5329234a532edd8be0e58dbb79c4774"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.3.0/buildpool-0.3.0-linux-arm64.tar.gz"
      sha256 "1255ba309502df2b5fc844c22a38160259f18db3bf0229ca1270a353287ed846"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.3.0/buildpool-0.3.0-linux-amd64.tar.gz"
      sha256 "2c2c5cbb69156020deabbb7748732030d5ca3513889a82df64c0a79b43c52cff"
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
