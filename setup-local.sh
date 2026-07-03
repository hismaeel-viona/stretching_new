#!/usr/bin/env bash
# Setup script for Stretch Modern on Fenix 8
# Run this on your local machine (macOS, Linux) to set up the complete environment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Stretch Modern - Fenix 8 Setup ===${NC}\n"

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
    SDK_PATH="${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks"
    KEY_PATH="${HOME}/.garmin/developer_key.der"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
    SDK_PATH="${HOME}/connectiq-sdk"
    KEY_PATH="${HOME}/.garmin/developer_key.der"
else
    echo -e "${RED}Unsupported OS. Please install SDK manually.${NC}"
    exit 1
fi

echo "Detected OS: $OS"
echo "SDK Path: $SDK_PATH"
echo "Key Path: $KEY_PATH"
echo ""

# Step 1: Check/Install SDK
echo -e "${YELLOW}Step 1: Checking Garmin ConnectIQ SDK...${NC}"
if command -v monkeyc &> /dev/null; then
    echo -e "${GREEN}✓ SDK already installed${NC}"
    echo "  Location: $(which monkeyc)"
else
    if [[ "$OS" == "linux" ]]; then
        echo -e "${YELLOW}Installing dependencies...${NC}"
        sudo apt-get update
        sudo apt-get install -y python3 curl unzip libsecret-1-0 libx11-6
        
        echo -e "${YELLOW}Installing ConnectIQ SDK to ${SDK_PATH}...${NC}"
        export CONNECTIQ_HOME="${SDK_PATH}"
        bash scripts/install-connectiq-sdk.sh
    elif [[ "$OS" == "macos" ]]; then
        echo -e "${RED}Please install Garmin ConnectIQ SDK via SDK Manager:${NC}"
        echo "  1. Download from: https://developer.garmin.com/connect-iq/sdk/"
        echo "  2. Or use: brew install garmin-connectiq-sdk (if available)"
        exit 1
    fi
fi

# Set up SDK in PATH if needed
export CONNECTIQ_HOME="${SDK_PATH}"
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"

echo ""
echo -e "${YELLOW}Step 2: Checking Developer Key...${NC}"
if [[ -f "${KEY_PATH}" ]]; then
    echo -e "${GREEN}✓ Developer key found${NC}"
    echo "  Location: ${KEY_PATH}"
else
    echo -e "${YELLOW}Generating developer key...${NC}"
    mkdir -p "$(dirname "${KEY_PATH}")"
    bash scripts/generate-developer-key.sh
fi

echo ""
echo -e "${YELLOW}Step 3: Verifying environment...${NC}"
bash scripts/check-env.sh

echo ""
echo -e "${GREEN}=== Setup Complete ===${NC}\n"
echo "Next steps:"
echo "  1. Build the app:"
echo "     bash scripts/build.sh"
echo ""
echo "  2. Run in simulator (choose one device):"
echo "     bash scripts/run-sim.sh fenix5x bin/StretchModern.prg"
echo ""
echo "     Available devices in manifest:"
grep -oP 'id="\\K[^"]+' manifest.xml | grep -E '^(vivoactive|fenix|fr|approach|d2)' | sort | uniq | sed 's/^/       - /'
echo ""
echo "  3. For Fenix 8 support, update manifest.xml and add:"
echo "     <iq:product id=\"fenix8\"/>"
echo ""
echo "Documentation: see SETUP_GUIDE.md"
