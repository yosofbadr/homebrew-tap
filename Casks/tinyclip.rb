cask "tinyclip" do
  version "1.0.0"
  sha256 "5bb2eb7cc4f22b1db3d029f1721e1b0ad249404c2a6135f576875422b49fdaea"

  url "https://github.com/yosofbadr/tinyclip/releases/download/v#{version}/TinyClip-#{version}.zip"
  name "TinyClip"
  desc "Compress videos to fit Discord, WhatsApp, email, and other size limits"
  homepage "https://tinyclip.yosofbadr.com"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "TinyClip.app"
  binary "#{appdir}/TinyClip.app/Contents/Helpers/tinyclip"

  uninstall quit: "com.yosofbadr.tinyclip"

  zap trash: [
    "~/Library/Application Support/TinyClip",
    "~/Library/Preferences/com.yosofbadr.tinyclip.plist",
  ]

  caveats <<~EOS
    TinyClip isn't notarized yet, so macOS stops it the first time you open it.
    Allow it under System Settings > Privacy & Security > Open Anyway.
    Open TinyClip once to add "Compress with TinyClip" to Finder's right-click menu.
  EOS
end
