class McpPool < Formula
  desc "Share one local daemon across coding agents instead of duplicate MCP servers"
  homepage "https://github.com/yosofbadr/mcp-pool"
  url "https://github.com/yosofbadr/mcp-pool/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "08c18ddfb1e9d22dc4e8a1c91441e16d926950d6c49c95fc7daea69f03114a99"
  license "MIT"
  head "https://github.com/yosofbadr/mcp-pool.git", branch: "main"

  depends_on "node"

  def install
    system "npm", "ci"
    system "npm", "run", "build"
    system "npm", "prune", "--omit=dev"
    libexec.install "dist", "package.json", "skills"
    libexec.install "node_modules" if File.directory?("node_modules")
    bin.install_symlink libexec/"dist/cli.js" => "mcp-pool"
  end

  test do
    assert_match "mcp-pool", shell_output("#{bin}/mcp-pool --help")
  end
end
