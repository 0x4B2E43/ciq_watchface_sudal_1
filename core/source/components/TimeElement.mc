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
        var suffix = null;

        if (!is24Hour) {
            suffix = (hours >= 12) ? "PM" : "AM";
            if (hours > 12) {
                hours = hours - 12;
            }
            if (hours == 0) {
                hours = 12;
            }
        }

        // Calculate total width to center everything
        var timeWidth = _renderer.getTimeWidth(hours, minutes, :large);
        
        var suffixWidth = 0;
        if (suffix != null) {
            suffixWidth = _renderer.getTextWidth(suffix, :small);
        }

        // Strategy: Center the TIME portion strictly to the screen center.
        // The Suffix (AM/PM) will hang off to the right.
        
        // Draw Time
        // drawTime expects x to be the CENTER of the time string.
        // So we just pass centerX directly.
        _renderer.drawTime(dc, centerX, centerY, hours, minutes, :large);

        // Draw Suffix
        if (suffix != null) {
            // Calculate where the time ends
            // Time Center is centerX.
            // Time Right Edge = centerX + (timeWidth / 2).
            var timeRightX = centerX + (timeWidth / 2);
            var suffixX = timeRightX + _suffixGap;
            
            // Align bottom
            var timeHeight = _renderer.getHeight(:large);
            var suffixHeight = _renderer.getHeight(:small);
            
            // Suffix Bottom = Time Bottom.
            // Suffix Top = (centerY + timeHeight/2) - suffixHeight.
            var suffixTopY = (centerY + (timeHeight / 2)) - suffixHeight;

            _renderer.drawText(dc, suffixX, suffixTopY, suffix, :small);
        }
    }
}
}
