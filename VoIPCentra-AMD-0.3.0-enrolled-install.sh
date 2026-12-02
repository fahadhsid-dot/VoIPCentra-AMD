#!/usr/bin/env bash
set -euo pipefail
umask 077

[[ $EUID == 0 && $# == 0 ]] || { echo 'Run the portal command as root.' >&2; exit 1; }
if [[ -e /opt/voipcentra-amd-pilot || -e /etc/voipcentra-amd || -e /var/lib/voipcentra-amd-license ]]; then
  echo 'VoIP Centra AMD is already installed. Check its current status before reinstalling.' >&2
  exit 1
fi
IFS= read -r token
[[ $token =~ ^[a-f0-9]{64}$ ]] || { echo 'Copy a new one-time install command from the portal.' >&2; exit 1; }

stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
curl_common=(--fail --silent --show-error --proto '=https' --max-time 30)
installer_url='https://raw.githubusercontent.com/fahadhsid-dot/VoIPCentra-AMD/e566e7ba980cc022df4c684aef48bef286365787/VoIPCentra-AMD-0.3.0-cluster-install.sh'
curl "${curl_common[@]}" -o "$stage/install.sh" "$installer_url"
printf '%s  %s\n' '7fa998473eae48e0f022feef6f2b060393666a63c03a789a2d7190a959b21c31' "$stage/install.sh" | sha256sum -c -

if ! printf '%s' "$token" | curl "${curl_common[@]}" -H 'Content-Type: text/plain' \
  --data-binary @- -o "$stage/activation" 'https://voipcentra.net/amd-license/enroll-install.php'; then
  echo 'Activation failed. Run a fresh command from the portal on the registered server.' >&2
  exit 1
fi
unset token
[[ $(wc -c < "$stage/activation") == 65 ]] && grep -Eq '^[a-f0-9]{64}$' "$stage/activation" ||
  { echo 'Invalid activation response.' >&2; exit 1; }
VCAMD_ACTIVATION_FILE="$stage/activation" bash "$stage/install.sh"
