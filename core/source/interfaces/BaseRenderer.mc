import Toybox.Graphics;
import Toybox.Lang;

module Core {
    // Abstract Base Class for Renderers.
    // Declares the seam that decouples generic components from a concrete
    // drawing style. Subclasses (e.g. ThemeRenderer) provide the real bodies.
    class BaseRenderer {
        // Abstract method: getFont
        function getFont(size as Symbol);

        function initialize() {
        }

        function getIconWidth(iconId as Number, size as Symbol) as Number {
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

        function drawCenteredText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        }

        function drawIcon(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol) as Void {
        }

        // Optional: draw icon with a specific color. Default falls back to
        // standard drawIcon (color ignored if the style does not support it).
        function drawIconWithColor(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol, color as Number) as Void {
            drawIcon(dc, x, y, iconId, size);
        }

        function setColor(color as Number) as Void {
        }

        function setShape(shape as Number) as Void {
        }

        // Modular digit interface (lit/unlit dot rendering).
        function drawModularDigit(dc as Dc, x as Number, y as Number, digit as String, size as Symbol, activeColor as Number, inactiveColor as Number, flags as Number) as Void {
        }
    }
}
