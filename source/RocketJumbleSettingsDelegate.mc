import Toybox.WatchUi;
import Toybox.Application.Storage;
import Toybox.Lang;

class RocketJumbleSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId().equals("theme_color")) {
            WatchUi.pushView(new RocketJumbleColorPicker(), new RocketJumbleColorPickerDelegate("THEME_COLOR", getStringSetting("THEME_COLOR", THEME_COLOR_DEFAULT)), WatchUi.SLIDE_LEFT);
        } if (item.getId().equals("fourth_of_july_mode")) {
            var checkItem = item as ToggleMenuItem;
            Storage.setValue("FOURTH_OF_JULY_MODE", checkItem.isEnabled());
        }
    }
}