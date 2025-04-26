import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.ActivityMonitor;

class RocketJumbleView extends WatchUi.WatchFace {
    var LIGHT_GRAY = 0xBDBDBD;
    var STEP_GOAL_GREEN = 0x43A047;


    function initialize() {
        WatchFace.initialize();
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

        // Draw steps to step goal bar
        var stepGoal = activityMonitorInfo.stepGoal * 1.0;
        var steps = activityMonitorInfo.steps;
        var stepGoalPercent = steps / stepGoal * 100;
        if (stepGoalPercent > 100) { stepGoalPercent = 100; }
        var stepGoalBarWidth = width - 20;

        dc.setColor(LIGHT_GRAY, LIGHT_GRAY);
        dc.fillRoundedRectangle(10, 10, stepGoalBarWidth, 20, 20);

        dc.setColor(STEP_GOAL_GREEN, STEP_GOAL_GREEN);
        dc.fillRoundedRectangle(10, 10, stepGoalPercent * stepGoalBarWidth / 100.0, 20, 20);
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
