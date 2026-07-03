#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "${script_dir}/common.sh"

device="${1:-}"
out="${2:-bin/StretchModern.prg}"
setup_sdk_path
key="$(resolve_key)"

if ! command -v monkeyc >/dev/null 2>&1; then
  echo "monkeyc is not available. Install the Garmin Connect IQ SDK first." >&2
  exit 1
fi

if [[ -z "${key}" || ! -f "${key}" ]]; then
  echo "Developer key not found. Run scripts/generate-developer-key.sh or set DEVELOPER_KEY." >&2
  exit 1
fi

mkdir -p "$(dirname "${out}")"
if [[ "${out}" == *.iq ]]; then
  # Store package for every product in the manifest.
  monkeyc -f monkey.jungle -o "${out}" -y "${key}" -e
  echo "Packaged ${out} (all products)"
elif [[ -n "${device}" ]]; then
  monkeyc -f monkey.jungle -o "${out}" -y "${key}" -d "${device}"
  echo "Built ${out} for ${device}"
else
  monkeyc -f monkey.jungle -o "${out}" -y "${key}"
  echo "Built ${out}"
fi
