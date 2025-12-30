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

    private var _fontLargeCircle;
    private var _fontLargeSquare;
    private var _fontSmallCircle;
    private var _fontSmallSquare;
    
    private var _shape as Number = 1; // 0: Circle, 1: Square

    function initialize() {
        BaseRenderer.initialize();
        // Default init
        _dotMatrix = new DotMatrix(8, 2, Graphics.COLOR_WHITE);
        
        // Load Custom Fonts
        _fontLargeCircle = WatchUi.loadResource(Rez.Fonts.FontLargeCircle);
        _fontLargeSquare = WatchUi.loadResource(Rez.Fonts.FontLargeSquare);
        _fontSmallCircle = WatchUi.loadResource(Rez.Fonts.FontSmallCircle);
        _fontSmallSquare = WatchUi.loadResource(Rez.Fonts.FontSmallSquare);
    }

    function setColor(color as Number) as Void {
        _dotMatrix.setColor(color);
    }
    
    function setShape(shape as Number) as Void {
        _shape = shape;
        _dotMatrix.setShape(shape); // Keep DotMatrix in sync for legacy/fallback
    }
    
    // Helper to get correct font based on size and shape
    private function getFont(size as Symbol) {
        if (size == :small) {
            return (_shape == 1) ? _fontSmallSquare : _fontSmallCircle;
        }
        // Default to Large
        return (_shape == 1) ? _fontLargeSquare : _fontLargeCircle;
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

    function getDotSize(size as Symbol) as Number {
        var config = SIZE_LARGE;
        if (size == :small) { config = SIZE_SMALL; }
        else if (size == :lines) { config = SIZE_LINES; }
        return config[0];
    }

    function getSpacing(size as Symbol) as Number {
        var config = SIZE_LARGE;
        if (size == :small) { config = SIZE_SMALL; }
        else if (size == :lines) { config = SIZE_LINES; }
        return config[1];
    }

    function getTimeWidth(hours as Number, minutes as Number, size as Symbol) as Number {
        // Calculate width manually based on font metrics to match drawTime logic
        // Large: Digit=45+2, Colon=9+2, Gap=14
        // Small: Digit=15+1, Colon=3+1, Gap=4
        
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        
        var digitWidth = 45;
        var colonWidth = 9;
        var spacing = 2;
        var gap = 14;
        
        if (size == :small) {
            digitWidth = 15;
            colonWidth = 3;
            spacing = 1;
            gap = 4;
        }
        
        // Width = (Digit + Spacing) * Count
        // But last char doesn't visually have spacing, but xadvance includes it.
        // drawTime logic: wH + gap + wC + gap + wM
        // wH = len(hStr) * (digitWidth + spacing)
        
        var wH = hStr.length() * (digitWidth + spacing);
        var wM = mStr.length() * (digitWidth + spacing);
        var wC = colonWidth + spacing;
        
        // Visual correction: subtract spacing from the last element of each block?
        // In drawTime we subtract spacing for centering calculation.
        // Here we should return the "visual width" that TimeElement expects?
        // TimeElement uses it to center the whole block.
        // So we should return the same TotalWidth as drawTime calculates.
        
        // drawTime TotalWidth = wH + gap + wC + gap + wM
        // But we are going to fix drawTime to use (wH-spacing) + gap + ...
        
        // Let's return the "Visual Width"
        var visualWH = wH - spacing;
        var visualWM = wM - spacing;
        var visualWC = wC - spacing;
        
        return visualWH + gap + visualWC + gap + visualWM;
    }

    function getTimeRightEdgeOffset(hours as Number, minutes as Number, seconds as Number, showSeconds as Boolean, size as Symbol) as Number {
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        var sStr = seconds.format("%02d");
        
        var wH = getTextWidth(hStr, size);
        var wM = getTextWidth(mStr, size);
        var wS = getTextWidth(sStr, size);
        var wC = getTextWidth(":", size);
        
        var spacing = 2;
        var gap = 7;
        if (size == :small) {
            spacing = 1;
            gap = 2;
        }
        
        var visualWH = wH - spacing;
        var visualWM = wM - spacing;
        var visualWS = wS - spacing;
        var visualWC = wC - spacing;
        
        var totalWidth = visualWH + gap + visualWC + gap + visualWM;
        if (showSeconds) {
            totalWidth += gap + visualWC + gap + visualWS;
        }
        
        return totalWidth / 2;
    }

    function getTextWidth(text as String, size as Symbol) as Number {
        // Use DotMatrix logic for width calculation as it matches our font generation logic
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

    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, seconds as Number, showSeconds as Boolean, suffix as String?, size as Symbol) as Void {
        var font = getFont(size);
        var gap = 7; // Default gap for Large (dotSize * 1 = 7 * 1)
        var spacing = 2;
        
        if (size == :small) {
            gap = 2; // Default gap for Small (dotSize * 1 = 2 * 1)
            spacing = 1;
        }
        
        // Format time string
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        var sStr = seconds.format("%02d");
        var colon = ":";
        
        var wH = dc.getTextWidthInPixels(hStr, font);
        var wM = dc.getTextWidthInPixels(mStr, font);
        var wC = dc.getTextWidthInPixels(colon, font);
        
        // Fix: Subtract spacing from widths because getTextWidthInPixels includes trailing spacing (xadvance)
        var visualWH = wH - spacing;
        var visualWM = wM - spacing;
        var visualWC = wC - spacing;
        
        // Calculate Total Width
        // HH : MM
        var totalWidth = visualWH + gap + visualWC + gap + visualWM;
        
        var stackMode = (showSeconds && suffix != null);
        var fontSmall = getFont(:small);
        var wS = 0;
        var visualWS = 0;
        var wSuffix = 0;
        var visualWSuffix = 0;

        if (stackMode) {
            // Stacked Mode: Seconds (Top) + Suffix (Bottom)
            wS = dc.getTextWidthInPixels(sStr, fontSmall);
            wSuffix = dc.getTextWidthInPixels(suffix, fontSmall);
            
            // Small font spacing is 1
            visualWS = wS - 1;
            visualWSuffix = wSuffix - 1;
            
            var stackWidth = (visualWS > visualWSuffix) ? visualWS : visualWSuffix;
            totalWidth += gap + stackWidth;
        } else if (showSeconds) {
            // Inline Seconds (Large)
            wS = dc.getTextWidthInPixels(sStr, font);
            visualWS = wS - spacing;
            totalWidth += gap + visualWC + gap + visualWS;
        } else if (suffix != null) {
            // Inline Suffix (Small)
            wSuffix = dc.getTextWidthInPixels(suffix, fontSmall);
            visualWSuffix = wSuffix - 1;
            totalWidth += gap + visualWSuffix;
        }
        
        // Start X (Centered)
        var startX = x - (totalWidth / 2);
        var currentX = startX;
        
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        
        // Draw Hours
        dc.drawText(currentX, y, font, hStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        currentX += visualWH + gap;
        
        // Draw Colon 1
        dc.drawText(currentX, y, font, colon, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        currentX += visualWC + gap;
        
        // Draw Minutes
        dc.drawText(currentX, y, font, mStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        currentX += visualWM + gap;
        
        if (stackMode) {
            // Draw Stacked
            var yTop = y - 15;
            var yBottom = y + 15;
            
            // Center align the stack elements relative to the stack column?
            // Or Left align?
            // Let's Left align to currentX.
            
            dc.drawText(currentX, yTop, fontSmall, sStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.drawText(currentX, yBottom, fontSmall, suffix, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            
        } else if (showSeconds) {
            // Draw Colon 2
            dc.drawText(currentX, y, font, colon, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            currentX += visualWC + gap;
            
            // Draw Seconds
            dc.drawText(currentX, y, font, sStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (suffix != null) {
            // Draw Suffix (Bottom Aligned)
            var ySuffix = y + 21; 
            dc.drawText(currentX, ySuffix, fontSmall, suffix, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    function drawText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        var font = getFont(size);
        
        // Adjust Y to center vertically if needed, or match DotMatrix alignment.
        // DotMatrix draws from top-left of the grid.
        // dc.drawText with TEXT_JUSTIFY_LEFT draws from top-left? 
        // No, standard is: (x, y) is the anchor.
        // If we use TEXT_JUSTIFY_LEFT, (x,y) is the left-center or top-left depending on flags?
        // Actually, standard dc.drawText(x, y, font, text, justification)
        // Default alignment for Y is usually centered or top depending on the font baseline.
        // Our custom font has ascent = height.
        // Let's try drawing with TOP alignment if available, or just test.
        // Usually for custom fonts, we might need to tweak Y.
        
        // Let's try using the font directly.
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        
        // Note: DotMatrix.drawTextAt(x, y) draws with (x,y) as Top-Left.
        // dc.drawText(x, y, font, text, LEFT) -> y is usually the top of the font for custom fonts?
        // Let's verify on device. For now, we assume standard behavior.
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_LEFT);
    }
    
    function drawCenteredText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        var font = getFont(size);
        
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        
        // DotMatrix.drawCenteredText calculates startX and startY to center the grid.
        // dc.drawText with CENTER justification does this automatically for X.
        // For Y, we need to be careful.
        // DotMatrix centers it vertically based on 7 rows.
        // dc.drawText(..., CENTER | VCENTER) is ideal.
        
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawStatusDot(dc as Dc, x as Number, y as Number, size as Symbol, color as Number) as Void {
        // Draw a solid circle (not dot matrix style)
        // Center it vertically based on the font height
        
        var height = getTextHeight(size);
        var centerY = y + (height / 2);
        
        // Determine radius
        var radius = 5;
        if (size == :large) { radius = 5; }
        
        // Center X is x + radius (assuming x is left edge)
        var centerX = x + radius;
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(centerX, centerY, radius);
    }

    function getStatusDotWidth(size as Symbol) as Number {
        var radius = 3;
        if (size == :large) { radius = 5; }
        return radius * 2;
    }

    function drawIcon(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol) as Void {
        // Use Font for Icons
        var font = getFont(size);
        // Map iconId to Unicode Private Use Area (0xE000 + iconId)
        var iconChar = (0xE000 + iconId).toChar().toString();
        
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, iconChar, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function drawIconWithColor(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol, color as Number) as Void {
        var font = getFont(size);
        var iconChar = (0xE000 + iconId).toChar().toString();
        
        // Use specific color for this icon
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, iconChar, Graphics.TEXT_JUSTIFY_LEFT);
        
        // Restore default color? 
        // It's better if the next draw call sets its own color, but to be safe:
        // dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
    }

    function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number, size as Symbol) as Void {
        applySize(size);
        _dotMatrix.drawDashedLine(dc, x, y, width);
    }

    function drawBatteryBar(dc as Dc, x as Number, y as Number, width as Number, battery as Float, size as Symbol, color as Number, alignRight as Boolean) as Void {
        // Use the new 3x2 Icon (Index 13)
        var iconId = 13;
        var font = getFont(size);
        var iconChar = (0xE000 + iconId).toChar().toString();
        
        // Get width of one segment
        var segmentWidth = getIconWidth(iconId, size);
        // Add some spacing between segments (Increased for better separation)
        var spacing = 4; 
        if (size == :small) { spacing = 2; }
        
        var unit = segmentWidth + spacing;
        
        // Calculate total segments that fit in width
        var totalSegments = width / unit;
        
        // Limit to Max 20 segments
        if (totalSegments > 20) {
            totalSegments = 20;
        }
        
        // Calculate active segments based on battery percentage
        var activeSegments = (totalSegments * (battery / 100.0)).toNumber();
        if (activeSegments == 0 && battery > 0) { activeSegments = 1; } 
        
        var currentX = x;
        
        // Align the bar
        var actualWidth = totalSegments * unit;
        var startX = x;
        
        if (alignRight) {
            // Align Right: Start pushed to the right
            startX = x + (width - actualWidth);
        } else {
            // Align Left: Start at x
            startX = x;
        }
        
        currentX = startX;

        for (var i = 0; i < totalSegments; i++) {
            if (i < activeSegments) {
                // Active: Use Specified Color (or Theme Color if -1)
                var activeColor = (color != -1) ? color : _dotMatrix._color;
                dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
            } else {
                // Inactive: Use Dimmed Color
                dc.setColor(0x444444, Graphics.COLOR_TRANSPARENT);
            }
            
            // Draw the 3x2 Icon
            dc.drawText(currentX, y, font, iconChar, Graphics.TEXT_JUSTIFY_LEFT);
            
            currentX += unit;
        }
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
