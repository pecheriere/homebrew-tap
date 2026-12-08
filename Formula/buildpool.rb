class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.4.1"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.4.1/buildpool-0.4.1-macos-arm64.tar.gz"
    sha256 "72c5c261bd1806588f088cc1c5c50a7d1426612fd0a79c110bae9e53f6124bde"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.4.1/buildpool-0.4.1-linux-arm64.tar.gz"
      sha256 "a9a67736015998a9d0ac7c07fa039e7be0e4f7bde9d10b270e7c23db0488008b"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.4.1/buildpool-0.4.1-linux-amd64.tar.gz"
      sha256 "01e55a6ff4560821d5fcb77755eaeebaed1bd7dd4102ffa94cac4600d8c06337"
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
