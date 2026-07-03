using Toybox.WatchUi as Ui;

class StretchMenuDelegate extends Ui.MenuInputDelegate {
    function initialize() {
        MenuInputDelegate.initialize();
    }

    function onMenuItem(item) {
        if (item == :timer) {
            showPicker(STRETCH_PICKER_TIME, Rez.Strings.menu_label_Timer, StretchSettings, :stretchSeconds, 5);
        } else if (item == :rest) {
            showPicker(STRETCH_PICKER_TIME, Rez.Strings.menu_label_Rest, StretchSettings, :transitionSeconds, 0);
        } else if (item == :repetition) {
            showPicker(STRETCH_PICKER_NUMBER, Rez.Strings.menu_label_Rep, StretchSettings, :repetitions, 0);
        } else if (item == :autostart) {
            showPicker(STRETCH_PICKER_BOOL, Rez.Strings.menu_label_Autostart, StretchSettings, :autostart, 0);
        } else if (item == :recording) {
            showPicker(STRETCH_PICKER_BOOL, Rez.Strings.menu_label_Recording, StretchSettings, :recording, 0);
        } else if (item == :vibrate) {
            showPicker(STRETCH_PICKER_BOOL, Rez.Strings.menu_label_Vibrate, StretchSettings, :vibrate, 0);
        } else if (item == :sound) {
            showPicker(STRETCH_PICKER_BOOL, Rez.Strings.menu_label_Sound, StretchSettings, :sound, 0);
        } else if (item == :light) {
            showPicker(STRETCH_PICKER_BOOL, Rez.Strings.menu_label_Light, StretchSettings, :light, 0);
        }
    }

    function showPicker(type, title, object, key, minValue) {
        new StretchPickerDialog(type, title, object, key, minValue);
    }
}
