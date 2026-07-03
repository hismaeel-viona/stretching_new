#!/usr/bin/env bash
# Shared helpers for the build/run scripts.
# Resolves the Connect IQ SDK on PATH and the Garmin developer key across the
# common locations (macOS SDK Manager, ~/.garmin, ~/.Garmin, /opt CI install).

# Put the Connect IQ SDK bin on PATH if it isn't already.
setup_sdk_path() {
  if command -v monkeyc >/dev/null 2>&1; then
    return 0
  fi

  local candidates=()
  if [[ -n "${CONNECTIQ_HOME:-}" ]]; then
    candidates+=("${CONNECTIQ_HOME}/bin")
  fi
  candidates+=("/opt/connectiq-sdk/bin")

  # macOS SDK Manager: pick the current SDK, else the newest installed one.
  local cfg="${HOME}/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg"
  if [[ -f "${cfg}" ]]; then
    candidates+=("$(tr -d '\n' < "${cfg}")/bin")
  fi
  local sdks_dir="${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks"
  if [[ -d "${sdks_dir}" ]]; then
    local newest
    newest="$(ls -1d "${sdks_dir}"/*/ 2>/dev/null | sort | tail -n 1)"
    [[ -n "${newest}" ]] && candidates+=("${newest%/}/bin")
  fi

  local dir
  for dir in "${candidates[@]}"; do
    if [[ -x "${dir}/monkeyc" ]]; then
      export PATH="${dir}:${PATH}"
      return 0
    fi
  done
}

# Echo the path to the developer key, or empty if none found.
resolve_key() {
  if [[ -n "${DEVELOPER_KEY:-}" ]]; then
    echo "${DEVELOPER_KEY}"
    return 0
  fi
  local candidates=(
    "${HOME}/.garmin/developer_key.der"
    "${HOME}/.Garmin/ConnectIQ/developer_key.der"
    "${HOME}/.Garmin/developer_key.der"
  )
  local key
  for key in "${candidates[@]}"; do
    if [[ -f "${key}" ]]; then
      echo "${key}"
      return 0
    fi
  done
  echo ""
}
