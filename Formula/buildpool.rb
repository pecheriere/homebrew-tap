class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.4.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.4.0/buildpool-0.4.0-macos-arm64.tar.gz"
    sha256 "c4f9bf1f0cd19b705247c1e563111138e9a1ee92ede0c16372373584c54e0e5d"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.4.0/buildpool-0.4.0-linux-arm64.tar.gz"
      sha256 "f6360c48edc687a090d5b63eb243d9c909daca1499b07a9819d0e88ecab2eec0"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.4.0/buildpool-0.4.0-linux-amd64.tar.gz"
      sha256 "3facd438d74f6b989b6d2eecea2146ee3eb1c0e2684cd3cf438f60780c76a39c"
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
