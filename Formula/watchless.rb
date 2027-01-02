class Watchless < Formula
  desc "Get the transcript of a YouTube video from the CLI or an AI agent"
  homepage "https://watchless.yosofbadr.com"
  url "https://registry.npmjs.org/@yosofbadr/yt-transcript/-/yt-transcript-0.2.1.tgz"
  sha256 "5d1c0b146cd21e1769f238b44cfef8ad918c51756098c13651e6fb985ed411e0"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    assert_match "yt-transcript", shell_output("#{bin}/yt-transcript --help")
  end
end
