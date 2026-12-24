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

        self.addItem(new ToggleMenuItem("Fourth of July mode", "turn off to prevent from appearing", "fourth_of_july_mode", getSetting("FOURTH_OF_JULY_MODE"), null));
    }

    function onShow() as Void {
    }

    function getSetting(type as String) as Boolean {
        var response = Storage.getValue(type);
        if (response != null) {
            return response;
        }
        return true;
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }
}