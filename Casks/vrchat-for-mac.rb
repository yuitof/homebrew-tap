# Written by scripts/release-cask.sh in https://github.com/yuitof/vrchat-for-mac for each release.
cask "vrchat-for-mac" do
  version "0.1.5"
  sha256 "140f09ab67ae125464b11899542c8bfc018bb4b20a3e334f95368a24fac05135"

  url "https://github.com/yuitof/vrchat-for-mac/releases/download/v#{version}/VRChat.app.zip"
  name "VRChat for Mac"
  desc "Unofficial runtime for the Windows build of VRChat"
  homepage "https://github.com/yuitof/vrchat-for-mac"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The app installs newer releases itself at launch (ADR-0033); brew upgrade --greedy still can.
  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "VRChat.app"

  # Homebrew runs these steps in its sandbox, with a temporary HOME: writable_paths lets them
  # keep the virtual disk and the installer's log in the user's Library.
  postflight_steps do
    # The app is signed ad hoc, not notarized, so Gatekeeper would refuse to run it from
    # quarantine. install.sh, which curl downloads, installs it without quarantine as well.
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/VRChat.app"]
    # Adds the artwork, which the release cannot carry, and creates the virtual disk, or
    # updates the system files on it and keeps the Steam sign-in and VRChat.
    run "/bin/sh",
        args:           ["{{appdir}}/VRChat.app/Contents/Resources/Runtime/install.sh",
                         "--in-place", "--app", "{{appdir}}/VRChat.app"],
        print_stdout:   true,
        network_access: true,
        writable_paths: ["Library/Application Support/VRChat for Mac", "Library/Logs/VRChat for Mac"],
        writable_base:  :home
  end

  # The launcher shuts Steam and the virtual machine down before it quits. Wait for that, so
  # the app is not removed under a running virtual machine.
  uninstall quit:   ["org.vfm.launcher", "org.vfm.launcher.pictures"],
            script: {
              executable: "/bin/sh",
              args:       [
                "-c",
                "n=0; while pgrep -x VRChatForMac >/dev/null || pgrep -x vfm-vmm >/dev/null; do " \
                "n=$((n + 1)); if [ $n -ge 180 ]; then " \
                "echo 'VRChat for Mac is still running. Quit it, then try again.' >&2; exit 1; fi; " \
                "sleep 1; done",
              ],
            }

  # The virtual disk holds the Steam sign-in and the VRChat installation.
  zap trash: [
    "~/Library/Application Scripts/org.vfm.launcher.widgets",
    "~/Library/Application Support/VRChat for Mac",
    "~/Library/Caches/vfm",
    "~/Library/Containers/org.vfm.launcher.widgets",
    "~/Library/Logs/VRChat for Mac",
    "~/Library/Preferences/org.vfm.launcher.pictures.plist",
    "~/Library/Preferences/org.vfm.launcher.plist",
    "~/Library/Saved Application State/org.vfm.launcher.pictures.savedState",
    "~/Library/Saved Application State/org.vfm.launcher.savedState",
  ]

  caveats <<~EOS
    VRChat for Mac is not made or supported by VRChat Inc. or Valve. Open VRChat from
    Applications: the first launch installs Steam in the virtual machine and asks you to
    sign in, then downloads VRChat.

    `brew uninstall --cask vrchat-for-mac` keeps the virtual disk with your Steam sign-in
    and VRChat. Add --zap to remove it as well.
  EOS
end
