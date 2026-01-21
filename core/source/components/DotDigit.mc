import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

module Core {
    // Encapsulates the logic for drawing a modular digit with "Lit" (Foreground) and "Unlit" (Background) states.
    class DotDigit {
        private var _bgChar as String = "{"; // Default background character for dot matrix fonts

        function initialize() {
        }

        // Draw a modular digit at the specified coordinates
        // x, y: Coordinate (Top-Left or VCenter depending on alignment, usually specific to Font)
        // digit: The string to draw (e.g., "1", "5")
        // font: The font resource
        // activeColor: Color of the lit segments
        // inactiveColor: Color of the unlit segments (background)
        // flags: Graphics.TEXT_JUSTIFY_* flags
        function draw(dc as Dc, x as Number, y as Number, digit as String, font, activeColor as Number, inactiveColor as Number, flags as Number) as Void {
            // 1. Draw Background (Unlit dots)
            // Draws the full-grid character in inactive color
            dc.setColor(inactiveColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y, font, _bgChar, flags);

            // 2. Draw Foreground (Lit dots)
            // Draws the actual digit in active color
            dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y, font, digit, flags);
        }

        // Allow customizing the background character if needed
        function setBackgroundChar(char as String) as Void {
            _bgChar = char;
        }
    }
}
