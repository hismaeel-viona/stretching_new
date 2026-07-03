# Stretch Modern - Setup Guide for Fenix 8 Emulator

This guide provides step-by-step instructions to build and launch the Stretch Modern app in the Garmin ConnectIQ Simulator on a Fenix 8 emulator.

## Prerequisites

You'll need:
- Garmin ConnectIQ SDK (9.2.0 or later)
- A Garmin developer key
- The ConnectIQ Simulator (GUI application, requires display)

## Installation Steps

### 1. Install Garmin ConnectIQ SDK

**On macOS:**
- Install via Garmin SDK Manager: `~/Library/Application Support/Garmin/ConnectIQ/Sdks`

**On Linux (Ubuntu/Debian):**
```bash
# Install dependencies
sudo apt-get update
sudo apt-get install -y python3 curl unzip libsecret-1-0

# Download and install SDK (version 9.2.0 latest as of June 2026)
bash scripts/install-connectiq-sdk.sh
# Or specify a custom install location:
export CONNECTIQ_HOME=${HOME}/connectiq-sdk
bash scripts/install-connectiq-sdk.sh
```

**On Windows:**
- Download from Garmin Developer website or use the SDK Manager installer

### 2. Generate Developer Key

If you don't already have a developer key:
```bash
export CONNECTIQ_HOME=${HOME}/connectiq-sdk
bash scripts/generate-developer-key.sh
```

This creates: `~/.garmin/developer_key.der`

### 3. Add SDK to PATH

Make the ConnectIQ compiler accessible:
```bash
# Temporary (current session)
export CONNECTIQ_HOME=${HOME}/connectiq-sdk
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"

# Or permanently add to ~/.bashrc or ~/.zshrc:
export CONNECTIQ_HOME="${HOME}/connectiq-sdk"
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"
```

### 4. Verify Setup

Check that everything is installed correctly:
```bash
bash scripts/check-env.sh
```

Expected output:
```
monkeyc: /path/to/connectiq-sdk/bin/monkeyc
monkeydo: /path/to/connectiq-sdk/bin/monkeydo
developer key: /home/user/.garmin/developer_key.der
```

## Building the App

### Build for Fenix 8

```bash
# Set environment variables
export CONNECTIQ_HOME=${HOME}/connectiq-sdk
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"

# Build the app (validates code without device specification)
bash scripts/build.sh

# Or build directly with monkeyc
cd /path/to/stretching_new
monkeyc -f monkey.jungle -o bin/StretchModern.prg -y ~/.garmin/developer_key.der
```

## Running in the Simulator

### Method 1: Using the run-sim.sh Script

The script will automatically start the simulator and deploy the app:

```bash
export CONNECTIQ_HOME=${HOME}/connectiq-sdk
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"

# This will build and run (you need to have a display for the simulator)
bash scripts/run-sim.sh fenix5x bin/StretchModern.prg
```

Note: Replace `fenix5x` with any available device (vivoactive3, fenix5, fr935, etc.)

### Method 2: Manual Deployment

1. Start the simulator:
   ```bash
   export CONNECTIQ_HOME=${HOME}/connectiq-sdk
   export PATH="${CONNECTIQ_HOME}/bin:${PATH}"
   connectiq &
   ```

2. Wait for the simulator window to appear and fully load

3. Deploy the app to a device in the simulator:
   ```bash
   export CONNECTIQ_HOME=${HOME}/connectiq-sdk
   export PATH="${CONNECTIQ_HOME}/bin:${PATH}"
   
   # Deploy to fenix5x
   monkeydo bin/StretchModern.prg fenix5x
   ```

## Fenix 8 Support

To add Fenix 8 to the supported devices:

1. Update [manifest.xml](manifest.xml):
   ```xml
   <iq:product id="fenix8"/>
   ```

2. Add to the `<iq:products>` section

Note: Fenix 8 requires the corresponding device package in the ConnectIQ SDK. It may not be available in older SDK versions. Check Garmin's developer documentation for the latest SDK version that supports Fenix 8.

## Troubleshooting

### "Invalid device id" Error

This means the device package isn't installed in the SDK. Solutions:
- Update to the latest SDK version
- Use a supported device like `fenix5x` instead
- Check available devices by looking at [manifest.xml](manifest.xml)

### Simulator Won't Start

- Ensure you have a display server running (X11/Wayland on Linux)
- On Linux, you may need to install additional dependencies: `libsecret-1-0`, `libx11-6`
- Use a remote display if on SSH: `export DISPLAY=:0` (adjust number as needed)

### Build Fails with SDK Errors

- Run `bash scripts/check-env.sh` to verify SDK installation
- Ensure developer key exists: `ls -la ~/.garmin/developer_key.der`
- Update CONNECTIQ_HOME: `export CONNECTIQ_HOME=/path/to/sdk`

## Project Structure

- `manifest.xml` - App configuration and supported devices
- `monkey.jungle` - Build configuration
- `scripts/` - Build and deployment scripts
- `source/` - Monkey C source code
- `resources/` - Localized strings, assets, and UI definitions
- `bin/` - Compiled output

## Building Store Package

To create a store-ready `.iq` package for all devices in the manifest:

```bash
export CONNECTIQ_HOME=${HOME}/connectiq-sdk
export PATH="${CONNECTIQ_HOME}/bin:${PATH}"

monkeyc -f monkey.jungle -o bin/StretchModern.iq -y ~/.garmin/developer_key.der -e
```

## Resources

- [Garmin ConnectIQ Developer Docs](https://developer.garmin.com/connect-iq/sdk/)
- [Monkey C Reference](https://developer.garmin.com/connect-iq/monkey-c/)
- [Device Support](https://developer.garmin.com/connect-iq/compatible-devices/)
