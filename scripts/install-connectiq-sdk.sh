#!/usr/bin/env bash
set -euo pipefail

version="${1:-latest}"
install_dir="${CONNECTIQ_HOME:-/opt/connectiq-sdk}"
sdk_index="https://developer.garmin.com/downloads/connect-iq/sdks/sdks.json"
tmp_dir="${TMPDIR:-/tmp}/connectiq-sdk-install"

mkdir -p "${tmp_dir}"

python3 - "$sdk_index" "$version" > "${tmp_dir}/sdk.env" <<'PY'
import json
import shlex
import sys
import urllib.request

index_url, requested = sys.argv[1], sys.argv[2]
with urllib.request.urlopen(index_url) as response:
    sdks = json.load(response)

if requested == "latest":
    sdk = sdks[-1]
else:
    matches = [item for item in sdks if item["version"] == requested]
    if not matches:
        raise SystemExit(f"SDK version not found: {requested}")
    sdk = matches[0]

base = "https://developer.garmin.com/downloads/connect-iq/sdks/"
values = {
    "SDK_VERSION": sdk["version"],
    "SDK_RELEASE": sdk["release"],
    "SDK_FILE": sdk["linux"],
    "SDK_URL": base + sdk["linux"],
}
for key, value in values.items():
    print(f"{key}={shlex.quote(value)}")
PY

# shellcheck disable=SC1091
source "${tmp_dir}/sdk.env"

zip_path="${tmp_dir}/${SDK_FILE}"
echo "Downloading Connect IQ SDK ${SDK_VERSION} (${SDK_RELEASE})"
curl -L --fail --output "${zip_path}" "${SDK_URL}"

rm -rf "${tmp_dir}/extract"
mkdir -p "${tmp_dir}/extract"
unzip -q "${zip_path}" -d "${tmp_dir}/extract"

sdk_root="$(find "${tmp_dir}/extract" -maxdepth 2 -type f -name monkeyc -printf '%h\n' | head -n 1)"
if [[ -z "${sdk_root}" ]]; then
  echo "Could not find monkeyc in downloaded SDK." >&2
  exit 1
fi

mkdir -p "$(dirname "${install_dir}")"
rm -rf "${install_dir}"
mv "$(dirname "${sdk_root}")" "${install_dir}"

echo "Installed Connect IQ SDK ${SDK_VERSION} to ${install_dir}"
echo "Add ${install_dir}/bin to PATH or set CONNECTIQ_HOME=${install_dir}."
