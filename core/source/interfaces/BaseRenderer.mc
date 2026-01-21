import Toybox.Graphics;
import Toybox.Lang;

module Core {
    // Abstract Base Class for Renderers
    class BaseRenderer {
            // Abstract method: getFont
            function getFont(size as Symbol);

            // Abstract method: getFontAZ
            function getFontAZ();
        
        function initialize() {
        }

        // Abstract methods that must be implemented by the App
        function getTimeWidth(hours as Number, minutes as Number, size as Symbol) as Number {
            return 0;
        }

        // Returns the offset from the center to the right edge of the time string
        function getTimeRightEdgeOffset(hours as Number, minutes as Number, seconds as Number, secondaryDisplay as Number, size as Symbol) as Number {
            return getTimeWidth(hours, minutes, size) / 2;
        }

        function getTextWidth(text as String, size as Symbol) as Number {
            return 0;
        }

        function getIconWidth(iconId as Number, size as Symbol) as Number {
            return 0;
        }
        
        function getIconHeight(size as Symbol) as Number {
            return 0;
        }

        function getTextHeight(size as Symbol) as Number {
            return 0;
        }
        
        function getHeight(size as Symbol) as Number {
            return 0;
        }

        function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, seconds as Number, secondaryDisplay as Number, suffix as String?, size as Symbol) as Void {
        }

        function drawText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        }
        
        function drawCenteredText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        }

        function drawIcon(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol) as Void {
        }

        // Optional: Draw icon with specific color
        function drawIconWithColor(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol, color as Number) as Void {
            // Default implementation falls back to standard drawIcon (ignoring color if not supported)
            // or sets color if possible.
            // Since BaseRenderer doesn't know about internal color state, we can't easily "restore" it.
            // But subclasses should implement this.
            drawIcon(dc, x, y, iconId, size);
        }

        function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number, size as Symbol) as Void {
        }

        function getIconRightPadding(iconId as Number, size as Symbol) as Number {
            return 0;
        }

        function getTextLeftPadding(text as String, size as Symbol) as Number {
            return 0;
        }
        
        function setColor(color as Number) as Void {
        }
        
        function setShape(shape as Number) as Void {
        }
        
        // New Modular Digit Interface
        function drawModularDigit(dc as Dc, x as Number, y as Number, digit as String, size as Symbol, activeColor as Number, inactiveColor as Number, flags as Number) as Void {
        }
    }
}
