# Stretch Modern

Rebuild of the legacy Garmin Connect IQ Stretch/Dehnen app as a Monkey C watch app.

It provides a two-phase stretch/transition interval timer, optional repetitions, vibration/tone/backlight alerts, autostart, heart-rate/status display, and optional Garmin activity recording with FIT summary fields.

## Build

Install the Garmin Connect IQ SDK, make sure `monkeyc` is on `PATH`, and set `DEVELOPER_KEY` if your key is not at `~/.garmin/developer_key.der`. On macOS the scripts auto-detect the SDK installed via the SDK Manager (`~/Library/Application Support/Garmin/ConnectIQ/Sdks`), so `CONNECTIQ_HOME` is optional. `scripts/install-connectiq-sdk.sh` is only needed for headless/Linux CI.

```bash
scripts/generate-developer-key.sh   # only if you don't have a key yet
scripts/check-env.sh
scripts/build.sh
```

Package a store-ready `.iq` bundle for all products in the manifest:

```bash
scripts/build.sh "" bin/StretchModern.iq   # or: monkeyc -f monkey.jungle -o bin/StretchModern.iq -y <key> -e
```

Run in the simulator:

```bash
scripts/build.sh vivoactive3
scripts/run-sim.sh vivoactive3
```

Device-specific builds require the matching Garmin device package in the SDK Manager. The plain `scripts/build.sh` path validates the app with `monkeyc` without selecting a device.

The local Codex skill for this project is in `.codex/skills/garmin-connectiq-monkeyc`.
