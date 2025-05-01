import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.ActivityMonitor;
import Toybox.Weather;
import Toybox.Time.Gregorian;
import Toybox.Application.Storage;
import Toybox.Complications;

// complication ids
var complicationHeartRate;
var complicationSteps;
var complicationBodyBattery;
var complicationWeather;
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

    protected var weather as Weather.CurrentConditions?;
    protected var weatherIcon;

    protected var sunriseSetTime = "--:--";
    protected var sunriseSetIcon;


    function initialize() {
        WatchFace.initialize();
        // SMALL_FONT = WatchUi.loadResource(Rez.Fonts.OpenSans30);
        TIME_FONT = WatchUi.loadResource(Rez.Fonts.OpenSansBold84);
        weatherIcon = WatchUi.loadResource(Rez.Drawables.WVolcano);
        sunriseSetIcon = WatchUi.loadResource(Rez.Drawables.Sunrise);
        findAndSubscribeToComplications();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
        getWeather();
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
        dc.drawText(width - UNIT_MEDIUM - stepsLeftWidth, UNIT_SMALL, SMALL_FONT, stepsLeft, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw steps to step goal bar

        stepGoalBarWidth -= stepsLeftWidth + UNIT_MEDIUM;        

        dc.setColor(DARK_GRAY, DARK_GRAY);
        dc.fillRoundedRectangle(UNIT_MEDIUM, UNIT_LARGE, stepGoalBarWidth, UNIT_XLARGE, UNIT_MEDIUM);

        dc.setColor(STEP_GOAL_GREEN, STEP_GOAL_GREEN);
        dc.fillRoundedRectangle(UNIT_MEDIUM, UNIT_LARGE, stepGoalPercent * stepGoalBarWidth / 100.0, UNIT_XLARGE, UNIT_MEDIUM);

        var smallFontHeight = dc.getFontHeight(SMALL_FONT);
        // Draw top statistics
        // UNIT_SMALL padding top and bottom, SMALL_FONT

        dc.setColor(WHITE, Graphics.COLOR_TRANSPARENT);

        var TOP_STATS_Y_ICON = UNIT_MEDIUM + smallFontHeight + UNIT_SMALL;
        var TOP_STATS_Y = UNIT_MEDIUM + smallFontHeight + UNIT_MEDIUM;

        // Draw sunrise/set
        dc.drawBitmap(UNIT_MEDIUM, TOP_STATS_Y_ICON, sunriseSetIcon);
        dc.drawText(UNIT_MEDIUM + sunriseSetIcon.getWidth() + UNIT_SMALL, TOP_STATS_Y, SMALL_FONT, sunriseSetTime, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw weather
        dc.drawBitmap(width / 2, TOP_STATS_Y_ICON, weatherIcon);
        dc.drawText(width / 2 + weatherIcon.getWidth() + UNIT_SMALL, TOP_STATS_Y, SMALL_FONT, (weather.temperature * 1.8 + 32).toNumber() + "°", Graphics.TEXT_JUSTIFY_LEFT);
        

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
        dc.drawText(clockPadding + hourWidth + UNIT_MEDIUM + minuteWidth + UNIT_MEDIUM, CLOCK_Y_POSITION + dc.getFontHeight(TIME_FONT) - smallFontHeight, SMALL_FONT, second, Graphics.TEXT_JUSTIFY_LEFT);

        // Draw date
        dc.setColor(DARK_GRAY, Graphics.COLOR_TRANSPARENT);
        var timeInfo = Gregorian.info(Time.now(), Time.FORMAT_LONG);
        var date = Lang.format("$1$ $2$ $3$", [timeInfo.day_of_week.toUpper(), timeInfo.month.toUpper(), timeInfo.day.format("%02d")]);
        dc.drawText(clockPadding, CLOCK_Y_POSITION + dc.getFontHeight(TIME_FONT) + UNIT_SMALL, SMALL_FONT, date, Graphics.TEXT_JUSTIFY_LEFT);


        // Draw complications

    }

     function onComplicationChanged(complicationId as Complications.Id) as Void {
        // var data = Complications.getComplication(complicationId);
        // if (complicationId == complicationSteps) {
        //     if (data.value != null) {
        //         if (data.unit != null) {
        //             steps = data.value.toNumber().toString() + data.unit;
        //         } else {
        //             steps = data.value.toNumber().toString();
        //         }
        //     }
        // } else if (complicationId == complicationHeartRate) {
        //     if (data.value != null) {
        //         heartRate = data.value.toNumber();
        //     }
        // } else if (complicationId == complicationBodyBattery) {
        //     if (data.value != null) {
        //         bodyBattery = data.value.toNumber();
        //     }
        // } else {
        //     System.println("Unknown complication: " + data.value);
        // }

    }

    function findAndSubscribeToComplications() {
        
        // steps
        if (Storage.getValue("COMPLICATION_STEPS") != null) {
            complicationSteps = Storage.getValue("COMPLICATION_STEPS");
        } else {
            complicationSteps = Complications.getComplication(
                new Id(Complications.COMPLICATION_TYPE_STEPS)
            ).complicationId;
            Storage.setValue("COMPLICATION_STEPS", complicationSteps);
        }

        // heart rate
        if (Storage.getValue("COMPLICATION_HEART_RATE") != null) {
            complicationHeartRate = Storage.getValue("COMPLICATION_HEART_RATE");
        } else {
            complicationHeartRate = Complications.getComplication(
                new Id(Complications.COMPLICATION_TYPE_HEART_RATE)
            ).complicationId;
            Storage.setValue("COMPLICATION_HEART_RATE", complicationHeartRate);
        }

        // body battery
        if (Storage.getValue("COMPLICATION_BODY_BATTERY") != null) {
            complicationBodyBattery = Storage.getValue("COMPLICATION_BODY_BATTERY");
        } else {
            complicationBodyBattery = Complications.getComplication(
                new Id(Complications.COMPLICATION_TYPE_BODY_BATTERY)
            ).complicationId;
            Storage.setValue("COMPLICATION_BODY_BATTERY", complicationBodyBattery);
        }

         // weather
        if (Storage.getValue("COMPLICATION_WEATHER") != null) {
            complicationWeather = Storage.getValue("COMPLICATION_WEATHER");
        } else {
            complicationWeather = Complications.getComplication(
                new Id(Complications.COMPLICATION_TYPE_CURRENT_WEATHER)
            ).complicationId;
            Storage.setValue("COMPLICATION_WEATHER", complicationWeather);
        }


        // subscribe
        Complications.registerComplicationChangeCallback(self.method(:onComplicationChanged));
        Complications.subscribeToUpdates(complicationBodyBattery);
        Complications.subscribeToUpdates(complicationHeartRate);
    }


    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
        getWeather();
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

    function getWeather() {
        self.weather = Weather.getCurrentConditions();
        var daytime = true;
        if (self.weather != null && self.weather.observationLocationPosition != null) {
            var now = Gregorian.utcInfo(Time.now(), Time.FORMAT_MEDIUM);
            var today = Gregorian.moment({
                :year => now.year,
                :month => now.month,
                :day => now.day,
                :hour => now.hour,
                :minute => now.min,
                :second => now.sec
            });
            var sunriseMoment = Weather.getSunrise(self.weather.observationLocationPosition, today);
            var sunsetMoment = Weather.getSunset(self.weather.observationLocationPosition, today);
            var distanceToSunrise = sunriseMoment.compare(today);
            var distanceToSunset = sunsetMoment.compare(today);
            var sunrise = Gregorian.info(sunriseMoment, Time.FORMAT_MEDIUM);
            var sunset = Gregorian.info(sunsetMoment, Time.FORMAT_MEDIUM);
            if (distanceToSunset > 0 && distanceToSunrise < 0) {
                daytime = true;
                self.sunriseSetTime = Lang.format("$1$:$2$", [sunset.hour.format("%02d"), sunset.min.format("%02d")]);
            } else if (distanceToSunset < 0 && distanceToSunrise > 0) {
                daytime = false;
                self.sunriseSetTime = Lang.format("$1$:$2$", [sunrise.hour.format("%02d"), sunrise.min.format("%02d")]);
            } else {
                daytime = false;
                sunriseMoment = Weather.getSunrise(self.weather.observationLocationPosition, today.add(new Time.Duration(Gregorian.SECONDS_PER_DAY)));
                sunrise = Gregorian.info(sunriseMoment, Time.FORMAT_MEDIUM);
                self.sunriseSetTime = Lang.format("$1$:$2$", [sunrise.hour.format("%02d"), sunrise.min.format("%02d")]);
            }
        }

        if (self.weather != null) {
            var iconDrawable = getWeatherIcon(self.weather.condition, daytime);
            self.weatherIcon = WatchUi.loadResource(iconDrawable);
            // background = WatchUi.loadResource(getBackground(self.weather.condition, daytime));
        }
    }

    function getWeatherIcon(condition, daytime) {
        if (condition == Weather.CONDITION_CLEAR && daytime) {
            return Rez.Drawables.WDaySunny;
        } else if (condition == Weather.CONDITION_CLEAR && !daytime) {
            return Rez.Drawables.WNightClear;
        } else if (condition == Weather.CONDITION_FAIR && daytime) {
            return Rez.Drawables.WDaySunny;
        } else if (condition == Weather.CONDITION_FAIR && !daytime) {
            return Rez.Drawables.WNightClear;
        } else if (condition == Weather.CONDITION_PARTLY_CLOUDY && daytime) {
            return Rez.Drawables.WDayCloudy;
        } else if (condition == Weather.CONDITION_PARTLY_CLOUDY && !daytime) {
            return Rez.Drawables.WCloudy;
        } else if (condition == Weather.CONDITION_MOSTLY_CLOUDY && daytime) {
            return Rez.Drawables.WDayCloudy;
        } else if (condition == Weather.CONDITION_MOSTLY_CLOUDY && !daytime) {
            return Rez.Drawables.WCloudy;
        } else if (condition == Weather.CONDITION_PARTLY_CLEAR && daytime) {
            return Rez.Drawables.WDayCloudy;
        } else if (condition == Weather.CONDITION_PARTLY_CLEAR && !daytime) {
            return Rez.Drawables.WCloudy;
        } else if (condition == Weather.CONDITION_MOSTLY_CLEAR && daytime) {
            return Rez.Drawables.WDayCloudy;
        } else if (condition == Weather.CONDITION_MOSTLY_CLEAR && !daytime) {
            return Rez.Drawables.WCloudy;
        } else if (condition == Weather.CONDITION_CLOUDY) {
            return Rez.Drawables.WCloudy;
        } else if (condition == Weather.CONDITION_RAIN) {
            return Rez.Drawables.WRain;
        } else if (condition == Weather.CONDITION_LIGHT_RAIN) {
            return Rez.Drawables.WRain;
        } else if (condition == Weather.CONDITION_HEAVY_RAIN) {
            return Rez.Drawables.WRain;
        } else if (condition == Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN) {
            return Rez.Drawables.WRain;
        } else if (condition == Weather.CONDITION_LIGHT_SHOWERS) {
            return Rez.Drawables.WShowers;
        } else if (condition == Weather.CONDITION_SHOWERS) {
            return Rez.Drawables.WShowers;
        } else if (condition == Weather.CONDITION_HEAVY_SHOWERS) {
            return Rez.Drawables.WShowers;
        } else if (condition == Weather.CONDITION_CHANCE_OF_SHOWERS) {
            return Rez.Drawables.WShowers;
        } else if (condition == Weather.CONDITION_DRIZZLE) {
            return Rez.Drawables.WShowers;
        } else if (condition == Weather.CONDITION_SLEET) {
            return Rez.Drawables.WSleet;
        } else if (condition == Weather.CONDITION_FREEZING_RAIN) {
            return Rez.Drawables.WSleet;
        } else if (condition == Weather.CONDITION_LIGHT_RAIN_SNOW) {
            return Rez.Drawables.WSnow;
        } else if (condition == Weather.CONDITION_HEAVY_RAIN_SNOW) {
            return Rez.Drawables.WSnow;
        } else if (condition == Weather.CONDITION_RAIN_SNOW) {
            return Rez.Drawables.WSnow;
        } else if (condition == Weather.CONDITION_CHANCE_OF_RAIN_SNOW) {
            return Rez.Drawables.WSleet;
        } else if (condition == Weather.CONDITION_THUNDERSTORMS) {
            return Rez.Drawables.WThunderstorm;
        } else if (condition == Weather.CONDITION_SCATTERED_THUNDERSTORMS) {
            return Rez.Drawables.WThunderstorm;
        } else if (condition == Weather.CONDITION_CHANCE_OF_THUNDERSTORMS) {
            return Rez.Drawables.WThunderstorm;
        } else if (condition == Weather.CONDITION_SNOW) {
            return Rez.Drawables.WSnowflake;
        } else if (condition == Weather.CONDITION_LIGHT_SNOW) {
            return Rez.Drawables.WSnowflake;
        } else if (condition == Weather.CONDITION_HEAVY_SNOW) {
            return Rez.Drawables.WSnowflake;
        } else if (condition == Weather.CONDITION_FLURRIES) {
            return Rez.Drawables.WSnow;
        } else if (condition == Weather.CONDITION_SNOW) {
            return Rez.Drawables.WSnowflake;
        } else if (condition == Weather.CONDITION_WINDY) {
            return Rez.Drawables.WWindy;
        } else if (condition == Weather.CONDITION_HAZE && daytime) {
            return Rez.Drawables.WDayHaze;
        } else if (condition == Weather.CONDITION_HAZE && !daytime) {
            return Rez.Drawables.WNa;
        } else if (condition == Weather.CONDITION_HAIL) {
            return Rez.Drawables.WHail;
        } else if (condition == Weather.CONDITION_FOG) {
            return Rez.Drawables.WFog;
        } else if (condition == Weather.CONDITION_MIST) {
            return Rez.Drawables.WNa;
        } else if (condition == Weather.CONDITION_UNKNOWN_PRECIPITATION) {
            return Rez.Drawables.WNa;
        } else if (condition == Weather.CONDITION_TORNADO) {
            return Rez.Drawables.WTornado;
        } else if (condition == Weather.CONDITION_SMOKE) {
            return Rez.Drawables.WSmoke;
        } else if (condition == Weather.CONDITION_ICE) {
            return Rez.Drawables.WNa;
        } else if (condition == Weather.CONDITION_SAND) {
            return Rez.Drawables.WSandstorm;
        } else if (condition == Weather.CONDITION_SQUALL) {
            return Rez.Drawables.WStrongWind;
        } else if (condition == Weather.CONDITION_SANDSTORM) {
            return Rez.Drawables.WSandstorm;
        } else if (condition == Weather.CONDITION_VOLCANIC_ASH) {
            return Rez.Drawables.WVolcano;
        } else if (condition == Weather.CONDITION_HURRICANE) {
            return Rez.Drawables.WHurricane;
        } else if (condition == Weather.CONDITION_TROPICAL_STORM) {
            return Rez.Drawables.WHurricane;
        } else if (condition == Weather.CONDITION_CHANCE_OF_SNOW) {
            return Rez.Drawables.WSnowflake;
        } else if (condition == Weather.CONDITION_THIN_CLOUDS) {
            return Rez.Drawables.WCloudy;
        } else if (condition == Weather.CONDITION_UNKNOWN) {
            return Rez.Drawables.WNa;
        } else {
            return Rez.Drawables.WNa;
        }

    }

}
