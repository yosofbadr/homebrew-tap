class Frameharbor < Formula
  desc "Copy camera cards to several drives and verify every copy"
  homepage "https://github.com/yosofbadr/frameharbor"
  url "https://github.com/yosofbadr/frameharbor/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "f2ffad66b748a799462824683357e8a420fda9eec4de2caa1fa7358c323eabe0"
  license "MIT"
  head "https://github.com/yosofbadr/frameharbor.git", branch: "main"

  depends_on "rust" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  def caveats
    <<~EOS
      This installs the command-line tool, which the Raycast extension and AI agents also use.
      The Mac app is a separate download:
        https://github.com/yosofbadr/frameharbor/releases
    EOS
  end

  test do
    ENV["FRAMEHARBOR_HOME"] = testpath/"home"
    (testpath/"card/DCIM/100TEST/IMG_0001.JPG").write "not really a photo"

    assert_match "verified", shell_output("#{bin}/frameharbor ingest #{testpath}/card --to #{testpath}/copy")
    assert_match "1 of 1 file match", shell_output("#{bin}/frameharbor verify #{testpath}/copy")
    assert_match "list_sources", pipe_output("#{bin}/frameharbor mcp", <<~JSON)
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"brew","version":"0"}}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
  end
end
