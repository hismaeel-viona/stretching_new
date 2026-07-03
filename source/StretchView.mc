using Toybox.Graphics as Gfx;
using Toybox.Sensor as Sensor;
using Toybox.System as System;
using Toybox.Timer as Timer;
using Toybox.WatchUi as Ui;

class StretchView extends Ui.View {
    hidden var _timer;
    hidden var _heartRate = null;
    hidden var _hasPhoneStatus = null;
    hidden var _hasNotificationCount = null;

    function initialize() {
        View.initialize();
        _timer = new Timer.Timer();

        if (StretchSettings.autostart) {
            StretchTimerModel.startAutostart();
            StretchRecorder.toggle();
        }
    }

    function onLayout(dc) {
    }

    function onShow() {
        enableHeartRate();
        onTimer();
        _timer.start(method(:onTimer), 250, true);
    }

    function onHide() {
        _timer.stop();
        disableHeartRate();
    }

    function enableHeartRate() {
        if (Toybox has :Sensor) {
            if (Sensor has :setEnabledSensors) {
                Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
            }
            if (Sensor has :enableSensorEvents) {
                Sensor.enableSensorEvents(method(:onSensor));
            }
        }
    }

    function disableHeartRate() {
        if (Toybox has :Sensor) {
            if (Sensor has :enableSensorEvents) {
                Sensor.enableSensorEvents(null);
            }
            if (Sensor has :setEnabledSensors) {
                Sensor.setEnabledSensors([]);
            }
        }
        _heartRate = null;
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var margin = width < height ? width / 18 : height / 18;
        var topY = margin / 2;
        var statusBottom = margin + 18;
        var activeLabelY = statusBottom + 4;
        var timerY = height / 2 - 44;
        var bottomY = height - margin - 34;
        var timerFont = pickTimerFont(dc, width);
        var phaseColor = StretchTimerModel.stretchActive ? Gfx.COLOR_GREEN : Gfx.COLOR_RED;

        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.clear();
        drawStatus(dc, width, topY, margin);

        dc.setColor(Gfx.COLOR_BLUE, Gfx.COLOR_BLACK);
        dc.drawLine(margin, statusBottom, width - margin, statusBottom);

        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.drawText(margin, activeLabelY, Gfx.FONT_SMALL, activeLabel(), Gfx.TEXT_JUSTIFY_LEFT);

        dc.setColor(phaseColor, Gfx.COLOR_BLACK);
        dc.drawText(width / 2, timerY, timerFont, formatSeconds(StretchTimerModel.timeRemaining), Gfx.TEXT_JUSTIFY_CENTER);

        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.drawText(margin, bottomY, Gfx.FONT_MEDIUM, StretchTimerModel.displayRepetition(), Gfx.TEXT_JUSTIFY_LEFT);
        dc.drawText(width - margin - 48, bottomY + 4, Gfx.FONT_SMALL, nextLabel(), Gfx.TEXT_JUSTIFY_RIGHT);
        dc.drawText(width - margin, bottomY, Gfx.FONT_MEDIUM, formatSeconds(StretchTimerModel.nextDuration()), Gfx.TEXT_JUSTIFY_RIGHT);
    }

    function pickTimerFont(dc, width) {
        var text = formatSeconds(StretchTimerModel.timeRemaining);
        if (dc.getTextWidthInPixels(text, Gfx.FONT_NUMBER_THAI_HOT) < width - 20) {
            return Gfx.FONT_NUMBER_THAI_HOT;
        }
        if (dc.getTextWidthInPixels(text, Gfx.FONT_NUMBER_MEDIUM) < width - 20) {
            return Gfx.FONT_NUMBER_MEDIUM;
        }
        return Gfx.FONT_LARGE;
    }

    function drawStatus(dc, width, y, margin) {
        var settings = System.getDeviceSettings();
        if (_hasPhoneStatus == null) {
            _hasPhoneStatus = settings has :phoneConnected;
        }
        if (_hasNotificationCount == null) {
            _hasNotificationCount = settings has :notificationCount;
        }

        var x = margin;
        if (_heartRate != null) {
            drawHeart(dc, x + 6, y + 8);
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
            dc.drawText(x + 18, y, Gfx.FONT_SMALL, _heartRate.toString(), Gfx.TEXT_JUSTIFY_LEFT);
            x += 54;
        }

        if (_hasPhoneStatus && settings.phoneConnected) {
            drawBluetooth(dc, x + 8, y + 9);
            x += 28;
        }

        if (_hasNotificationCount && settings.notificationCount > 0) {
            drawMessage(dc, x + 8, y + 9);
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
            dc.drawText(x + 18, y, Gfx.FONT_SMALL, settings.notificationCount.toString(), Gfx.TEXT_JUSTIFY_LEFT);
            x += 42;
        }

        if (StretchRecorder.isRecording()) {
            dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_BLACK);
            dc.fillCircle(x + 7, y + 8, 5);
        }

        var clock = System.getClockTime();
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.drawText(width - margin, y, Gfx.FONT_SMALL, pad2(clock.hour) + ":" + pad2(clock.min), Gfx.TEXT_JUSTIFY_RIGHT);
    }

    function drawHeart(dc, x, y) {
        dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_BLACK);
        dc.fillCircle(x - 3, y - 2, 4);
        dc.fillCircle(x + 3, y - 2, 4);
        dc.fillPolygon([[x - 8, y], [x + 8, y], [x, y + 9]]);
    }

    function drawBluetooth(dc, x, y) {
        dc.setColor(Gfx.COLOR_BLUE, Gfx.COLOR_BLACK);
        dc.drawLine(x, y - 9, x, y + 9);
        dc.drawLine(x, y - 9, x + 7, y - 3);
        dc.drawLine(x + 7, y - 3, x - 5, y + 6);
        dc.drawLine(x, y + 9, x + 7, y + 3);
        dc.drawLine(x + 7, y + 3, x - 5, y - 6);
    }

    function drawMessage(dc, x, y) {
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.drawRectangle(x - 8, y - 6, 16, 12);
        dc.drawLine(x - 8, y - 6, x, y + 2);
        dc.drawLine(x + 8, y - 6, x, y + 2);
    }

    function activeLabel() {
        return StretchTimerModel.stretchActive ? Ui.loadResource(Rez.Strings.main_label_Stretch) : Ui.loadResource(Rez.Strings.main_label_Rest);
    }

    function nextLabel() {
        return StretchTimerModel.stretchActive ? Ui.loadResource(Rez.Strings.main_label_Rest) : Ui.loadResource(Rez.Strings.main_label_Stretch);
    }

    function formatSeconds(value) {
        if (value < 0) {
            value = 0;
        }
        return pad2(value / 60) + ":" + pad2(value % 60);
    }

    function pad2(value) {
        return value < 10 ? "0" + value.toString() : value.toString();
    }

    function onTimer() {
        StretchTimerModel.tick();
        Ui.requestUpdate();
    }

    function onSensor(sensorInfo as Sensor.Info) as Void {
        if (sensorInfo != null && sensorInfo.heartRate != null) {
            _heartRate = sensorInfo.heartRate;
        } else {
            _heartRate = null;
        }
    }
}
