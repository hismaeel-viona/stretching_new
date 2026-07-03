using Toybox.Activity as Activity;
using Toybox.ActivityRecording as ActivityRecording;
using Toybox.FitContributor as Fit;
using Toybox.System as System;
using Toybox.WatchUi as Ui;

class ActivityRecorder {
    var session = null;
    var supportsRecording = false;
    var repetitionField = null;
    var stretchField = null;
    var transitionField = null;
    var stretchTotalField = null;
    var transitionTotalField = null;
    hidden var _fieldsCreated = false;

    function initialize() {
        supportsRecording = Toybox has :ActivityRecording;
    }

    function toggle() {
        if (!StretchSettings.recording || !supportsRecording) {
            return;
        }

        if (session == null) {
            createSession();
        }
        if (session == null) {
            return;   // creation failed or not supported on this device
        }

        if (session.isRecording()) {
            session.stop();
        } else {
            session.start();
            createFields();
        }
    }

    function createSession() {
        var name = StretchSettings.activityName;
        if (name == null || name == "") {
            name = Ui.loadResource(Rez.Strings.main_label_Stretch);
        }
        try {
            session = ActivityRecording.createSession({
                :name => name,
                :sport => Activity.SPORT_TRAINING,
                :subSport => Activity.SUB_SPORT_FLEXIBILITY_TRAINING
            });
        } catch (ex) {
            session = null;   // graceful degradation, keep the timer running
        }
    }

    function createFields() {
        if (_fieldsCreated || session == null || !(Toybox has :FitContributor)) {
            return;
        }

        // FIT fields must be created on the session so they land in its FIT file.
        repetitionField = session.createField(Ui.loadResource(Rez.Strings.menu_label_Rep), 0, Fit.DATA_TYPE_UINT16, {
            :mesgType => Fit.MESG_TYPE_SESSION,
            :units => Ui.loadResource(Rez.Strings.unit_Rep)
        });
        stretchField = session.createField(Ui.loadResource(Rez.Strings.menu_label_Timer), 1, Fit.DATA_TYPE_UINT32, {
            :mesgType => Fit.MESG_TYPE_SESSION,
            :units => Ui.loadResource(Rez.Strings.unit_Duration)
        });
        transitionField = session.createField(Ui.loadResource(Rez.Strings.menu_label_Rest), 2, Fit.DATA_TYPE_UINT16, {
            :mesgType => Fit.MESG_TYPE_SESSION,
            :units => Ui.loadResource(Rez.Strings.unit_Duration)
        });
        stretchTotalField = session.createField(Ui.loadResource(Rez.Strings.TimeInPowerZone), 3, Fit.DATA_TYPE_UINT32, {
            :mesgType => Fit.MESG_TYPE_SESSION,
            :units => Ui.loadResource(Rez.Strings.unit_Duration)
        });
        transitionTotalField = session.createField(Ui.loadResource(Rez.Strings.TimeStanding), 4, Fit.DATA_TYPE_UINT32, {
            :mesgType => Fit.MESG_TYPE_SESSION,
            :units => Ui.loadResource(Rez.Strings.unit_Duration)
        });
        _fieldsCreated = true;
        storeFields();
    }

    function storeFields() {
        var completed = StretchTimerModel.completedRepetitions;
        if (repetitionField != null) {
            repetitionField.setData(completed);
        }
        if (stretchField != null) {
            stretchField.setData(StretchSettings.stretchSeconds);
        }
        if (transitionField != null) {
            transitionField.setData(StretchSettings.transitionSeconds);
        }
        if (stretchTotalField != null) {
            stretchTotalField.setData(StretchSettings.stretchSeconds * completed);
        }
        if (transitionTotalField != null) {
            transitionTotalField.setData(StretchSettings.transitionSeconds * completed);
        }
    }

    function addLap() {
        if (isRecording()) {
            session.addLap();
        }
    }

    function save() {
        if (!supportsRecording || session == null) {
            return;
        }

        if (session.isRecording()) {
            session.stop();
        }

        if (StretchSettings.recording) {
            storeFields();
            session.save();
        } else {
            session.discard();
        }
        session = null;
        _fieldsCreated = false;
        repetitionField = null;
        stretchField = null;
        transitionField = null;
        stretchTotalField = null;
        transitionTotalField = null;
    }

    function isRecording() {
        return StretchSettings.recording && supportsRecording && session != null && session.isRecording();
    }
}
