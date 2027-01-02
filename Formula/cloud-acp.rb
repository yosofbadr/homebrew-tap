class CloudAcp < Formula
  desc "ACP adapter for Claude, Codex, Cursor, Jules, Copilot, and Devin cloud sessions"
  homepage "https://github.com/yosofbadr/cloud-acp"
  url "https://github.com/yosofbadr/cloud-acp/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "75d2e4fd95d0de2d271904fabc600b60f927f78368edb2a60095246e74ceb6b6"
  license "MIT"
  head "https://github.com/yosofbadr/cloud-acp.git", branch: "main"

  depends_on "node"

  def install
    system "npm", "ci"
    system "npm", "run", "build"
    system "npm", "prune", "--omit=dev"
    libexec.install "dist", "node_modules", "package.json", "skills", "docs"
    bin.install_symlink libexec/"dist/cli.js" => "cloud-acp"
  end

  test do
    assert_match "cloud-acp", shell_output("#{bin}/cloud-acp --help")
  end
end
