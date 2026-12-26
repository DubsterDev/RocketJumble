import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Application.Storage;

class RocketJumbleColorPicker extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({
            :title => "Choose color"
        });
        // Both Progress Bars and Data fields
        self.addItem(new MenuItem("Green", null, "theme_color_green", null));
        self.addItem(new MenuItem("Custom", null, "theme_color_custom", null));
    }

    function onShow() as Void {
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }
}

class RocketJumbleColorPickerDelegate extends WatchUi.Menu2InputDelegate {
    var id as String or Null;
    var defaultColor as String or Null;

    function initialize(id, defaultColor) {
        Menu2InputDelegate.initialize();
        self.id = id;
        self.defaultColor = defaultColor;
    }

    function onSelect(item as MenuItem) as Void {
        var popView = true;
        if (item.getId().equals("theme_color_green")) {
            Storage.setValue("THEME_COLOR", THEME_COLOR_DEFAULT);
        } else if (item.getId().equals("theme_color_custom")) {
            WatchUi.pushView(new WatchUi.TextPicker(getStringSetting(id, defaultColor)), new KeyboardListener(id), WatchUi.SLIDE_LEFT);
            popView = false;
        } else {
            popView = false;
        }

        if (popView) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

class KeyboardListener extends WatchUi.TextPickerDelegate {
    protected var settingKey = "";
    function initialize(settingKey as String) {
        TextPickerDelegate.initialize();
        self.settingKey = settingKey;
    }

    function onTextEntered(text as String, changed as Boolean) as Boolean {
        Storage.setValue(settingKey, text);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
