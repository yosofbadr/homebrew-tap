cask "frameharbor" do
  version "0.1.2"
  sha256 "97b2c9a65991e8f229fc9c7cdd78a6e273eab0c9830c870a6ea768128c02e258"

  url "https://github.com/yosofbadr/frameharbor/releases/download/v#{version}/FrameHarbor-#{version}.zip"
  name "FrameHarbor"
  desc "Copy camera cards to several drives and verify every copy"
  homepage "https://github.com/yosofbadr/frameharbor"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "FrameHarbor.app"

  uninstall quit: "com.yosofbadr.FrameHarbor"

  zap trash: [
    "~/Library/Application Support/FrameHarbor",
    "~/Library/Preferences/com.yosofbadr.FrameHarbor.plist",
  ]

  caveats <<~EOS
    FrameHarbor isn't notarized yet, so macOS stops it the first time you open it.
    Allow it under System Settings > Privacy & Security > Open Anyway.

    For the command-line tool:
      brew install --formula yosofbadr/tap/frameharbor
  EOS
end
