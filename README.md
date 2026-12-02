# VoIP Centra AMD

Licensed answering machine detection for supported VICIdial and ViciBox dialers.

## VoIP Centra AMD · 0.3.0

Installed on ViciBox 12 / Asterisk 18 in a three-dialer VICIdial cluster with a separate database server. The installer detected supported carrier routes and preserved the existing campaign prefixes and carrier destinations.

### Install on a clean compatible dialer

Open your trial in the [VoIP Centra portal](https://voipcentra.net/amd-license/), select **Generate install command** beside the registered server IP, and run the copied command as root on that server. It verifies the downloads and activates automatically. The command is single-use and expires after 15 minutes.

For manual activation, use the command below and enter the activation key issued for that server.

```bash
( f=$(mktemp) && trap 'rm -f "$f"' EXIT && curl -fsSL --proto '=https' --proto-redir '=https' -o "$f" 'https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/e566e7ba980cc022df4c684aef48bef286365787/VoIPCentra-AMD-0.3.0-cluster-install.sh' && printf '%s  %s\n' '7fa998473eae48e0f022feef6f2b060393666a63c03a789a2d7190a959b21c31' "$f" | sha256sum -c - && sudo bash "$f" )
```

The command checks the SHA-256 before starting installation. It expects an eligible VICIdial carrier route and a supported native 8369 handoff. Use a supervised upgrade if a VC AMD installation is already present.

### Uninstall

```bash
sudo /usr/local/sbin/voipcentra-amd uninstall
```

### View call activity

Open the [server dashboard](https://voipcentra.net/amd-license/index.php?view=server) with the registered server IP and its activation key. When hourly reporting is enabled on the dialer, the dashboard refreshes its counts as each completed hour is reported.

Installer compatibility depends on the dialer’s supported carrier routes and native AMD handoff.
