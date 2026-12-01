#!/bin/bash
set -euo pipefail
umask 077
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
base=https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/v0.2.0-rc.3/VoIPCentra-AMD-v0.2.0-rc.3-install.sh
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 90 -o "$stage/rc3.sh" "$base"
printf '%s  %s\n' '75cf38f780b9868ef10e9afe341d53df8ffc28945048babd306704974c4d1049' "$stage/rc3.sh" | sha256sum -c -
awk '/^base64 -d .*VCAMD_RELEASE_PAYLOAD/ {payload=1; next}
     /^VCAMD_RELEASE_PAYLOAD$/ {exit}
     payload {print}' "$stage/rc3.sh" | base64 -d > "$stage/payload.tgz"
mkdir "$stage/package"
tar -xzf "$stage/payload.tgz" -C "$stage/package"
python3 - "$stage/package" <<'PY'
from pathlib import Path
import sys
package = Path(sys.argv[1])
heartbeat = package / "engine/heartbeat.py"
source = heartbeat.read_text()
old = 'headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"})'
new = 'headers={"Authorization": "Bearer " + token, "Content-Type": "application/json",\n                 "Accept": "application/json", "User-Agent": "VoIPCentra-AMD/0.2.0-rc.4"})'
if source.count(old) != 1:
    raise SystemExit("Unexpected heartbeat request in pinned installer")
patched = source.replace(old, new)
compile(patched, str(heartbeat), "exec")
heartbeat.write_text(patched)
release = package / "engine/release-id"
if release.read_text().strip() != "0.2.0-rc.3-licensed":
    raise SystemExit("Unexpected release ID in pinned installer")
release.write_text("0.2.0-rc.4-licensed\n")
notice = package / "engine/NOTICE"
notice.write_text(notice.read_text().replace("VoIP Centra AMD v0.2.0-rc.3", "VoIP Centra AMD v0.2.0-rc.4", 1))
PY
echo "VoIP Centra AMD v0.2.0-rc.4 package verified."
bash "$stage/package/install-release.sh" "$@"
