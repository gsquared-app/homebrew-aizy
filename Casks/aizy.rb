# The Homebrew cask for Aizy. Each release of Aizy publishes it here, from Aizy's own repo,
# with the release's version and sha256, so a change made in this tap is replaced by the
# next release: make it in Aizy's repo (tap/Casks/aizy.rb).
cask "aizy" do
  version "1.1.0"
  sha256 "c7253c8f8ee0e71666a3a82d6d7387d992d3236cd0297d2937deed9ff4892961"

  url "https://github.com/gsquared-app/homebrew-aizy/releases/download/v#{version}/Aizy-#{version}.zip"
  name "Aizy"
  desc "Runs Claude Code sessions and shows them on your other devices"
  homepage "https://aizy.gsquared.app/"

  # Aizy updates itself (Sparkle), so `brew upgrade` leaves it alone. Homebrew installs it,
  # and upgrades an Aizy from before it did, 0.1.1 and older.
  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "Aizy.app"
  # A link, so `aizy` is the CLI of the app that is installed, and the path that
  # `aizy hooks install` writes into Claude Code's settings is the one in /Applications.
  binary "#{appdir}/Aizy.app/Contents/Helpers/aizy"

  # Aizy is not notarised, and macOS refuses to open a quarantined app that is not.
  # Remove this once it is signed with a Developer ID and notarised.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Aizy.app"]
  end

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

    From here on Aizy updates itself: it looks for a newer build once a day, and at once
    with Check for Updates… in its Aizy menu.
  EOS
end
