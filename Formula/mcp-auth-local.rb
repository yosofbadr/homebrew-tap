class McpAuthLocal < Formula
  desc "Local MCP OAuth proxy and multi-account manager with Keychain storage"
  homepage "https://github.com/yosofbadr/mcp-auth-local"
  url "https://github.com/yosofbadr/mcp-auth-local/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "b60f8f30e10514ad357ea0f3548b8df7c636a7411d5c60d8caf03d789c74f08d"
  license "MIT"
  head "https://github.com/yosofbadr/mcp-auth-local.git", branch: "main"

  depends_on "node"

  def install
    system "npm", "ci"
    system "npm", "run", "build"
    system "npm", "prune", "--omit=dev"
    libexec.install "dist", "package.json", "skills"
    libexec.install "node_modules" if File.directory?("node_modules")
    bin.install_symlink libexec/"dist/cli.js" => "mcp-auth-local"
  end

  test do
    assert_match "mcp-auth-local", shell_output("#{bin}/mcp-auth-local --help")
  end
end
