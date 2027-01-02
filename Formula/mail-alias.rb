class MailAlias < Formula
  desc "Manage SimpleLogin email aliases from the terminal or a coding agent"
  homepage "https://github.com/yosofbadr/mail-alias-cli"
  url "https://github.com/yosofbadr/mail-alias-cli/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "2340065533388a352742157f1fa12062444c5317867bde81f859ac8858f614f1"
  license "MIT"
  head "https://github.com/yosofbadr/mail-alias-cli.git", branch: "main"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w"), "./cmd/mail-alias"
  end

  test do
    assert_match "mail-alias", shell_output("#{bin}/mail-alias --version")
  end
end
