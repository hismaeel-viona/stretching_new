#!/usr/bin/env bash
# Environment setup for Stretch Modern development
# Source this file to set up your environment: source ./env.sh

# Detect SDK location
if [[ -z "${CONNECTIQ_HOME}" ]]; then
    if command -v monkeyc &> /dev/null; then
        # Already in PATH, just find the installation directory
        CONNECTIQ_HOME="$(dirname "$(dirname "$(command -v monkeyc)")")"
    elif [[ -d "${HOME}/connectiq-sdk" ]]; then
        CONNECTIQ_HOME="${HOME}/connectiq-sdk"
    elif [[ -d "${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks" ]]; then
        # macOS SDK Manager - get the newest/current SDK
        CONNECTIQ_HOME="$(ls -1d "${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks"/*/ | sort | tail -n 1)"
    elif [[ -d "/opt/connectiq-sdk" ]]; then
        CONNECTIQ_HOME="/opt/connectiq-sdk"
    else
        echo "Warning: Could not automatically detect ConnectIQ SDK"
        echo "Please set CONNECTIQ_HOME manually or run setup-local.sh"
        return 1
    fi
fi

# Export environment variables
export CONNECTIQ_HOME
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"
export DEVELOPER_KEY="${HOME}/.garmin/developer_key.der"

# Print status
echo "✓ ConnectIQ environment loaded"
echo "  CONNECTIQ_HOME: ${CONNECTIQ_HOME}"
echo "  monkeyc: $(which monkeyc)"
echo "  monkeydo: $(which monkeydo 2>/dev/null || echo 'not found')"
echo "  developer key: $([ -f "${DEVELOPER_KEY}" ] && echo "found" || echo "not found")"
