import Toybox.Graphics;
import Toybox.Lang;

module Core {
    // Abstract Base Class for Renderers
    class BaseRenderer {
        
        function initialize() {
        }

        // Abstract methods that must be implemented by the App
        function getTimeWidth(hours as Number, minutes as Number, size as Symbol) as Number {
            return 0;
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

        function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, size as Symbol) as Void {
        }

        function drawText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        }
        
        function drawCenteredText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        }

        function drawIcon(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol) as Void {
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
    }
}
