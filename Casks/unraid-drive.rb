cask "unraid-drive" do
  version "1.5.7,52"
  sha256 "81306d4218656fa248a80ecee7d6bc84680f04fa5472e4fe3b886802c81825b8"

  url "https://github.com/sidimam/unraid-drive/releases/download/v#{version.csv.first}-build#{version.csv.second}/Unraid-Drive-macOS.dmg"
  name "Unraid Drive"
  desc "Unraid shares in the Finder sidebar and a menu bar panel via unraid-gateway"
  homepage "https://github.com/sidimam/unraid-drive"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)-build(\d+)$/i)
    strategy :github_latest do |json, regex|
      match = json["tag_name"]&.match(regex)
      next if match.blank?

      "#{match[1]},#{match[2]}"
    end
  end

  depends_on macos: :sonoma

  app "Unraid Drive.app"

  # Quit the running app (and with it the File Provider extension) before the bundle is replaced:
  # swapping the bundle under a running extension leaves the Finder location in an error state.
  uninstall quit: "com.sdimambro.unraid-drive"

  zap trash: [
    "~/Library/Containers/com.sdimambro.unraid-drive",
    "~/Library/Group Containers/group.com.sdimambro.unraid-drive",
    "~/Library/Preferences/com.sdimambro.unraid-drive.plist",
  ]

  caveats <<~EOS
    The app is quit for the upgrade: open Unraid Drive again afterwards (it checks the gateway
    and rebuilds its Finder locations by itself). After the first launch enable the extension under
    System Settings › General › Login Items & Extensions › File Providers → Unraid Drive.
    The server side is the unraid-gateway container (or `brew install sidimam/tap/unraid-gateway`).
  EOS
end
