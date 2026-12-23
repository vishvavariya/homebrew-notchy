cask "notchy" do
  version "2.0.30"
  sha256 "6170b589956eca2569b1e1c0e65cb4e8daba4b5aa3606485fbe3abe77f2b6539"

  url "https://github.com/vishvavariya/notchy-feedback/releases/download/v#{version}/Notchy-#{version}.zip"
  name "Notchy"
  desc "Dynamic Island for the MacBook notch"
  homepage "https://notchy.dev/"

  livecheck do
    url "https://notchy.dev/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :ventura

  app "Notchy.app"

  # Charge Limit's root helper, installed only if the user enabled the feature.
  # Booting the daemon out makes it restore normal charging before it exits.
  uninstall launchctl: "dev.notchy.charge-helper",
            delete:    [
              "/Library/Application Support/Notchy/ChargeControl",
              "/Library/LaunchDaemons/dev.notchy.charge-helper.plist",
              "/Library/PrivilegedHelperTools/dev.notchy.charge-helper",
            ]

  # Keep in sync with UninstallManager.swift — the in-app "Uninstall Notchy"
  # button and `brew uninstall --zap notchy` must leave the same machine behind.
  # (The one thing brew cannot do is `tccutil reset`; permission records for a
  # removed app are inert, and reinstalling re-prompts.)
  # The sudoers rule is Caffeine's "Stay Awake With the Lid Closed": it lets
  # one account run `pmset -a disablesleep 0|1` without a password, nothing else.
  #
  # Claude Code and Codex report an error on every event when the hook script
  # their settings name is missing, and without Notchy it ends quietly. So while
  # one of them names it, agent-hook.sh stays. The rest of its folder moves into
  # dev.notchy.app, which goes to the Trash below (`trash` can't skip one file).
  zap script: {
        executable:   "/bin/sh",
        args:         ["-c", <<~'SH'],
          support="$HOME/Library/Application Support"
          [ -d "$support/Notchy" ] || exit 0
          keep=
          for file in "$HOME/.claude/settings.json" "$HOME/.codex/hooks.json"; do
            [ -e "$file" ] || continue
            /usr/bin/grep -qE 'Notchy\\?/agent-hook\.sh' "$file"
            [ $? -eq 1 ] || keep=agent-hook.sh
          done
          /bin/mkdir -p "$support/dev.notchy.app/Notchy"
          /usr/bin/find "$support/Notchy" -mindepth 1 -maxdepth 1 ! -name "$keep" \
            -exec /bin/mv -f {} "$support/dev.notchy.app/Notchy/" \;
          [ -n "$keep" ] || /bin/rmdir "$support/Notchy"
        SH
        must_succeed: false,
      },
      delete: "/etc/sudoers.d/notchy-lid-awake-*",
      trash:  [
        "/Users/Shared/Notchy",
        "~/Library/Application Support/dev.notchy.app",
        "~/Library/Caches/dev.notchy.app",
        "~/Library/Caches/dev.notchy.app.sparkle",
        "~/Library/Caches/dev.notchy.usagecore",
        "~/Library/Containers/dev.notchy.app",
        "~/Library/Group Containers/group.dev.notchy.usagecore",
        "~/Library/Group Containers/PKQWZ2BV83.dev.notchy.usagecore",
        "~/Library/HTTPStorages/dev.notchy.app",
        "~/Library/HTTPStorages/dev.notchy.app.binarycookies",
        "~/Library/Preferences/dev.notchy.app.plist",
        "~/Library/Preferences/dev.notchy.usagecore.plist",
        "~/Library/Saved Application State/dev.notchy.app.savedState",
        "~/Library/WebKit/dev.notchy.app",
      ]
end
