using Toybox.Attention as Attention;
using Toybox.System as System;
using Toybox.Timer as Timer;

enum {
    STRETCH_SIGNAL_SHORT,
    STRETCH_SIGNAL_LONG,
    STRETCH_SIGNAL_DOUBLE
}

class StretchTimer {
    var running = false;
    var stretchActive = false;
    var completedRepetitions = 0;
    var timeRemaining = 0;

    hidden var _lastTick = 0;
    hidden var _backlightTimer;
    hidden var _backlightOn = false;
    hidden var _backlightSeconds = 3;

    function initialize() {
        _backlightTimer = new Timer.Timer();
        reset();
    }

    function reset() {
        running = false;
        stretchActive = false;
        completedRepetitions = 0;
        timeRemaining = StretchSettings.transitionSeconds;
        if (timeRemaining <= 0) {
            beginStretch();
        }
        _lastTick = System.getTimer();
    }

    function applySettingsIfIdle() {
        if (!running) {
            if (stretchActive) {
                timeRemaining = StretchSettings.stretchSeconds;
            } else {
                timeRemaining = StretchSettings.transitionSeconds;
                if (timeRemaining <= 0) {
                    beginStretch();
                }
            }
        }
    }

    function startAutostart() {
        if (!running) {
            if (!stretchActive && timeRemaining <= 0) {
                beginStretch();
            }
            running = true;
            _lastTick = System.getTimer();
        }
    }

    function toggleStart() {
        notify(STRETCH_SIGNAL_SHORT);
        if (!running) {
            if (timeRemaining <= 0) {
                if (stretchActive) {
                    timeRemaining = StretchSettings.stretchSeconds;
                } else {
                    timeRemaining = StretchSettings.transitionSeconds;
                }
            }
            if (!stretchActive && timeRemaining <= 0) {
                beginStretch();
            }
            running = true;
            _lastTick = System.getTimer();
        } else {
            running = false;
        }
        StretchRecorder.toggle();
    }

    function tick() {
        if (!running) {
            if (StretchSettings.modified) {
                StretchSettings.modified = false;
                applySettingsIfIdle();
            }
            return;
        }

        var now = System.getTimer();
        var elapsed = (now - _lastTick) / 1000;
        if (elapsed < 1) {
            return;
        }

        _lastTick += elapsed * 1000;
        while (elapsed > 0 && running) {
            timeRemaining -= 1;
            if (timeRemaining <= 0) {
                advancePhase();
            }
            elapsed -= 1;
        }
    }

    function advancePhase() {
        if (stretchActive) {
            completedRepetitions += 1;
            StretchRecorder.addLap();

            if (StretchSettings.repetitions > 0 && completedRepetitions >= StretchSettings.repetitions) {
                backlightOn();
                notify(STRETCH_SIGNAL_LONG);
                notify(STRETCH_SIGNAL_SHORT);
                notify(STRETCH_SIGNAL_DOUBLE);
                reset();
                return;
            }

            if (StretchSettings.transitionSeconds > 0) {
                stretchActive = false;
                timeRemaining = StretchSettings.transitionSeconds;
                backlightOn();
                notify(STRETCH_SIGNAL_DOUBLE);
            } else {
                beginStretch();
                notify(STRETCH_SIGNAL_DOUBLE);
            }
        } else {
            beginStretch();
            backlightOn();
            notify(STRETCH_SIGNAL_LONG);
        }
    }

    function beginStretch() {
        stretchActive = true;
        timeRemaining = StretchSettings.stretchSeconds;
    }

    function displayRepetition() {
        var current = completedRepetitions + 1;
        if (StretchSettings.repetitions > 0 && current > StretchSettings.repetitions) {
            current = StretchSettings.repetitions;
        }
        if (StretchSettings.repetitions > 0) {
            return current + "/" + StretchSettings.repetitions;
        }
        return current.toString();
    }

    function nextDuration() {
        return stretchActive ? StretchSettings.transitionSeconds : StretchSettings.stretchSeconds;
    }

    function notify(mode) {
        var canVibrate = (Attention has :vibrate) && StretchSettings.vibrate;
        var canTone = (Attention has :playTone) && StretchSettings.sound;

        if (mode == STRETCH_SIGNAL_SHORT) {
            if (canVibrate) {
                Attention.vibrate([new Attention.VibeProfile(50, 150)]);
            }
            if (canTone) {
                Attention.playTone(Attention.TONE_KEY);
            }
        } else if (mode == STRETCH_SIGNAL_LONG) {
            if (canVibrate) {
                Attention.vibrate([
                    new Attention.VibeProfile(50, 150),
                    new Attention.VibeProfile(100, 200),
                    new Attention.VibeProfile(50, 100)
                ]);
            }
            if (canTone) {
                Attention.playTone(Attention.TONE_TIME_ALERT);
            }
        } else if (mode == STRETCH_SIGNAL_DOUBLE) {
            if (canVibrate) {
                Attention.vibrate([
                    new Attention.VibeProfile(25, 150),
                    new Attention.VibeProfile(100, 200),
                    new Attention.VibeProfile(25, 100),
                    new Attention.VibeProfile(0, 200),
                    new Attention.VibeProfile(100, 200),
                    new Attention.VibeProfile(25, 100)
                ]);
            }
            if (canTone) {
                Attention.playTone(Attention.TONE_ALERT_HI);
                Attention.playTone(Attention.TONE_ALERT_LO);
            }
        }
    }

    function backlightOn() {
        if (_backlightOn || !StretchSettings.light || !(Attention has :backlight)) {
            return;
        }
        Attention.backlight(true);
        _backlightOn = true;
        _backlightTimer.start(method(:backlightOff), _backlightSeconds * 1000, false);
    }

    function backlightOff() {
        if (Attention has :backlight) {
            Attention.backlight(false);
        }
        _backlightOn = false;
    }
}
