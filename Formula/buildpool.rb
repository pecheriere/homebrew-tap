class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.7.3"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.7.3/buildpool-0.7.3-macos-arm64.tar.gz"
    sha256 "814cb8f4686bae61347854fbe331624cf6947179d0174d7d93d16353f3a2a6d4"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.7.3/buildpool-0.7.3-linux-arm64.tar.gz"
      sha256 "8843cb83633242027918394fb583e3a998eacd32e1f3303898e845e9db3254c0"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.7.3/buildpool-0.7.3-linux-amd64.tar.gz"
      sha256 "dea27520c2bc3423d51b1a51e24950e498148bb5d6653faf414e966c16cb3f32"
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
