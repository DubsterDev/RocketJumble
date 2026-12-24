import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Complications;
import Toybox.System;

class RocketJumbleDelegate extends WatchUi.WatchFaceDelegate {
    function initialize() {
        WatchFaceDelegate.initialize();
    }

    function onPress(clickEvent as ClickEvent) as Boolean {
        var coordinates = clickEvent.getCoordinates();
        System.println(coordinates);
        System.println(height);
        System.println(width);
        if (coordinates[1] > height / 2) {
            // bottom row of complications
            var oneQuarterWidth = width / 4;
            if (coordinates[0] <= oneQuarterWidth) {
                Complications.exitTo(complicationHeartRate);
            } else if (coordinates[0] > oneQuarterWidth && coordinates[0] <= oneQuarterWidth * 2) {
                Complications.exitTo(complicationBodyBattery);
            } else if (coordinates[0] > oneQuarterWidth * 2 && coordinates[0] <= oneQuarterWidth * 3) {
                Complications.exitTo(complicationIntensityMinutes);
            } else if (coordinates[0] > oneQuarterWidth * 3) {
                Complications.exitTo(complicationBattery);
            }
        } else if (coordinates[1] <= 40) {
            Complications.exitTo(complicationSteps);
        } else {
            Complications.exitTo(complicationWeather);
        }
        return true;
    }
}