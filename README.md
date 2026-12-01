# Herdr for Intel Mac

Unofficial Intel macOS builds of [Herdr](https://github.com/herdrdev/herdr-app). GitHub Actions checks the upstream release manifest at minute 23 of each hour and publishes an ad hoc signed `x86_64` app when a new version is available. The macOS build runs on a hosted Intel runner. GitHub may delay scheduled runs.

## Install or update

Download `herdr-update` from this repository and install it from its download directory.

```sh
mkdir -p "$HOME/.local/bin"
install -m 755 herdr-update "$HOME/.local/bin/herdr-update"
```

Quit Herdr App with Command-Q before updating. Run these commands on the Intel Mac.

```sh
~/.local/bin/herdr-update && open "$HOME/Applications/Herdr.app"
```

`herdr-update --check` downloads and verifies the latest release without installing it. The app needs [herdr-core](https://github.com/herdrdev/herdr-core) installed separately. Use `hc update` to update the core.

App downloads and SHA-256 checksums are on the [Releases page](https://github.com/muvxlc/herdr-intel-build/releases). Each app archive includes the upstream license and third-party notices.

## Hourly updates on your Mac

From this repository, install the updater as above, then load the LaunchAgent. It checks GitHub Releases at minute 53 of each hour while you're logged in. If Herdr App is open when an update is available, installation waits until a later check. LaunchAgent runs only the desktop app updater. The core has its own `hc update` command.

```sh
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
install -m 644 com.muvxlc.herdr-update.plist "$HOME/Library/LaunchAgents/"
launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/com.muvxlc.herdr-update.plist"
launchctl kickstart "gui/$(id -u)/com.muvxlc.herdr-update"
```

Read the updater log at `~/Library/Logs/herdr-update.log`. To stop hourly checks, unload the agent and remove its plist. Manual updates still work.

```sh
launchctl bootout "gui/$(id -u)/com.muvxlc.herdr-update"
rm "$HOME/Library/LaunchAgents/com.muvxlc.herdr-update.plist"
```
