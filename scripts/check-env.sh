#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "${script_dir}/common.sh"

missing=0
setup_sdk_path

if command -v monkeyc >/dev/null 2>&1; then
  echo "monkeyc: $(command -v monkeyc)"
else
  echo "monkeyc: missing"
  missing=1
fi

if command -v monkeydo >/dev/null 2>&1; then
  echo "monkeydo: $(command -v monkeydo)"
else
  echo "monkeydo: missing (only needed for simulator run)"
fi

key="$(resolve_key)"
if [[ -n "${key}" && -f "${key}" ]]; then
  echo "developer key: ${key}"
else
  echo "developer key: missing (run scripts/generate-developer-key.sh)"
  missing=1
fi

if [[ "${missing}" -ne 0 ]]; then
  echo
  echo "Install the Garmin Connect IQ SDK and set DEVELOPER_KEY before building."
  echo "Docs: https://developer.garmin.com/connect-iq/sdk/"
  exit 1
fi
