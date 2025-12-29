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

    function getTimeRightEdgeOffset(hours as Number, minutes as Number, size as Symbol) as Number {
        // Calculate metrics similar to getTimeWidth but using getTextWidth for accuracy if possible
        // Since we don't have dc here, we rely on DotMatrix logic or hardcoded values.
        // Let's use the same logic as getTimeWidth for consistency.
        
        var mStr = minutes.format("%02d");
        
        var colonWidth = 9;
        var spacing = 2;
        var gap = 14;
        
        if (size == :small) {
            colonWidth = 3;
            spacing = 1;
            gap = 4;
        }
        
        // Note: This assumes fixed width digits. If "1" is narrower, this will be slightly off.
        // But since we are switching to Colon Centering, the Right Edge is determined by the Minutes side.
        // Right Edge = Center + (ColonWidth/2) + Gap + MinutesWidth
        
        // If we want to be precise about "1", we should use getTextWidth.
        // But getTextWidth requires applySize side effect? Yes.
        
        var wM = getTextWidth(mStr, size); // This uses DotMatrix logic which handles "1" correctly
        
        var visualWM = wM - spacing; // getTextWidth likely includes spacing? 
        // DotMatrix.getTextWidth sums (width + spacing). So yes.
        
        var visualWC = colonWidth; // Colon width without spacing
        
        return (visualWC / 2) + gap + visualWM;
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

    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, size as Symbol) as Void {
        var font = getFont(size);
        var gap = 14; // Default gap for Large (dotSize * 2 = 7 * 2)
        var spacing = 2;
        
        if (size == :small) {
            gap = 4; // Default gap for Small (dotSize * 2 = 2 * 2)
            spacing = 1;
        }
        
        // Format time string
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        var colon = ":";
        
        var wH = dc.getTextWidthInPixels(hStr, font);
        var wC = dc.getTextWidthInPixels(colon, font);
        
        // Fix: Subtract spacing from widths because getTextWidthInPixels includes trailing spacing (xadvance)
        // We want the visual width for centering.
        var visualWH = wH - spacing;
        var visualWC = wC - spacing;
        
        // Strategy: Center the Colon
        // This ensures the layout is stable regardless of digit widths (e.g. "1" vs "0")
        
        // Colon starts at: Center - (ColonWidth / 2)
        // Note: visualWC is 9. 9/2 = 4. So x-4.
        var colonX = x - (visualWC / 2);
        
        // Hours ends at: ColonX - Gap
        // Hours starts at: ColonX - Gap - HoursWidth
        var hoursX = colonX - gap - visualWH;
        
        // Minutes starts at: ColonX + ColonWidth + Gap
        var minutesX = colonX + visualWC + gap;
        
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        
        // Draw Hours
        dc.drawText(hoursX, y, font, hStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        
        // Draw Colon
        dc.drawText(colonX, y, font, colon, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        
        // Draw Minutes
        dc.drawText(minutesX, y, font, mStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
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

    function drawBatteryBar(dc as Dc, x as Number, y as Number, width as Number, battery as Float, size as Symbol) as Void {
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
        
        // Calculate active segments based on battery percentage
        var activeSegments = (totalSegments * (battery / 100.0)).toNumber();
        if (activeSegments == 0 && battery > 0) { activeSegments = 1; } 
        
        var currentX = x;
        
        // Center the bar
        var actualWidth = totalSegments * unit;
        var startX = x + (width - actualWidth) / 2;
        currentX = startX;

        for (var i = 0; i < totalSegments; i++) {
            if (i < activeSegments) {
                // Active: Use Theme Color
                dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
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
