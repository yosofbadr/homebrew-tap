cask "frameharbor" do
  version "0.1.4"
  sha256 "0c0c6d70310ac34c568ae59a0a2724f57c546dbf5d494162c50e018d73818c4d"

  url "https://github.com/yosofbadr/frameharbor/releases/download/v#{version}/FrameHarbor-#{version}.zip"
  name "FrameHarbor"
  desc "Copy camera cards to several drives and verify every copy"
  homepage "https://frameharbor.yosofbadr.com"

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
    For the command-line tool:
      brew install --formula yosofbadr/tap/frameharbor
  EOS
end
