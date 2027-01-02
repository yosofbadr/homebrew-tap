class Motif < Formula
  desc "Search UI components from any shadcn registry, Git repo, or folder"
  homepage "https://motif.yosofbadr.com"
  url "https://registry.npmjs.org/motif-index/-/motif-index-0.1.1.tgz"
  sha256 "6a7d4874fbd624994bfb32bc3c0f653ac6f5712b374f22d171acad414106b35a"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    assert_match "motif", shell_output("#{bin}/motif --help")
  end
end
