class Taildns < Formula
  desc "Zero-config single-binary private DNS server for Tailscale"
  homepage "https://github.com/yosofbadr/taildns"
  url "https://github.com/yosofbadr/taildns/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "dcfaf5eba61e1b031a0056d2577d1da924c7a66a82ef050c4d317413ef720fe5"
  license "MIT"
  head "https://github.com/yosofbadr/taildns.git", branch: "main"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w"), "./cmd/taildns"
  end

  test do
    assert_match "taildns", shell_output("#{bin}/taildns --help")
  end
end
