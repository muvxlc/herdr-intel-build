# Herdr for Intel Mac

Unofficial Intel macOS builds of [Herdr](https://github.com/herdrdev/herdr-app). GitHub Actions checks the upstream release manifest at minute 23 of each hour and publishes an ad hoc signed `x86_64` app when a new version is available. The macOS build runs on a hosted Intel runner. GitHub may delay scheduled runs.

## Source

The Intel changes live on the `intel` branch of [muvxlc/herdr-app-intel](https://github.com/muvxlc/herdr-app-intel). Each build checks out that branch and merges the selected upstream tag into it before compiling, so new releases build without editing a patch. If upstream changes the same lines, the build stops with a merge conflict and lists the files; merge the tag into `intel` to resolve it.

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

Builds from the Intel branch offer **Check now** in **Settings → Updates**. The app compares the Intel release with upstream. If a newer upstream version needs an Intel build, the app requests this repository's workflow using your existing GitHub CLI login. This requires `gh` and permission to run Actions in this repository. Sign in with `gh auth login` if needed. Keep Herdr open to follow the release. The app offers **Restart to update** once it verifies the package.

App downloads and SHA-256 checksums are on the [Releases page](https://github.com/muvxlc/herdr-intel-build/releases). Each app archive includes the upstream license and third-party notices.

## Removing the old hourly Mac job

GitHub Actions owns the hourly schedule. If you installed the earlier Mac LaunchAgent, unload it and move its plist out of `LaunchAgents`. The `herdr-update` command remains available for manual use.

```sh
launchctl bootout "gui/$(id -u)/com.muvxlc.herdr-update"
mv -n "$HOME/Library/LaunchAgents/com.muvxlc.herdr-update.plist" \
  "$HOME/Library/Preferences/com.muvxlc.herdr-update.legacy.plist"
```
