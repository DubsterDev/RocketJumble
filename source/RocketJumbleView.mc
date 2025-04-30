import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.ActivityMonitor;

class RocketJumbleView extends WatchUi.WatchFace {
    var LIGHT_GRAY = 0xBDBDBD;
    var DARK_GRAY = 0x949494;
    var STEP_GOAL_GREEN = 0x43A047;
    var WHITE = 0xFFFFFF;

    var UNIT_SMALL = 5;
    var UNIT_MEDIUM = 10;
    var UNIT_LARGE = 15;
    var UNIT_XLARGE = 20;
    var UNIT_XXLARGE = 30;

    var SMALL_FONT = Graphics.FONT_XTINY;
    
    var FOOTPRINT_ICON;


    function initialize() {
        WatchFace.initialize();
        SMALL_FONT = WatchUi.loadResource(Rez.Fonts.OpenSans30);
        FOOTPRINT_ICON = WatchUi.loadResource(Rez.Drawables.Footprint);
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Set width and height variables for easier access
        var width = dc.getWidth();
        var height = dc.getHeight();

        // Clear screen
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Get and show the current time
        var clockTime = System.getClockTime();
        var timeString = Lang.format("$1$:$2$", [clockTime.hour, clockTime.min.format("%02d")]);

        // Get activity monitor info
        var activityMonitorInfo = ActivityMonitor.getInfo();

        // Calculate steps to step goal bar
        var stepGoal = activityMonitorInfo.stepGoal * 1.0;
        var steps = activityMonitorInfo.steps;
        var stepGoalPercent = steps / stepGoal * 100;
        if (stepGoalPercent > 100) { stepGoalPercent = 100; }
        var stepGoalBarWidth = width - (UNIT_MEDIUM * 2);

        // Draw steps icon
        dc.drawBitmap(width - UNIT_MEDIUM - FOOTPRINT_ICON.getWidth(), UNIT_LARGE, FOOTPRINT_ICON);

        // Draw steps left text

        var stepsLeft = stepGoal.toNumber() - steps;
        if (stepsLeft < 0) {
            stepsLeft = "+" + (stepsLeft * -1);
        }

        stepsLeft = stepsLeft.toString();

        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);

        var stepsLeftWidth = dc.getTextWidthInPixels(stepsLeft, SMALL_FONT);
        dc.drawText(width - UNIT_MEDIUM - FOOTPRINT_ICON.getWidth() - UNIT_SMALL - stepsLeftWidth, 0, SMALL_FONT, stepsLeft, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw steps to step goal bar

        stepGoalBarWidth -= stepsLeftWidth + UNIT_SMALL + UNIT_MEDIUM + FOOTPRINT_ICON.getWidth();        

        dc.setColor(DARK_GRAY, DARK_GRAY);
        dc.fillRoundedRectangle(UNIT_MEDIUM, UNIT_LARGE, stepGoalBarWidth, UNIT_XLARGE, UNIT_MEDIUM);

        dc.setColor(STEP_GOAL_GREEN, STEP_GOAL_GREEN);
        dc.fillRoundedRectangle(UNIT_MEDIUM, UNIT_LARGE, stepGoalPercent * stepGoalBarWidth / 100.0, UNIT_XLARGE, UNIT_MEDIUM);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

}
