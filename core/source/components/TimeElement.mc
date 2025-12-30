import Toybox.Graphics;
import Toybox.System;
import Toybox.Lang;

module Core {
    class TimeElement {
        private var _renderer as BaseRenderer;
        
        // Config
        private var _suffixGap as Number = 10;

        function initialize(renderer as BaseRenderer) {
            _renderer = renderer;
        }

    function getHeight() as Number {
        return _renderer.getHeight(:large);
    }

    function draw(dc as Dc, centerX as Number, centerY as Number, is24Hour as Boolean) as Void {
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        var minutes = clockTime.min;
        var seconds = clockTime.sec;
        var suffix = null;
        
        var settings = SettingsManager.getInstance();
        var showSeconds = settings.showSeconds;
        
        // Hide seconds in Low Power Mode to prevent static seconds
        if (BurnInManager.getInstance().isLowPower()) {
            showSeconds = false;
        }

        if (!is24Hour) {
            suffix = (hours >= 12) ? "PM" : "AM";
            if (hours > 12) {
                hours = hours - 12;
            }
            if (hours == 0) {
                hours = 12;
            }
        }

        // Draw Time
        _renderer.drawTime(dc, centerX, centerY, hours, minutes, seconds, showSeconds, suffix, :large);
    }
}
}
