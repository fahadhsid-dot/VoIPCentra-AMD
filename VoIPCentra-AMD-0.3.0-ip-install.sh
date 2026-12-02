#!/usr/bin/env bash
set -euo pipefail
umask 077

[[ $EUID == 0 && $# == 0 ]] || { echo 'Run the VoIP Centra AMD install command as root.' >&2; exit 1; }
if [[ -e /opt/voipcentra-amd-pilot || -e /etc/voipcentra-amd || -e /var/lib/voipcentra-amd-license ]]; then
  echo 'VoIP Centra AMD is already installed. Check its current status before reinstalling.' >&2
  exit 1
fi
for tool in curl sha256sum python3; do
  command -v "$tool" >/dev/null || { echo "$tool is required." >&2; exit 1; }
done
identity=$(python3 -c '
import hashlib, pathlib, re
machine = pathlib.Path("/etc/machine-id").read_bytes().strip()
if not re.fullmatch(b"[a-f0-9]{32}", machine):
    raise SystemExit("This server does not have a valid machine ID.")
print(hashlib.sha256(b"voipcentra-amd/v1:" + machine).hexdigest())
')

stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
curl_common=(--fail --silent --show-error --proto '=https' --max-time 30)
installer_url='https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/e566e7ba980cc022df4c684aef48bef286365787/VoIPCentra-AMD-0.3.0-cluster-install.sh'
curl "${curl_common[@]}" -o "$stage/install.sh" "$installer_url"
printf '%s  %s\n' '7fa998473eae48e0f022feef6f2b060393666a63c03a789a2d7190a959b21c31' "$stage/install.sh" | sha256sum -c -

status=''
for family in --ipv4 --ipv6; do
  if status=$(printf '{"install_id":"%s"}' "$identity" |
    curl "$family" --silent --proto '=https' --max-time 15 -w '%{http_code}' \
    -H 'Content-Type: application/json' --data-binary @- -o "$stage/activation" \
    'https://voipcentra.net/amd-license/enroll-install.php'); then
    [[ "$status" == 200 ]] && break
  fi
done
[[ "$status" == 200 && $(wc -c < "$stage/activation") == 65 ]] &&
  grep -Eq '^[a-f0-9]{64}$' "$stage/activation" ||
  { echo 'Automatic activation unavailable. Verify that this server’s public IP has an eligible license in the VoIP Centra portal.' >&2; exit 1; }
echo 'Registered server verified. Installing VoIP Centra AMD.'
VCAMD_ACTIVATION_FILE="$stage/activation" bash "$stage/install.sh"
