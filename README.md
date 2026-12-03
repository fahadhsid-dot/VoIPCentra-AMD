# VoIP Centra AMD

Licensed answering machine detection for supported VICIdial and ViciBox dialers.

## VoIP Centra AMD · 0.3.3

Installed on ViciBox 12 / Asterisk 18 in a three-dialer VICIdial cluster with a separate database server. The installer detected supported carrier routes and preserved the existing campaign prefixes and carrier destinations.

### Install on a clean compatible dialer

Register the dialer public IP in the [VoIP Centra portal](https://voipcentra.net/amd-license/) and run the same command below as root on each supported ViciBox dialer. An eligible license activates automatically.


```bash
( f=$(mktemp) && trap 'rm -f "$f"' EXIT && curl -fsSL --proto '=https' --proto-redir '=https' -o "$f" 'https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/3bb772ef1aadebe2aab77389eed2000b32deb295/VoIPCentra-AMD-0.3.3-ratio-ip-install.sh' && printf '%s  %s\n' '801945fa0c3cd5a8a0c0105b707c0857118a0f4a2c72fb49519ec38485335b6c' "$f" | sha256sum -c - && sudo bash "$f" )
```

The installer verifies the download and requires a supported outbound route for an active RATIO campaign. It excludes manual and three-way prefixes. For each answered candidate call, the dialer checks for a matching VICIdial RATIO autodial record before running AMD.

Fresh installations automatically send aggregate verdict counts and detection timing to the account dashboard. The scheduled report covers the last completed hour.

### Uninstall

```bash
sudo /usr/local/sbin/voipcentra-amd uninstall
```

### View call activity

Open the [server dashboard](https://voipcentra.net/amd-license/index.php?view=server) with the registered server IP and its activation key. When hourly reporting is enabled on the dialer, the dashboard refreshes its counts as each completed hour is reported.

Installer compatibility depends on the dialer’s supported carrier routes and native AMD handoff.
