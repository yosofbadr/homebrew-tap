class Frameharbor < Formula
  desc "Copy camera cards to several drives and verify every copy"
  homepage "https://frameharbor.yosofbadr.com"
  version "0.1.4"
  license "MIT"
  head "https://github.com/yosofbadr/frameharbor.git", branch: "main"

  on_arm do
    url "https://github.com/yosofbadr/frameharbor/releases/download/v0.1.4/frameharbor-0.1.4-macos-arm64.tar.gz"
    sha256 "e7bb6767504b8678dfd52c2f8b8ae3ef93c25d052184ccf119ad16b5d336f877"
  end

  on_intel do
    url "https://github.com/yosofbadr/frameharbor/archive/refs/tags/v0.1.4.tar.gz"
    sha256 "cff42d2086aef6edba60677e7645afe5cc30c725ceac155a1f67e6d4131a38ec"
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
