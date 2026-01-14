import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.ActivityMonitor;
import Core;

// This class acts as the Bridge/Adapter between the generic Components and the specific DotMatrix implementation.
class ThemeRenderer extends Core.BaseRenderer {

    private var _dotMatrix as DotMatrix;

    // Size Definitions
    // We map generic sizes (Large, Medium, Small) to specific DotMatrix configurations.
    // [DotSize, Spacing]
    private const SIZE_XL = [4, 2];     // Time (New 13x13)
    private const SIZE_LARGE = [7, 2];  // Time
    private const SIZE_SMALL = [2, 1];  // Status/Suffix/Data/Date
    private const SIZE_LINES = [2, 1];  // Lines

    private var _fontXLCircle;
    private var _fontXLSquare;
    private var _fontLargeCircle;
    private var _fontLargeSquare;
    private var _fontSmallCircle;
    private var _fontSmallSquare;
    private var _fontAZ;
    
    private var _shape as Number = 1; // 0: Circle, 1: Square

    function initialize() {
        BaseRenderer.initialize();
        // Default init
        _dotMatrix = new DotMatrix(8, 2, Graphics.COLOR_WHITE);
        
        // Load Custom Fonts
        _fontXLCircle = WatchUi.loadResource(Rez.Fonts.FontXLCircle);
        _fontXLSquare = WatchUi.loadResource(Rez.Fonts.FontXLSquare);
        _fontLargeCircle = WatchUi.loadResource(Rez.Fonts.FontLargeCircle);
        _fontLargeSquare = WatchUi.loadResource(Rez.Fonts.FontLargeSquare);
        _fontSmallCircle = WatchUi.loadResource(Rez.Fonts.FontSmallCircle);
        _fontSmallSquare = WatchUi.loadResource(Rez.Fonts.FontSmallSquare);
        _fontAZ = WatchUi.loadResource(Rez.Fonts.FontAZ);
    }

    function setColor(color as Number) as Void {
        _dotMatrix.setColor(color);
    }
    
    function setShape(shape as Number) as Void {
        _shape = shape;
        _dotMatrix.setShape(shape); // Keep DotMatrix in sync for legacy/fallback
    }
    
    // Helper to get correct font based on size and shape
    public function getFont(size as Symbol) {
        if (size == :xl) {
            return (_shape == 1) ? _fontXLSquare : _fontXLCircle;
        }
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
            case :xl:
                config = SIZE_XL;
                break;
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
        if (size == :xl) { config = SIZE_XL; }
        else if (size == :small) { config = SIZE_SMALL; }
        else if (size == :lines) { config = SIZE_LINES; }
        return config[0];
    }

    function getSpacing(size as Symbol) as Number {
        var config = SIZE_LARGE;
        if (size == :xl) { config = SIZE_XL; }
        else if (size == :small) { config = SIZE_SMALL; }
        else if (size == :lines) { config = SIZE_LINES; }
        return config[1];
    }

    function getTimeWidth(hours as Number, minutes as Number, size as Symbol) as Number {
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        
        var wH = getTextWidth(hStr, size);
        var wM = getTextWidth(mStr, size);
        var wC = getTextWidth(":", size);
        
        var spacing = 7;
        var gap = 7;
        if (size == :small) {
            spacing = 1;
            gap = 2;
        } else if (size == :xl) {
            spacing = 10;
            gap = 10;
        }
        
        var visualWH = wH - spacing;
        var visualWM = wM - spacing;
        var visualWC = wC - spacing;
        
        return visualWH + gap + visualWC + gap + visualWM;
    }

    function getTimeRightEdgeOffset(hours as Number, minutes as Number, seconds as Number, secondaryDisplay as Number, size as Symbol) as Number {
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        var sStr = seconds.format("%02d");
        
        var wH = getTextWidth(hStr, size);
        var wM = getTextWidth(mStr, size);
        var wS = getTextWidth(sStr, size);
        var wC = getTextWidth(":", size);
        
        var spacing = 7;
        var gap = 7;
        if (size == :small) {
            spacing = 1;
            gap = 2;
        } else if (size == :xl) {
            spacing = 10;
            gap = 10;
        }
        
        var visualWH = wH - spacing;
        var visualWM = wM - spacing;
        var visualWS = wS - spacing;
        var visualWC = wC - spacing;
        
        var totalWidth = visualWH + gap + visualWC + gap + visualWM;
        if (secondaryDisplay == 0) { // Seconds
            totalWidth += gap + visualWC + gap + visualWS;
        }
        
        return totalWidth / 2;
    }

    function getTextWidth(text as String, size as Symbol) as Number {
        if (size == :xl) {
            // XL Font: 13x13 dots, 4px size, 2px spacing -> 6px unit.
            // Width = 13 * 6 = 78 per char.
            // Spacing = 10.
            // Width = Count * (Width + Spacing)
            return text.length() * (78 + 10);
        }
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
        var rows = 7;
        switch (size) {
            case :xl: 
                config = SIZE_XL; 
                rows = 13;
                break;
            case :large: config = SIZE_LARGE; break;
            case :small: config = SIZE_SMALL; break;
            case :lines: config = SIZE_LINES; break;
        }
        return rows * (config[0] + config[1]);
    }

    function getTextHeight(size as Symbol) as Number {
        var config = SIZE_LARGE;
        var rows = 7;
        switch (size) {
            case :xl: 
                config = SIZE_XL; 
                rows = 13;
                break;
            case :large: config = SIZE_LARGE; break;
            case :small: config = SIZE_SMALL; break;
            case :lines: config = SIZE_LINES; break;
        }
        return rows * (config[0] + config[1]);
    }
    
    function getHeight(size as Symbol) as Number {
        // applySize(size); // Removed side effect
        // DotMatrix height is always 7 units (except XL which is 13)
        var config = SIZE_LARGE;
        var rows = 7;
        switch (size) {
            case :xl: 
                config = SIZE_XL; 
                rows = 13;
                break;
            case :large: config = SIZE_LARGE; break;
            case :small: config = SIZE_SMALL; break;
            case :lines: config = SIZE_LINES; break;
        }
        return rows * (config[0] + config[1]);
    }

    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, seconds as Number, secondaryDisplay as Number, suffix as String?, size as Symbol) as Void {
        var font = getFont(size);
        var gap = 14; // Default gap for Large (dotSize * 2 = 7 * 2)
        var spacing = 7; // char_spacing for Large
        
        if (size == :small) {
            gap = 4; // Default gap for Small (dotSize * 2 = 2 * 2)
            spacing = 1; // char_spacing for Small
        } else if (size == :xl) {
            gap = 10;
            spacing = 10;
        } else if (size == :large) {
             spacing = 7; // Specifically set for Large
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
        
        // Calculate Main Time Width (HH : MM) for centering
        var mainTimeWidth = visualWH + gap + visualWC + gap + visualWM;
        
        // Start X (Centered based on HH:MM only)
        var startX = x - (mainTimeWidth / 2);
        var currentX = startX;
                // --- Draw Day of Week (Above 1st Digit) ---
        // Calculate DOW Index manually to ensure English strings for the custom font
        // Garmin Epoch (Jan 1 1990) is a Monday.
        var now = Time.now();
        var clockTime = System.getClockTime();
        var timeZoneOffset = clockTime.timeZoneOffset;
        var localNow = now.value() + timeZoneOffset;
        var days = localNow / 86400;
        var dowIndex = days % 7; // 0=Mon, 1=Tue...
        
        var daysStr = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
        var dowStr = daysStr[dowIndex];
        
        // Use FORMAT_SHORT to get month as number (1-12) so we can map to English strings
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        var dayStr = info.day.format("%02d");
        
        var monthsStr = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
        // info.month is 1-12
        var monthStr = monthsStr[info.month - 1];
        
        // Use FontAZ for DOW and Month
        var fontAZ = _fontAZ;
        var fontAZHeight = dc.getFontHeight(fontAZ);
        
        var fontHeight = getTextHeight(size);
        
        // Calculate Header Text Y (Above the Time)
        // Original gap was 10. Let's keep the text floating above the time.
        var dowY = (y - (fontHeight / 2)) - 10 - fontAZHeight;
        
        // Draw Top Separator Line (ABOVE the Header Text)
        // dowY is the top of the header text.
        // Line should be above that.
        var topLineY = dowY - 4; // Add small padding above text

        // --- Draw Configurable Data Field (Above Top Line) ---
        var settings = Core.SettingsManager.getInstance();
        var dataManager = Core.DataManager.getInstance();
        
        // Check if we're in night mode (for premium users)
        var isNight = settings.isNightMode();
        
        // Use getDataFieldType to get the correct data field based on day/night mode
        // position: 0=TopLeft, 2=TopRight
        var dataType1 = settings.getDataFieldType(0, isNight); 
        var dataType2 = settings.getDataFieldType(2, isNight); 
        
        // Get icon colors (-1 means use foreground color)
        var iconColor1 = settings.getIconColor(0);
        var iconColor2 = settings.getIconColor(2);

        var dataStr1 = "";
        var iconId1 = dataType1;
        var dataStr2 = "";
        var iconId2 = dataType2;

        // --- Helper Logic for Data 1 (Left) ---
        if (dataType1 != 4) {
             if (dataType1 == 0) {
                 // Battery - check display mode
                 if (settings.batteryDisplayMode == 1) {
                     dataStr1 = dataManager.batteryInDays.format("%d") + "d";
                 } else {
                     dataStr1 = dataManager.battery.format("%d");
                 }
             }
             else if (dataType1 == 1) { dataStr1 = dataManager.steps.format("%d"); }
             else if (dataType1 == 2) { dataStr1 = dataManager.calories.format("%d"); }
             else if (dataType1 == 3) { dataStr1 = dataManager.heartRate.format("%d"); }
             else if (dataType1 == 5) { iconId1=5; if (dataManager.pressure!=null) { dataStr1=(dataManager.pressure/100).format("%d"); } else { dataStr1="--"; } }
             else if (dataType1 == 7) { dataStr1 = dataManager.pulseOx.format("%d"); }
             else if (dataType1 == 8) { dataStr1 = dataManager.bodyBattery.format("%d"); }
             else if (dataType1 == 9) { dataStr1 = dataManager.vo2Max.format("%d"); }
             else if (dataType1 == 10) { dataStr1 = dataManager.hrvStatus.format("%d"); }
             else if (dataType1 == 11) { dataStr1 = dataManager.stress.format("%d"); }
             else if (dataType1 == 12) { dataStr1 = dataManager.floorsClimbed.format("%d"); }
        }

        // --- Helper Logic for Data 2 (Right) ---
        if (dataType2 != 4) {
             if (dataType2 == 0) {
                 // Battery - check display mode
                 if (settings.batteryDisplayMode == 1) {
                     dataStr2 = dataManager.batteryInDays.format("%d") + "d";
                 } else {
                     dataStr2 = dataManager.battery.format("%d");
                 }
             }
             else if (dataType2 == 1) { dataStr2 = dataManager.steps.format("%d"); }
             else if (dataType2 == 2) { dataStr2 = dataManager.calories.format("%d"); }
             else if (dataType2 == 3) { dataStr2 = dataManager.heartRate.format("%d"); }
             else if (dataType2 == 5) { iconId2=5; if (dataManager.pressure!=null) { dataStr2=(dataManager.pressure/100).format("%d"); } else { dataStr2="--"; } }
             else if (dataType2 == 7) { dataStr2 = dataManager.pulseOx.format("%d"); }
             else if (dataType2 == 8) { dataStr2 = dataManager.bodyBattery.format("%d"); }
             else if (dataType2 == 9) { dataStr2 = dataManager.vo2Max.format("%d"); }
             else if (dataType2 == 10) { dataStr2 = dataManager.hrvStatus.format("%d"); }
             else if (dataType2 == 11) { dataStr2 = dataManager.stress.format("%d"); }
             else if (dataType2 == 12) { dataStr2 = dataManager.floorsClimbed.format("%d"); }
        }

        // --- Render ---
        var iconWidth1 = 0; var textWidth1 = 0;
        var iconWidth2 = 0; var textWidth2 = 0;
        var iconGap = 3; // Separate Icon and Text nicely
        var itemGap = 10; // Gap between two data items
        
        if (!dataStr1.equals("")) {
             iconWidth1 = getIconWidth(iconId1, :small);
             textWidth1 = getTextWidth(dataStr1, :small);
        }
        if (!dataStr2.equals("")) {
             iconWidth2 = getIconWidth(iconId2, :small);
             textWidth2 = getTextWidth(dataStr2, :small);
        }
        
        var totalWidth = 0;
        if (!dataStr1.equals("")) { totalWidth += iconWidth1 + iconGap + textWidth1; }
        if (!dataStr2.equals("")) { 
             if (totalWidth > 0) { totalWidth += itemGap; }
             totalWidth += iconWidth2 + iconGap + textWidth2; 
        }
        
        var smallFontHeight = getTextHeight(:small);
        var dataY = topLineY - smallFontHeight - 10;
        
        // Draw Item 1 (Left Aligned)
        if (!dataStr1.equals("")) {
             var dataX1 = startX;
             
             // Icon is drawn Top-Left aligned, with custom color if set
             if (iconColor1 != -1) {
                 drawIconWithColor(dc, dataX1, dataY, iconId1, :small, iconColor1);
             } else {
                 drawIcon(dc, dataX1, dataY, iconId1, :small);
             }
             
             // Use drawDigitBlock for Data 1 (Supports Background)
             var fontSmall = getFont(:small);
             var inactiveColor = 0x303030; // Dark Gray
             
             // drawDigitBlock uses VCENTER, so we need to pass the vertical center Y
             var centerY = dataY + (smallFontHeight / 2);
             
             drawDigitBlock(dc, dataX1 + iconWidth1 + iconGap, centerY, dataStr1, fontSmall, inactiveColor, _dotMatrix._color, :small);
        }
        
        // Draw Item 2 (Right Aligned)
        if (!dataStr2.equals("")) {
             var width2 = iconWidth2 + iconGap + textWidth2;
             var rightEdge = startX + mainTimeWidth;
             var dataX2 = rightEdge - width2;

             // Icon with custom color if set
             if (iconColor2 != -1) {
                 drawIconWithColor(dc, dataX2, dataY, iconId2, :small, iconColor2);
             } else {
                 drawIcon(dc, dataX2, dataY, iconId2, :small);
             }
             
             // Use drawDigitBlock for Data 2 as well (Supports Background)
             var fontSmall = getFont(:small);
             var inactiveColor = 0x303030; // Dark Gray
             var centerY = dataY + (smallFontHeight / 2);

             drawDigitBlock(dc, dataX2 + iconWidth2 + iconGap, centerY, dataStr2, fontSmall, inactiveColor, _dotMatrix._color, :small);
        }

        dc.setColor(0x303030, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(startX, topLineY, mainTimeWidth, 2);
        
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        
        // --- Calculate Horizontal Positions for Alignment ---
        // Need specific widths of single digits to align headers precisely.
        // Assumes uniform digit width essentially.
        var wOneDigit = dc.getTextWidthInPixels("0", font) - spacing; // Approximate visual width of one digit
        
        // H1 Right Edge: Start + Width of 1st Digit
        var xH1_Right = startX + wOneDigit;
        
        // H2 Left Edge: Start + Width of 1st Digit + Gap
        // Note: getTextWidthInPixels("HH") includes internal spacing.
        // H2 starts after H1 + Spacing? 
        // Based on drawTime logic: HStr is drawn as one block "HH".
        // drawDigitBlock iterates chars. x advances by charWidth + spacing.
        // So H2 starts at startX + wOneDigit + spacing.
        var xH2_Left = startX + wOneDigit + spacing;
        
        // M1 Right Edge: Need start of Minutes block + Width of 1st Digit
        // Minutes Start = startX + visualWH (HH width) + gap + visualWC (Colon width) + gap
        var startX_Min = startX + visualWH + gap + visualWC + gap;
        var xM1_Right = startX_Min + wOneDigit;
        
        // M2 Right Edge: End of Minutes Block (approximately)
        var xM2_Right = startX_Min + visualWM;
        
        // --- PROPER DRAWING ---
        
        // 1. Month (e.g. Jan) -> Above H1 (Right Aligned)
        dc.drawText(xH1_Right, dowY, fontAZ, monthStr, Graphics.TEXT_JUSTIFY_RIGHT);
        
        // 2. Date (e.g. /08) -> Above H2 (Left Aligned)
        var dateStr = "/" + dayStr;
        dc.drawText(xH2_Left, dowY, fontAZ, dateStr, Graphics.TEXT_JUSTIFY_LEFT); 
        
        // 3. Day of Week (e.g. Mon) -> Above M1 (Right Aligned)
        dc.drawText(xM1_Right, dowY, fontAZ, dowStr, Graphics.TEXT_JUSTIFY_RIGHT);
        
        // 4. Secondary Display -> Above M2 (Right Aligned)
        // secondaryDisplay: 0=Seconds, 1=AM/PM, 2=Year, 3=None
        if (secondaryDisplay == 0) {
            // Seconds
            dc.drawText(xM2_Right, dowY, fontAZ, sStr, Graphics.TEXT_JUSTIFY_RIGHT);
        } else if (secondaryDisplay == 1) {
            // AM/PM
            if (suffix != null) {
                dc.drawText(xM2_Right, dowY, fontAZ, suffix, Graphics.TEXT_JUSTIFY_RIGHT);
            }
        } else if (secondaryDisplay == 2) {
            // Year (e.g. 26)
            var yearStr = (info.year % 100).format("%02d");
            dc.drawText(xM2_Right, dowY, fontAZ, yearStr, Graphics.TEXT_JUSTIFY_RIGHT);
        }
        // secondaryDisplay == 3: None, don't draw anything

        // ------------------------------------------
                // Define Inactive Color
        var inactiveColor = 0x303030;
        
        // Helper to draw background + foreground
        // We need to draw character by character to align background correctly
        
        // Draw Hours
        drawDigitBlock(dc, currentX, y, hStr, font, inactiveColor, _dotMatrix._color, size);
        currentX += visualWH + gap;
        
        // Draw Colon 1
        drawDigitBlock(dc, currentX, y, colon, font, inactiveColor, _dotMatrix._color, size);
        currentX += visualWC + gap;
        
        // Draw Minutes
        drawDigitBlock(dc, currentX, y, mStr, font, inactiveColor, _dotMatrix._color, size);
        currentX += visualWM + gap;
        
        // Draw Separator Line
        fontHeight = getTextHeight(size);
        var lineY = y + (fontHeight / 2) + 10;
        dc.setColor(0x303030, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(startX, lineY, mainTimeWidth, 2);
    }

    // Helper to draw a string of digits with background
    function drawDigitBlock(dc as Dc, x as Number, y as Number, text as String, font, bgColor as Number, fgColor as Number, size as Symbol) as Void {
        var chars = text.toCharArray();
        var currentX = x;
        
        // Determine Background Char
        var bgChar = "{"; // Default Digit Background
        var isColon = text.equals(":");
        
        for (var i = 0; i < chars.size(); i++) {
            var charStr = chars[i].toString();
            
            // 1. Draw Background
            if ((size == :xl || size == :small) && !isColon) {
                dc.setColor(bgColor, Graphics.COLOR_TRANSPARENT);
                dc.drawText(currentX, y, font, bgChar, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
            
            // 2. Draw Foreground
            dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(currentX, y, font, charStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            
            // Advance X
            // We need the width of this specific char
            var charWidth = dc.getTextWidthInPixels(charStr, font);
            // Note: getTextWidthInPixels includes the trailing spacing (xadvance)
            // But we want to advance by exactly that amount for the next char
            currentX += charWidth; 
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
                dc.setColor(0x303030, Graphics.COLOR_TRANSPARENT);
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
