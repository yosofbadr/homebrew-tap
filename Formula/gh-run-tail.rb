class GhRunTail < Formula
  desc "Stream GitHub Actions logs step by step while a workflow is still running"
  homepage "https://github.com/yosofbadr/gh-run-tail"
  url "https://github.com/yosofbadr/gh-run-tail/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "23e5e2f947aa2ec21507be35242f71b6e1d10ca2d775f0ed3fc2b486ae625e4f"
  license "MIT"
  head "https://github.com/yosofbadr/gh-run-tail.git", branch: "main"

  depends_on "go" => :build
  depends_on "gh"

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w"), "."
  end

  test do
    assert_match "Stream GitHub Actions", shell_output("#{bin}/gh-run-tail --help")
  end
end
