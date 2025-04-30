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
    var TIME_FONT = Graphics.FONT_LARGE;


    function initialize() {
        WatchFace.initialize();
        SMALL_FONT = WatchUi.loadResource(Rez.Fonts.OpenSans30);
        TIME_FONT = WatchUi.loadResource(Rez.Fonts.OpenSansBold84);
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

        // Get activity monitor info
        var activityMonitorInfo = ActivityMonitor.getInfo();

        // Calculate steps to step goal bar
        var stepGoal = activityMonitorInfo.stepGoal * 1.0;
        var steps = activityMonitorInfo.steps;
        var stepGoalPercent = steps / stepGoal * 100;
        if (stepGoalPercent > 100) { stepGoalPercent = 100; }
        var stepGoalBarWidth = width - (UNIT_MEDIUM * 2);

        // Draw steps left text

        var stepsLeft = stepGoal.toNumber() - steps;
        if (stepsLeft < 0) {
            stepsLeft = "+" + (stepsLeft * -1);
        }

        stepsLeft = stepsLeft.toString();

        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);

        var stepsLeftWidth = dc.getTextWidthInPixels(stepsLeft, SMALL_FONT);
        dc.drawText(width - UNIT_MEDIUM - stepsLeftWidth, 0, SMALL_FONT, stepsLeft, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw steps to step goal bar

        stepGoalBarWidth -= stepsLeftWidth + UNIT_MEDIUM;        

        dc.setColor(DARK_GRAY, DARK_GRAY);
        dc.fillRoundedRectangle(UNIT_MEDIUM, UNIT_LARGE, stepGoalBarWidth, UNIT_XLARGE, UNIT_MEDIUM);

        dc.setColor(STEP_GOAL_GREEN, STEP_GOAL_GREEN);
        dc.fillRoundedRectangle(UNIT_MEDIUM, UNIT_LARGE, stepGoalPercent * stepGoalBarWidth / 100.0, UNIT_XLARGE, UNIT_MEDIUM);

        // TODO: Draw top statistics
        // UNIT_SMALL padding top and bottom, SMALL_FONT
        var smallFontHeight = dc.getFontHeight(SMALL_FONT);

        // Draw clock
        var CLOCK_Y_POSITION = UNIT_MEDIUM + smallFontHeight + UNIT_SMALL + smallFontHeight + UNIT_SMALL;

        // Get the current time
        var clockTime = System.getClockTime();
        var hour = clockTime.hour.format("%02d");
        var minute = clockTime.min.format("%02d");
        var second = clockTime.sec.format("%02d");

        var hourWidth = dc.getTextWidthInPixels(hour, TIME_FONT);
        var minuteWidth = dc.getTextWidthInPixels(minute, TIME_FONT);
        var secondWidth = dc.getTextWidthInPixels(second, SMALL_FONT);

        var clockTotalWidth = hourWidth + UNIT_MEDIUM + minuteWidth + UNIT_MEDIUM + secondWidth;
        var clockExcessSpace = width - clockTotalWidth;
        var clockPadding = clockExcessSpace / 2;

        // Draw hour
        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(clockPadding, CLOCK_Y_POSITION, TIME_FONT, hour, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw minute
        dc.setColor(STEP_GOAL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(clockPadding + hourWidth + UNIT_MEDIUM, CLOCK_Y_POSITION, TIME_FONT, minute, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw second
        dc.setColor(DARK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(clockPadding + hourWidth + UNIT_MEDIUM + minuteWidth + UNIT_MEDIUM, CLOCK_Y_POSITION + dc.getFontHeight(TIME_FONT) - smallFontHeight + 6, SMALL_FONT, second, Graphics.TEXT_JUSTIFY_LEFT);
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
