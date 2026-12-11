class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/pecheriere/buildpool"
  version "0.7.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/pecheriere/buildpool/releases/download/v0.7.0/buildpool-0.7.0-macos-arm64.tar.gz"
    sha256 "3a159fbeeb6a132846591b8f4c676d2c58c13beac9f58bb132c58cefadff41d0"
  end

  on_linux do
    on_arm do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.7.0/buildpool-0.7.0-linux-arm64.tar.gz"
      sha256 "624472e8f8a0e6e0d2db74825cb6f53dd5bc5b2cf52a80c36becce77c6ddce51"
    end
    on_intel do
      url "https://github.com/pecheriere/buildpool/releases/download/v0.7.0/buildpool-0.7.0-linux-amd64.tar.gz"
      sha256 "c323505d84affe576a62a8fce9e3d3f83be46a4ef1a2fcd1b79f1a5510e7650f"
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
