using Toybox.Attention as Attention;
using Toybox.System as System;
using Toybox.WatchUi as Ui;

class StretchDelegate extends Ui.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onMenu() {
        if (StretchTimerModel.running) {
            StretchTimerModel.toggleStart();
        }

        var menu = new Rez.Menus.MainMenu();
        menu.setTitle(Rez.Strings.setup_label);
        addSupportedItems(menu);
        Ui.pushView(menu, new StretchMenuDelegate(), Ui.SLIDE_UP);
        return true;
    }

    function addSupportedItems(menu) {
        if (Attention has :vibrate) {
            menu.addItem(Rez.Strings.menu_label_Vibrate, :vibrate);
        }
        if (Attention has :playTone) {
            menu.addItem(Rez.Strings.menu_label_Sound, :sound);
        }
        if (Attention has :backlight) {
            menu.addItem(Rez.Strings.menu_label_Light, :light);
        }
    }

    function onKey(evt) {
        var key = evt.getKey();
        if (key == Ui.KEY_ENTER) {
            StretchTimerModel.toggleStart();
            return true;
        }
        if (key == Ui.KEY_ESC && StretchTimerModel.running) {
            StretchTimerModel.toggleStart();
            return true;
        }
        if (key == Ui.KEY_MENU || key == Ui.KEY_MODE || key == Ui.KEY_UP || key == Ui.KEY_DOWN) {
            return onMenu();
        }
        return false;
    }

    function onSwipe(evt) {
        var direction = evt.getDirection();
        if (direction == Ui.SWIPE_UP || direction == Ui.SWIPE_DOWN) {
            return true;
        }
        return false;
    }
}
