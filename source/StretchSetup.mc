using Toybox.Application as App;

class StretchSetup {
    var stretchSeconds = 45;
    var transitionSeconds = 5;
    var repetitions = 0;
    var vibrate = true;
    var sound = false;
    var light = false;
    var autostart = false;
    var recording = false;
    var activityName = null;
    var modified = false;

    function initialize() {
        load();
    }

    function readValue(app, key, defaultValue) {
        var value = app.getProperty(key);
        return value == null ? defaultValue : value;
    }

    function load() {
        var app = App.getApp();
        migrateLegacyProperties(app);

        stretchSeconds = readValue(app, "Timer_KEY", 45);
        transitionSeconds = readValue(app, "Rest_KEY", 5);
        repetitions = readValue(app, "Repetition_KEY", 0);
        vibrate = readValue(app, "Vibrate_KEY", true);
        sound = readValue(app, "Sound_KEY", false);
        light = readValue(app, "Light_KEY", false);
        autostart = readValue(app, "Autostart_KEY", false);
        recording = readValue(app, "Recording_KEY", false);

        // Keep null/empty when unset; the default label is resolved lazily in
        // ActivityRecorder.createSession so we never persist a localized default.
        activityName = app.getProperty("ActivityName_KEY");
    }

    function store() {
        var app = App.getApp();
        app.setProperty("Timer_KEY", stretchSeconds);
        app.setProperty("Rest_KEY", transitionSeconds);
        app.setProperty("Repetition_KEY", repetitions);
        app.setProperty("Vibrate_KEY", vibrate);
        app.setProperty("Sound_KEY", sound);
        app.setProperty("Light_KEY", light);
        app.setProperty("Autostart_KEY", autostart);
        app.setProperty("Recording_KEY", recording);
        app.setProperty("ActivityName_KEY", activityName == null ? "" : activityName);
        modified = false;
    }

    function migrateLegacyProperties(app) {
        var oldRepetition = app.getProperty("Reputation_KEY");
        if (oldRepetition != null && app.getProperty("Repetition_KEY") == null) {
            app.setProperty("Repetition_KEY", oldRepetition);
            app.deleteProperty("Reputation_KEY");
        }
    }

    function markModified() {
        modified = true;
    }
}
