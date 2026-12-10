class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.4.2"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.4.2/buildpool-0.4.2-macos-arm64.tar.gz"
    sha256 "8836e171bd9ccc583e04d7674b946244cc4621b846ab3399368aef8d2fb2de5d"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.4.2/buildpool-0.4.2-linux-arm64.tar.gz"
      sha256 "479d938fa11d1090ae93e34bbc714a26ecc408204ccc90d7847f7f6ebf42e5c5"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.4.2/buildpool-0.4.2-linux-amd64.tar.gz"
      sha256 "27f677144e0b563c0e769dc8d732710d688425669c91c5a323b71613d6a1aab4"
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
