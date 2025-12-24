import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Core;

// This class acts as the Bridge/Adapter between the generic Components and the specific DotMatrix implementation.
class ThemeRenderer extends Core.BaseRenderer {

    private var _dotMatrix as DotMatrix;

    // Size Definitions
    // We map generic sizes (Large, Medium, Small) to specific DotMatrix configurations.
    // [DotSize, Spacing]
    private const SIZE_LARGE = [7, 2];  // Time
    private const SIZE_SMALL = [2, 1];  // Status/Suffix/Data/Date
    private const SIZE_LINES = [2, 1];  // Lines

    function initialize() {
        BaseRenderer.initialize();
        // Default init
        _dotMatrix = new DotMatrix(8, 2, Graphics.COLOR_WHITE);
    }

    function setColor(color as Number) as Void {
        _dotMatrix.setColor(color);
    }
    
    function setShape(shape as Number) as Void {
        _dotMatrix.setShape(shape);
    }

    // --- Helper to apply size ---
    private function applySize(size as Symbol) as Void {
        var config = SIZE_LARGE;
        
        switch (size) {
            case :large:
                config = SIZE_LARGE;
                break;
            case :small:
                config = SIZE_SMALL;
                break;
            case :lines:
                config = SIZE_LINES;
                break;
        }
        
        _dotMatrix.setSize(config[0], config[1]);
        // _dotMatrix.setSmallFont(isSmall); // Removed: Unified 7x7 scheme
    }
    
    // --- Public Interface for Components ---

    function getTimeWidth(hours as Number, minutes as Number, size as Symbol) as Number {
        applySize(size);
        return _dotMatrix.getTimeWidth(hours, minutes);
    }

    function getTextWidth(text as String, size as Symbol) as Number {
        applySize(size);
        return _dotMatrix.getTextWidth(text);
    }

    function getIconWidth(iconId as Number, size as Symbol) as Number {
        applySize(size);
        return _dotMatrix.getIconWidth(iconId);
    }

    function getIconHeight(size as Symbol) as Number {
        var config = SIZE_LARGE;
        switch (size) {
            case :large: config = SIZE_LARGE; break;
            case :small: config = SIZE_SMALL; break;
            case :lines: config = SIZE_LINES; break;
        }
        return 7 * (config[0] + config[1]);
    }

    function getTextHeight(size as Symbol) as Number {
        var config = SIZE_LARGE;
        switch (size) {
            case :large: config = SIZE_LARGE; break;
            case :small: config = SIZE_SMALL; break;
            case :lines: config = SIZE_LINES; break;
        }
        var rows = 7; // Unified 7 rows
        return rows * (config[0] + config[1]);
    }
    
    function getHeight(size as Symbol) as Number {
        // applySize(size); // Removed side effect
        // DotMatrix height is always 7 units
        // We need to expose the calculation: 7 * (dotSize + spacing)
        // But DotMatrix doesn't expose 'getHeight' directly, so we calculate it here or add it to DotMatrix.
        // Let's calculate it here based on our config.
        var config = SIZE_LARGE;
        switch (size) {
            case :large: config = SIZE_LARGE; break;
            case :small: config = SIZE_SMALL; break;
            case :lines: config = SIZE_LINES; break;
        }
        return 7 * (config[0] + config[1]);
    }

    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, size as Symbol) as Void {
        applySize(size);
        _dotMatrix.drawTime(dc, x, y, hours, minutes);
    }

    function drawText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        applySize(size);
        _dotMatrix.drawTextAt(dc, x, y, text);
    }
    
    function drawCenteredText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        applySize(size);
        _dotMatrix.drawCenteredText(dc, x, y, text);
    }

    function drawIcon(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol) as Void {
        applySize(size);
        _dotMatrix.drawIcon(dc, x, y, iconId);
    }

    function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number, size as Symbol) as Void {
        applySize(size);
        _dotMatrix.drawDashedLine(dc, x, y, width);
    }

    function getIconRightPadding(iconId as Number, size as Symbol) as Number {
        applySize(size);
        return _dotMatrix.getIconRightPadding(iconId);
    }

    function getTextLeftPadding(text as String, size as Symbol) as Number {
        applySize(size);
        return _dotMatrix.getTextLeftPadding(text);
    }
}
