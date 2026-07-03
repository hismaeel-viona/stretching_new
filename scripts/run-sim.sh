#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "${script_dir}/common.sh"

device="${1:-vivoactive3}"
prg="${2:-bin/StretchModern.prg}"
setup_sdk_path

if [[ ! -f "${prg}" ]]; then
  "${script_dir}/build.sh" "${device}" "${prg}"
fi

if ! command -v connectiq >/dev/null 2>&1; then
  echo "connectiq (simulator) is not available. Install the Garmin Connect IQ SDK first." >&2
  exit 1
fi

# The simulator app must be running before monkeydo can connect to it.
if ! pgrep -f "simulator" >/dev/null 2>&1; then
  connectiq >/dev/null 2>&1 &
  sleep 3
fi

monkeydo "${prg}" "${device}"
