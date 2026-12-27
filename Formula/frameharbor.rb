class Frameharbor < Formula
  desc "Copy camera cards to several drives and verify every copy"
  homepage "https://frameharbor.yosofbadr.com"
  version "0.1.2"
  license "MIT"
  head "https://github.com/yosofbadr/frameharbor.git", branch: "main"

  on_arm do
    url "https://github.com/yosofbadr/frameharbor/releases/download/v0.1.2/frameharbor-0.1.2-macos-arm64.tar.gz"
    sha256 "9c73df4dcd0ccd6afdd51c64a4183c451300e1eb7b80f67733d7b3316b29e72b"
  end

  on_intel do
    url "https://github.com/yosofbadr/frameharbor/archive/refs/tags/v0.1.2.tar.gz"
    sha256 "c51b882e7daa44f39d831c11009430f558aa70ddb68300ee5ac9806a51204f6b"
    depends_on "rust" => :build
  end

  depends_on :macos

  def install
    if Hardware::CPU.arm? && !build.head?
      bin.install "frameharbor"
    else
      system "cargo", "install", *std_cargo_args(path: "crates/cli")
    end
  end

  def caveats
    <<~EOS
      This installs the command-line tool, which the Raycast extension and AI agents also use.
      The Mac app is a separate download:
        https://frameharbor.yosofbadr.com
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
