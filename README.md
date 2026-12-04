# VoIP Centra AMD · Licensed DLAI pilot

This is the current strict AMD pilot for DLAI. It uses the existing VoIP Centra licensing portal. Pilot evidence is limited to DLAI. Cluster production dialers are outside this release.

## Install and maintain

1. Register the server IP before installing. Existing eligible IPs keep their license and can enroll automatically.
2. Drain the DLAI test dialer before fresh installation. The installer checks the campaign and loaded route, verifies the model file, warms the local worker, checks the signed license, and enables VC AMD for verified outbound RATIO calls. Campaign and carrier prefix values remain as configured.
3. Run the one-command installer from the DLAI root shell.

```bash
( f=$(mktemp) && trap 'rm -f "$f"' EXIT && curl -fsSL --proto '=https' --proto-redir '=https' -o "$f" 'https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/ace3f7c8d6c67e1ade56a3acb144a5a84c701598/VoIPCentra-DLAI-AMD-Licensed-Install.sh' && printf '%s  %s\n' 'fbf80a7b3963e7508cf3be6c2d1d7265b2a2db2640ff55c77f8b179f2c7d06c3' "$f" | sha256sum -c - && sudo bash "$f" )
```

For a previously installed DLAI pilot, append `license-update` to the local installer invocation. This refreshes licensing and hourly reporting without a PBX reload. The public IP enrolls automatically. Keep the account activation key private and use it to open the browser dashboard. The server heartbeat uses a separate installation credential.

```bash
sudo vcamd-dlai status
sudo vcamd-dlai disable
sudo vcamd-dlai uninstall
```

The disable command sends new calls through native AMD without reloading Asterisk. Uninstall restores the native dialplan block on a drained dialer. The installer retains backups in `/etc/vcamd-dlai/backups`.

## Website and license checkpoints

| Checkpoint | Expected behavior |
|---|---|
| Trial | The portal issues an eligible server a five-day trial from first activation. |
| Paid license | Thirty days per server. Renewal updates the entitlement in the portal, and the existing dialer reads it on its next signed heartbeat. |
| Expiry | After the signed lease ends, eligible calls use the native AMD fallback. |
| Hourly reporting | The heartbeat reports completed UTC hours. The portal shows Human, Machine, Unsure and Ringback. Detailed dead-air and worker-error verdicts remain visible in Asterisk logs. |
| Accounts | The customer portal uses server IP and the customer activation key or supported password login. Existing portal functions cover administration and account management. |

- [AMD product and trial](https://voipcentra.net/ai-amd.html)
- [Customer dashboard](https://voipcentra.net/amd-license/index.php?view=server)
- [License administration](https://voipcentra.net/amd-license/admin.php)

## DLAI pilot checkpoint

On 4 December 2026 at 06:05 PKT the reviewed log slice included 79 decisions. 36 Human verdicts entered VICIdial handoff and 16 conference joins were confirmed. 43 other verdicts did not enter handoff, including four Dead Air and one Ringback. Four Worker Unavailable outcomes were observed. Human detector times ranged from 1.35 to 2.65 seconds.

The operator confirmed human, two-way audio, manual, three-way, dead air and ringing followed by pickup checks. Two reported IVRs and one answering machine reached the agent as Human. Controlled automated-greeting retests and a labeled 95%+ accuracy result remain pending. Preserve the working native fallback while qualifying additional dialers.

The earlier repository state is available at [archived commit f54c66a](https://github.com/fahadhsid-dot/VoIPCentra-AMD/tree/f54c66a30810680e6995caa29cde34513759d783).
