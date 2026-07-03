using Toybox.Application as App;
using Toybox.WatchUi as Ui;

var StretchSettings;
var StretchTimerModel;
var StretchRecorder;

class StretchApp extends App.AppBase {
    function initialize() {
        AppBase.initialize();
        StretchSettings = new StretchSetup();
        StretchTimerModel = new StretchTimer();
        StretchRecorder = new ActivityRecorder();
    }

    function onStart(state) {
    }

    function onStop(state) {
        StretchSettings.store();
        StretchRecorder.save();
    }

    function getInitialView() {
        return [new StretchView(), new StretchDelegate()];
    }

    function onSettingsChanged() {
        StretchSettings.load();
        StretchTimerModel.applySettingsIfIdle();
    }
}
