#!/usr/bin/env bash
set -euo pipefail

out="${1:-${HOME}/.garmin/developer_key.der}"
tmp="${out%.der}.pem"

mkdir -p "$(dirname "${out}")"
openssl genrsa -out "${tmp}" 4096 >/dev/null 2>&1
openssl pkcs8 -topk8 -inform PEM -outform DER -in "${tmp}" -out "${out}" -nocrypt
rm -f "${tmp}"
echo "Generated Garmin developer key: ${out}"
