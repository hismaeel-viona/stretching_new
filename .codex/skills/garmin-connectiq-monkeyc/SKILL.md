---
name: garmin-connectiq-monkeyc
description: Build, modernize, debug, or review Garmin Connect IQ apps written in Monkey C, including manifests, resources, app settings, activity recording, sensors, FIT fields, simulator builds, and Store-oriented packaging.
---

# Garmin Connect IQ Monkey C

Use this skill for Garmin Connect IQ watch apps, widgets, data fields, watch faces, Monkey C code, `manifest.xml`, `monkey.jungle`, resources, app settings, FIT contributions, sensors, and simulator build/run tasks.

## Workflow

1. Read `manifest.xml`, `monkey.jungle`, `resources/**`, `source/**`, and any `README` before editing.
2. Identify app type and minimum SDK from the manifest. Keep permissions narrow and tied to actual API use.
3. Prefer responsive drawing or shared layouts over large copied device-specific layouts unless the repo already requires them.
4. Keep app settings in `resources/properties.xml` and `resources/settings.xml`; mirror localized labels in language resource folders.
5. For recording apps, guard `Toybox.ActivityRecording` and `Toybox.FitContributor` with `Toybox has :ModuleName`.
6. If the SDK is missing, run `scripts/install-connectiq-sdk.sh latest`; if a local test key is missing, run `scripts/generate-developer-key.sh`.
7. Validate with `scripts/check-env.sh`, then `scripts/build.sh`. Use `scripts/build.sh <device>` only after SDK Manager device packages are installed.

## Project Conventions

- Entry point: `App.AppBase` subclass returns `[view, delegate]` from `getInitialView()`.
- Main UI: `WatchUi.View` owns drawing and sensor display; `BehaviorDelegate` owns key/menu handling.
- Timers: use `Toybox.Timer.Timer` for periodic callbacks, but derive elapsed seconds from `System.getTimer()` to avoid callback drift.
- Settings: use app properties to preserve compatibility with Connect IQ app settings.
- FIT fields: define matching `resources/fitContributions.xml` and create runtime fields only after starting the recording session.
- Simulator build command:

```bash
monkeyc -f monkey.jungle -o bin/App.prg -y "$DEVELOPER_KEY"
```

## References

- See `references/stretch-app-analysis.md` for the rebuilt Stretch/Dehnen feature inventory.
- Official Garmin docs to consult when details are needed:
  - https://developer.garmin.com/connect-iq/reference-guides/monkey-c-reference/
  - https://developer.garmin.com/connect-iq/reference-guides/jungle-reference/
  - https://developer.garmin.com/connect-iq/reference-guides/monkey-c-command-line-setup/
  - https://developer.garmin.com/connect-iq/core-topics/manifest-and-permissions/
  - https://developer.garmin.com/connect-iq/core-topics/properties-and-app-settings/
  - https://developer.garmin.com/connect-iq/core-topics/user-interface/
  - https://developer.garmin.com/connect-iq/core-topics/input-handling/
  - https://developer.garmin.com/connect-iq/core-topics/activity-recording/
  - https://developer.garmin.com/connect-iq/core-topics/sensors/
