# Herdr for Intel Mac

Unofficial Intel macOS builds of [Herdr](https://github.com/herdrdev/herdr-app). GitHub Actions checks the upstream release manifest daily and publishes the matching tagged source as an ad hoc signed `x86_64` app. The macOS build runs on a hosted Intel runner.

## Install or update

Download `herdr-update` from this repository and install it from its download directory.

```sh
mkdir -p "$HOME/.local/bin"
install -m 755 herdr-update "$HOME/.local/bin/herdr-update"
```

Quit Herdr App with Command-Q before updating. Run these commands on the Intel Mac.

```sh
~/.local/bin/herdr-update
open "$HOME/Applications/Herdr.app"
```

`herdr-update --check` downloads and verifies the latest release without installing it. The app needs [herdr-core](https://github.com/herdrdev/herdr-core) installed separately. Use `hc update` to update the core.

App downloads and SHA-256 checksums are on the [Releases page](https://github.com/muvxlc/herdr-intel-build/releases). Each app archive includes the upstream license and third-party notices.
