using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;

enum {
    STRETCH_PICKER_NUMBER,
    STRETCH_PICKER_TIME,
    STRETCH_PICKER_BOOL
}

class StretchNumberFactory extends Ui.PickerFactory {
    hidden var _size;

    function initialize(size) {
        PickerFactory.initialize();
        _size = size;
    }

    function getDrawable(item, isSelected) {
        return new Ui.Text({
            :text => item.toString(),
            :color => isSelected ? Gfx.COLOR_WHITE : Gfx.COLOR_LT_GRAY,
            :font => Gfx.FONT_NUMBER_THAI_HOT,
            :justification => Gfx.TEXT_JUSTIFY_CENTER
        });
    }

    function getSize() {
        return _size;
    }

    function getValue(item) {
        return item;
    }
}

class StretchConfirmationDelegate extends Ui.ConfirmationDelegate {
    hidden var _object;
    hidden var _key;

    function initialize(object, key) {
        ConfirmationDelegate.initialize();
        _object = object;
        _key = key;
    }

    function onResponse(value) {
        _object[_key] = value == 1;
        StretchSettings.markModified();
        return true;
    }
}

class StretchPickerDelegate extends Ui.PickerDelegate {
    hidden var _type;
    hidden var _object;
    hidden var _key;
    hidden var _min;

    function initialize(type, object, key, minValue) {
        PickerDelegate.initialize();
        _type = type;
        _object = object;
        _key = key;
        _min = minValue;
    }

    function onAccept(values) {
        var result = _object[_key];
        if (_type == STRETCH_PICKER_TIME && values.size() == 2) {
            result = values[0] * 60 + values[1];
        } else if (values.size() > 0) {
            result = values[0];
        }
        if (result < _min) {
            result = _min;
        }
        _object[_key] = result;
        StretchSettings.markModified();
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }

    function onCancel() {
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }
}

class StretchPickerDialog {
    function initialize(type, title, object, key, minValue) {
        var label = Ui.loadResource(title);
        var value = object[key];

        if (type == STRETCH_PICKER_NUMBER) {
            Ui.pushView(new Ui.Picker({
                :title => new Ui.Text({:text => label}),
                :pattern => [new StretchNumberFactory(100)],
                :defaults => [value]
            }), new StretchPickerDelegate(type, object, key, minValue), Ui.SLIDE_UP);
        } else if (type == STRETCH_PICKER_BOOL) {
            Ui.pushView(new Ui.Confirmation(label), new StretchConfirmationDelegate(object, key), Ui.SLIDE_IMMEDIATE);
        } else if (type == STRETCH_PICKER_TIME) {
            Ui.pushView(new Ui.Picker({
                :title => new Ui.Text({:text => label}),
                :pattern => [new StretchNumberFactory(60), new StretchNumberFactory(60)],
                :defaults => [value / 60, value % 60]
            }), new StretchPickerDelegate(type, object, key, minValue), Ui.SLIDE_UP);
        }
    }
}
