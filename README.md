# VoIP Centra AMD

Licensed answering machine detection for supported VICIdial and ViciBox dialers.

## DLAI-verified pilot · 0.3.0-rc.1

The pilot was clean-installed on ViciBox 12 / Asterisk 18. The installer verified the model files, activated the license, started the worker and loaded four matching carrier routes. Campaign 1000 retained routing extension 8369, auto prefix 8 and manual prefix 7.

### Install on a clean compatible dialer

Get your activation key from the [VoIP Centra portal](https://voipcentra.net/amd-license/), pause active dialing for the installation, then run the command on the ViciBox host. The installer prompts for the key locally.

```bash
( f=$(mktemp) && trap 'rm -f "$f"' EXIT && curl -fsSL --proto '=https' --proto-redir '=https' -o "$f" 'https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/dcc7357381ec5de2a8c091786ab2011e49353b55/VoIPCentra-AMD-0.3.0-DLAI-verified-install.sh' && printf '%s  %s\n' 'af2f767afad3e22ecaa0f8b5248bad113eff25119e296f14274fb0a2d669e4bd' "$f" | sha256sum -c - && sudo bash "$f" )
```

The command checks the SHA-256 before starting installation. It expects an eligible VICIdial carrier route and a supported native 8369 handoff. Use a supervised upgrade if a VC AMD installation is already present.

### Uninstall

```bash
sudo /usr/local/sbin/voipcentra-amd uninstall
```

### View call activity

Open the [server dashboard](https://voipcentra.net/amd-license/index.php?view=server) with the registered server IP and its activation key. When hourly reporting is enabled on the dialer, the dashboard refreshes its counts as each completed hour is reported.

The pilot test verified worker and route setup on DLAI. Wider compatibility and classifier accuracy require live tests across additional dialplans and labeled calls.
