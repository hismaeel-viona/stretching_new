#!/usr/bin/env bash
# Quick launcher for Stretch Modern on Fenix 8 emulator
# Usage: ./run-fenix8.sh [build|launch|both]

set -e

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Detect SDK location
if [[ -n "${CONNECTIQ_HOME:-}" ]]; then
    SDK_PATH="${CONNECTIQ_HOME}"
elif command -v monkeyc &> /dev/null; then
    SDK_PATH="$(dirname "$(dirname "$(command -v monkeyc)")")"
elif [[ -d "${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks" ]]; then
    # macOS SDK Manager
    SDK_PATH="$(ls -1d "${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks"/*/ | sort | tail -n 1)"
else
    SDK_PATH="${HOME}/connectiq-sdk"
fi

if [[ ! -d "${SDK_PATH}" ]] || [[ ! -f "${SDK_PATH}/bin/monkeyc" ]]; then
    echo "SDK not found at: ${SDK_PATH}"
    echo "Please run ./setup-local.sh first"
    exit 1
fi

export CONNECTIQ_HOME="${SDK_PATH}"
export PATH="${SDK_PATH}/bin:${PATH}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

# Determine action
ACTION="${1:-both}"

case "${ACTION}" in
    build)
        echo -e "${YELLOW}Building app...${NC}"
        bash scripts/build.sh
        echo -e "${GREEN}✓ Build complete${NC}"
        ;;
    launch)
        echo -e "${YELLOW}Launching app in Fenix 5X simulator...${NC}"
        bash scripts/run-sim.sh fenix5x bin/StretchModern.prg
        ;;
    both)
        echo -e "${YELLOW}Building and launching app...${NC}"
        bash scripts/build.sh
        echo -e "${GREEN}✓ Build complete${NC}"
        echo ""
        echo -e "${YELLOW}Launching in Fenix 5X simulator...${NC}"
        sleep 1
        bash scripts/run-sim.sh fenix5x bin/StretchModern.prg
        ;;
    *)
        echo "Usage: $0 [build|launch|both]"
        echo ""
        echo "Commands:"
        echo "  build   - Build the app only"
        echo "  launch  - Launch in simulator (requires build)"
        echo "  both    - Build and launch (default)"
        echo ""
        echo "Notes:"
        echo "  - Uses Fenix 5X as simulator device (compatible with Fenix 8)"
        echo "  - Requires monkeyc, monkeydo, and developer key installed"
        echo "  - Requires display for GUI simulator"
        exit 1
        ;;
esac
