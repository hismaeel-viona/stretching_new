# Stretch / Dehnen Feature Inventory

Source app: Garmin Connect IQ Store app `277002f0-29ab-4b08-98dd-f2ea045bf1d6`, original repository `HerrRiebmann/Stretch`.

## Core Behavior

- Two-phase interval timer: stretch phase and transition/rest phase.
- Default stretch duration: 45 seconds.
- Default transition duration: 5 seconds, allowed to be zero.
- Repetition limit: `0` means no automatic stop; positive values stop after that many completed stretch intervals.
- Start/stop by Enter/Start. Back/Esc pauses when running and otherwise exits.
- Optional autostart begins timer and recording when the view opens.

## Notifications

- Short signal on manual start/stop.
- Long signal when transition ends and stretching begins.
- Double signal when stretching ends and transition begins.
- Optional vibration, tone, and 3-second backlight, guarded by API availability.

## Recording

- Optional ActivityRecording session named by app setting.
- Uses training/flexibility sport where available.
- Adds laps at stretch interval boundaries.
- Saves custom FIT summary fields: repetitions, stretch interval duration, transition interval duration, plus stock-compatible duration fields used by the legacy app.

## UI

- Black background, blue separator line under the top status row.
- Top row: heart rate, phone connected indicator, notification count, recording indicator, clock.
- Center: large countdown, green during stretch and red during transition.
- Above countdown: active phase label.
- Bottom: current/target repetition and next phase label plus next duration.
- Store screenshots show square and round devices; use responsive positioning instead of fixed old layouts.

## Locales

Base/English, German, Italian, Spanish, and Swedish labels are present in the original app and should remain.
