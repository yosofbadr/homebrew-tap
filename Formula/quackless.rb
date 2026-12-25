class Quackless < Formula
  desc "Keep music and videos at full volume during calls"
  homepage "https://github.com/yosofbadr/quackless"
  url "https://github.com/yosofbadr/quackless/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "2add2ec668b1fb87e159210b550f4e63db596b005096264d7d4ea1236039a8de"
  license "MIT"
  head "https://github.com/yosofbadr/quackless.git", branch: "main"

  depends_on macos: :sonoma

  def install
    # Homebrew already runs the build in a sandbox, and macOS does not allow a second one inside it.
    ENV["SWIFT_FLAGS"] = "--disable-sandbox"
    system "./scripts/build-app.sh"
    prefix.install "build/Quackless.app"
    bin.install_symlink prefix/"Quackless.app/Contents/Helpers/quackless"
  end

  def caveats
    <<~EOS
      Run this to open Quackless, then allow audio recording when macOS asks:
        quackless on
    EOS
  end

  test do
    ENV["QUACKLESS_HOME"] = testpath
    assert_match "Usage: quackless", shell_output("#{bin}/quackless help")
    assert_match "not running", shell_output("#{bin}/quackless status 2>&1", 3)
  end
end
