cask "tinyclip" do
  version "1.0.2"
  sha256 "ac0b7410f7a021b8299e4e8373cf5cb00a28a019400520bd827d4b1cf1c3602e"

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
    Open TinyClip once to add "Compress with TinyClip" to Finder's right-click menu.
  EOS
end
