cask "quackless" do
  version "0.2.4"
  sha256 "45c303ae87b476bd6d57e544ce3c47b51915c9c553d071e17d0572c1587d04ba"

  url "https://github.com/yosofbadr/quackless/releases/download/v#{version}/Quackless-#{version}-macos.zip"
  name "Quackless"
  desc "Per-app audio mixer, call anti-ducking, and dictation mic gate for macOS"
  homepage "https://quackless.yosofbadr.com"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"

  app "Quackless.app"
  binary "#{appdir}/Quackless.app/Contents/Helpers/quackless"

  uninstall quit: "io.github.yosofbadr.quackless"

  zap trash: [
    "~/Library/Application Support/Quackless",
    "~/Library/Preferences/io.github.yosofbadr.quackless.plist",
  ]

  caveats <<~EOS
    Run this to open Quackless, then allow audio recording when macOS asks:
      quackless on

    To also enable Mute Calls While Dictating, install the bundled virtual mic driver once:
      sudo cp -R "#{appdir}/Quackless.app/Contents/Resources/QuacklessMic.driver" /Library/Audio/Plug-Ins/HAL/
      sudo killall -9 coreaudiod
  EOS
end
