# The Homebrew cask for Aizy. Each release of Aizy publishes it here, from Aizy's own repo,
# with the release's version and sha256, so a change made in this tap is replaced by the
# next release: make it in Aizy's repo (tap/Casks/aizy.rb).
cask "aizy@beta" do
  version "2.0.0-beta.11"
  sha256 "d9b0e31de552dfd45d41ca1218da0a3bae5576d99a30f6577af849ed06eb0014"

  url "https://github.com/gsquared-app/homebrew-aizy/releases/download/v#{version}/Aizy-#{version}.zip"
  name "Aizy beta"
  desc "Runs Claude Code sessions and shows them on your other devices"
  homepage "https://aizy.gsquared.app/"

  # Aizy updates itself (Sparkle), so `brew upgrade` leaves it alone. Homebrew installs it,
  # and upgrades an Aizy from before it did, 0.1.1 and older.
  auto_updates true
  conflicts_with cask: "gsquared-app/aizy/aizy"
  # macOS 26 or later; the build is universal, so there is no arch line.
  depends_on macos: :tahoe

  app "Aizy.app"
  # A link, so `aizy` is the CLI of the app that is installed, and the path that
  # `aizy hooks install` writes into Claude Code's settings is the one in /Applications.
  binary "#{appdir}/Aizy.app/Contents/Helpers/aizy"

  # An uninstall stops aizyd and takes its launch agent out; an upgrade, which runs this too,
  # leaves aizyd running, and it hands over to the new build once that is in place. Homebrew
  # tells the two apart only by `signal`, which it leaves out of an upgrade and a reinstall:
  # aizyd notes the signal, and the script stops it only if it did (or does not answer).
  # The label of aizyd's launch agent is the app's identifier, so the signal reaches aizyd.
  # Sessions carry on either way, and the next aizyd takes them over.
  # Through sh, so that an app already taken out with `aizy uninstall` is no error.
  uninstall quit:   "app.gsquared.aizy",
            signal: ["USR1", "app.gsquared.aizy"],
            script: {
              executable: "/bin/sh",
              args:       ["-c", "[ ! -x \"$0\" ] || \"$0\" service uninstall --unless-upgrade",
                           "#{appdir}/Aizy.app/Contents/Helpers/aizy"],
            }

  # Sessions, settings and state. `brew uninstall` alone keeps them.
  zap trash: [
    "~/Library/Application Support/Aizy",
    "~/Library/Preferences/app.gsquared.aizy.plist",
  ]

  # Homebrew runs a cask's own steps in a sandbox, where no launch agent can be registered,
  # so the app registers it when opened. An upgrade needs that only when no aizyd ran, or
  # from 0.1.1 and older, whose cask stops aizyd before an upgrade too.
  caveats <<~EOS
    To finish, open Aizy. It starts Aizy's service, aizyd, now and at each login, and asks
    before it adds its hooks to Claude Code's settings.

    After an upgrade the running aizyd hands over to the new one by itself, within a
    minute, and running sessions carry on. If `aizy ping` then finds none, open Aizy.

    From here on Aizy updates itself: it looks for a newer build every hour, and at once
    with Check for Updates… in its Aizy menu.
  EOS
end
