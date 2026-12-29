cask "khairan" do
  version "2.0.0"
  sha256 "f9b7d75cb8f6a1017d4c44d4626410ca956082f10d0b762a1fc72b57012cf52e"

  url "https://github.com/khairan-app/khairan/releases/download/v#{version}/Khairan-#{version}-macos-arm64.dmg"
  name "Khairan"
  desc "Notes and meeting transcripts kept on your own computer"
  homepage "https://khairan.app/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  # The app needs 14.2 and says so when it is opened on an older one.
  depends_on macos: :sonoma

  app "Khairan.app"
  # The CLI inside the app, so that both always have the same version.
  binary "#{appdir}/Khairan.app/Contents/MacOS/khairan"

  # No `uninstall quit:` on purpose: it also runs during `brew upgrade`, and Khairan may be
  # listening to a meeting.

  # The notes and the meetings (~/Library/Application Support/Khairan) are the user's own files:
  # they are never removed here.
  zap trash: [
    "~/Library/Caches/app.khairan.app",
    "~/Library/Caches/app.khairan.audio",
    "~/Library/Caches/Khairan",
    "~/Library/LaunchAgents/Khairan.plist",
    "~/Library/Preferences/app.khairan.app.plist",
    "~/Library/WebKit/app.khairan.app",
  ]

  caveats <<~EOS
    The speech models are downloaded at the first meeting. To download them now:
      #{appdir}/Khairan.app/Contents/MacOS/khairan-audio --prefetch-models

    Then open Khairan, and check what is still missing with:
      khairan doctor
  EOS
end
