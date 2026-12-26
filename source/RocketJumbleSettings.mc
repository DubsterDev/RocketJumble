import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Application.Storage;

class RocketJumbleSettings extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({
            :title => "Settings"
        });

        self.addItem(new MenuItem("Theme color", getStringSetting("THEME_COLOR", THEME_COLOR_DEFAULT), "theme_color", null));
        self.addItem(new ToggleMenuItem("Fourth of July mode", "turn off to prevent from appearing", "fourth_of_july_mode", getBooleanSetting("FOURTH_OF_JULY_MODE"), null));
    }

    function onShow() as Void {
        self.getItem(0).setSubLabel(getStringSetting("THEME_COLOR", THEME_COLOR_DEFAULT));
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }
}

var THEME_COLOR_DEFAULT = "#43A047";
function getBooleanSetting(type as String) as Boolean {
    var response = Storage.getValue(type);
    if (response != null) {
        return response;
    }
    return true;
}

function getStringSetting(setting as String, defaultValue as String) as String {
    var response = Storage.getValue(setting);
    if (response != null) {
        return response;
    }
    return defaultValue;
}