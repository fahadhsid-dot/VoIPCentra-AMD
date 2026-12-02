# VoIP Centra AMD

Licensed answering machine detection for supported VICIdial and ViciBox dialers.

## VoIP Centra AMD · 0.3.1

Installed on ViciBox 12 / Asterisk 18 in a three-dialer VICIdial cluster with a separate database server. The installer detected supported carrier routes and preserved the existing campaign prefixes and carrier destinations.

### Install on a clean compatible dialer

Register the dialer public IP in the [VoIP Centra portal](https://voipcentra.net/amd-license/) and run the same command below as root on each supported ViciBox dialer. An eligible license activates automatically.


```bash
( f=$(mktemp) && trap 'rm -f "$f"' EXIT && curl -fsSL --proto '=https' --proto-redir '=https' -o "$f" 'https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/3607068d97d5ae6c86a7aa423e8e0ba04025f880/VoIPCentra-AMD-0.3.1-ratio-ip-install.sh' && printf '%s  %s\n' '103528a9495a1cf620cd600760e22438c63f8348e64f94aa1eb5d241c1fd5d13' "$f" | sha256sum -c - && sudo bash "$f" )
```

The installer verifies the download and requires a supported outbound route for an active RATIO campaign. It excludes manual and three-way prefixes. For each answered candidate call, the dialer checks for a matching VICIdial RATIO autodial record before running AMD.

### Uninstall

```bash
sudo /usr/local/sbin/voipcentra-amd uninstall
```

### View call activity

Open the [server dashboard](https://voipcentra.net/amd-license/index.php?view=server) with the registered server IP and its activation key. When hourly reporting is enabled on the dialer, the dashboard refreshes its counts as each completed hour is reported.

Installer compatibility depends on the dialer’s supported carrier routes and native AMD handoff.
