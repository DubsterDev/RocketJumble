import Toybox.WatchUi;
import Toybox.Application.Storage;

class RocketJumbleSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId().equals("fourth_of_july_mode")) {
            var checkItem = item as ToggleMenuItem;
             Storage.setValue("FOURTH_OF_JULY_MODE", checkItem.isEnabled());
        }
    }
}