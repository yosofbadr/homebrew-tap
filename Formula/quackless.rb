class Quackless < Formula
  desc "Per-app audio mixer, call anti-ducking, and dictation mic gate for macOS"
  homepage "https://github.com/yosofbadr/quackless"
  url "https://github.com/yosofbadr/quackless/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "30b56685295fb9bc6ff60934cab6f62c313d6281421fe81ea19fa9edaca5b2eb"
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

      To also enable Mute Calls While Dictating, install the bundled virtual mic driver once:
        sudo cp -R "#{opt_prefix}/Quackless.app/Contents/Resources/QuacklessMic.driver" /Library/Audio/Plug-Ins/HAL/
        sudo killall -9 coreaudiod
    EOS
  end

  test do
    ENV["QUACKLESS_HOME"] = testpath
    assert_match "Usage: quackless", shell_output("#{bin}/quackless help")
    assert_match "not running", shell_output("#{bin}/quackless status 2>&1", 3)
  end
end
