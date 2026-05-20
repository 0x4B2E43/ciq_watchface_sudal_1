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
    private var _dotDigit as Core.DotDigit?;

    // Size Definitions
    // We map generic sizes (Large, Medium, Small) to specific DotMatrix configurations.
    // [DotSize, Spacing]
    private const SIZE_XL = [4, 2];     // Time (New 13x13)
    private const SIZE_LARGE = [7, 2];  // Time
    private const SIZE_SMALL = [2, 1];  // Status/Suffix/Data/Date
    private const SIZE_LINES = [2, 1];  // Lines

    // Only the fonts for the currently-selected shape are kept resident,
    // roughly halving font RAM vs. loading both the circle and square sets.
    private var _fontXL;
    private var _fontLarge;
    private var _fontSmall;
    private var _fontAZ;
    private var _loadedShape as Number = -1; // shape whose fonts are currently resident (-1 = none)

    private var _shape as Number = 1; // 0: Circle, 1: Square

    // Pre-allocated constant tables and scratch buffers. These live for the
    // renderer's lifetime so the per-frame draw path (drawTime ->
    // drawTopDataFields/drawHeaderInfo) never allocates inside onUpdate.
    private const DAYS_STR = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    private const MONTHS_STR = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    private var _iconChars as Array<String>;                     // iconId -> private-use-area glyph string
    private var _anchors as Array<Number> = [0, 0, 0, 0];        // H1/H2/M1/M2 x-positions, mutated each frame
    private var _fieldStrs as Array<String> = ["", "", "", ""];  // formatted data-field values
    private var _fieldIcons as Array<Number> = [0, 0, 0, 0];     // data-field icon ids
    private var _fieldColors as Array<Number> = [0, 0, 0, 0];    // data-field icon colors

    function initialize() {
        BaseRenderer.initialize();
        // Default init
        _dotMatrix = new DotMatrix(8, 2, Graphics.COLOR_WHITE);
        
        // FontAZ is shape-independent; load it once.
        _fontAZ = WatchUi.loadResource(Rez.Fonts.FontAZ);
        // Load the shape-specific fonts for the default shape only.
        loadFontsForShape(_shape);

        _dotDigit = new Core.DotDigit();

        // Build the icon glyph cache once (ids 0..14 map to PUA 0xE000+),
        // so drawIcon/drawBatteryBar never build a String per frame.
        _iconChars = new [15] as Array<String>;
        for (var i = 0; i < 15; i++) {
            _iconChars[i] = (0xE000 + i).toChar().toString();
        }
    }

    function setColor(color as Number) as Void {
        _dotMatrix.setColor(color);
    }
    
    function setShape(shape as Number) as Void {
        _shape = shape;
        loadFontsForShape(shape); // swap resident fonts only when the shape actually changes
        _dotMatrix.setShape(shape); // Keep DotMatrix in sync for legacy/fallback
    }

    // Load (or swap to) the XL/Large/Small fonts for the given shape, releasing
    // the previous set by dropping its references. No-op if already loaded.
    private function loadFontsForShape(shape as Number) as Void {
        if (shape == _loadedShape) { return; }
        if (shape == 1) { // Square
            _fontXL = WatchUi.loadResource(Rez.Fonts.FontXLSquare);
            _fontLarge = WatchUi.loadResource(Rez.Fonts.FontLargeSquare);
            _fontSmall = WatchUi.loadResource(Rez.Fonts.FontSmallSquare);
        } else { // Circle
            _fontXL = WatchUi.loadResource(Rez.Fonts.FontXLCircle);
            _fontLarge = WatchUi.loadResource(Rez.Fonts.FontLargeCircle);
            _fontSmall = WatchUi.loadResource(Rez.Fonts.FontSmallCircle);
        }
        _loadedShape = shape;
    }

    // Helper to get correct font based on size (shape is already baked into the resident set)
    public function getFont(size as Symbol) {
        if (size == :xl) { return _fontXL; }
        if (size == :small) { return _fontSmall; }
        return _fontLarge; // Default to Large
    }

    // ...existing code...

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
            return text.length() * (78 + 10);
        }
        
        // Manual Calculation (Replaces DotMatrix.getTextWidth)
        var dotSize = getDotSize(size);
        var spacing = getSpacing(size);
        var unit = dotSize + spacing;
        var padding = dotSize; 
        var defaultCharWidth = 5 * unit;
        
        var width = 0;
        var chars = text.toCharArray();
        
        for (var i = 0; i < chars.size(); i++) {
            var char = chars[i];
            if (char == ' ') {
                width += 3 * unit;
            } else if (char == 'k') {
                width += 4 * unit;
            } else if (char == '1') {
                width += 3 * unit;
            } else if (char == ':') {
                width += 2 * unit; // Colon
            } else {
                width += defaultCharWidth;
            }
            
            if (i < chars.size() - 1) {
                width += padding;
            }
        }
        return width;
    }

    function getIconWidth(iconId as Number, size as Symbol) as Number {
        var dotSize = getDotSize(size);
        var spacing = getSpacing(size);
        var unit = dotSize + spacing;
        
        // Special Case: Battery Bar Segments (Icon 13) are 3x2
        if (iconId == 13) {
            return 3 * unit;
        }
        
        // Default Icon is 7x7
        var cols = 7;
        return cols * unit;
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

    // ============================================
    // Modular Digit Interface Implementation
    // ============================================
    function drawModularDigit(dc as Dc, x as Number, y as Number, digit as String, size as Symbol, activeColor as Number, inactiveColor as Number, flags as Number) as Void {
        if (_dotDigit != null) {
            var font = getFont(size);
            _dotDigit.draw(dc, x, y, digit, font, activeColor, inactiveColor, flags);
        }
    }

    // ============================================
    // drawTime - Main Entry Point (Refactored)
    // ============================================
    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, seconds as Number, secondaryDisplay as Number, suffix as String?, size as Symbol) as Void {
        var font = getFont(size);
        var gap = 14;
        var spacing = 7;
        
        if (size == :small) {
            gap = 4;
            spacing = 1;
        } else if (size == :xl) {
            gap = 10;
            spacing = 10;
        }
        
        // Format time strings
        var hStr = hours.format("%02d");
        var mStr = minutes.format("%02d");
        var sStr = seconds.format("%02d");
        
        var wH = dc.getTextWidthInPixels(hStr, font);
        var wM = dc.getTextWidthInPixels(mStr, font);
        var wC = dc.getTextWidthInPixels(":", font);
        
        var visualWH = wH - spacing;
        var visualWM = wM - spacing;
        var visualWC = wC - spacing;
        
        var mainTimeWidth = visualWH + gap + visualWC + gap + visualWM;
        var startX = x - (mainTimeWidth / 2);
        
        var fontHeight = getTextHeight(size);
        var fontAZHeight = dc.getFontHeight(_fontAZ);
        var headerY = (y - (fontHeight / 2)) - 10 - fontAZHeight;
        var topLineY = headerY - 4;
        
        // 4. Draw Time Digits (HH:MM) and Calculate Anchors for Data Fields
        // We need to know exactly where H1, H2, M1, M2 start to align data fields
        
        // H1 Start
        var xH1 = startX;
        // H2 Start = xH1 + width(H1)
        var wH1 = dc.getTextWidthInPixels(hStr.substring(0, 1), font);
        var xH2 = xH1 + wH1;
        
        // M1 Start = startX + visualWH + gap + visualWC + gap
        var xM1 = startX + visualWH + gap + visualWC + gap;
        // M2 Start = xM1 + width(M1)
        var wM1 = dc.getTextWidthInPixels(mStr.substring(0, 1), font);
        var xM2 = xM1 + wM1;
        
        _anchors[0] = xH1;
        _anchors[1] = xH2;
        _anchors[2] = xM1;
        _anchors[3] = xM2;

        // 1. Draw Data Fields (Top) - Re-ordered call to use anchors
        // Note: moved down because we need anchors calculated from time layout
        // But wait, TopDataFields draws ABOVE time.
        // We can explicitly calculate anchors first, then draw top fields, then draw time.
        
        drawTopDataFields(dc, topLineY, _anchors);
        
        // 2. Draw Top Separator Line
        dc.setColor(Core.Colors.INACTIVE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(startX, topLineY, mainTimeWidth, 2);
        
        // 3. Draw Header Info (Date/DOW/Secondary)
        drawHeaderInfo(dc, startX, headerY, mainTimeWidth, visualWH, visualWC, gap, spacing, font, sStr, secondaryDisplay, suffix);
        
        // 4. Draw Time Digits (HH:MM)
        // We reuse the strings and positions
        drawTimeDigits(dc, startX, y, hStr, mStr, font, visualWH, visualWC, gap, size);
        
        // 5. Draw Bottom Separator Line
        var lineY = y + (fontHeight / 2) + 10;
        dc.setColor(Core.Colors.INACTIVE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(startX, lineY, mainTimeWidth, 2);
    }

    // ============================================
    // drawTopDataFields - Data Fields Above Time
    // ============================================
    private function drawTopDataFields(dc as Dc, topLineY as Number, anchors as Array<Number>) as Void {
        var settings = Core.SettingsManager.getInstance();
        var dataManager = Core.DataManager.getInstance();
        var isNight = settings.isNightMode();
        
        var dataType1 = settings.getDataFieldType(0, isNight); // TL
        var dataType2 = settings.getDataFieldType(2, isNight); // TR
        var dataTypeMidL = settings.getDataFieldType(1, isNight); // MidL
        var dataTypeMidR = settings.getDataFieldType(3, isNight); // MidR
        
        var iconColor1 = settings.getIconColor(0);
        var iconColor2 = settings.getIconColor(2);
        var iconColorMidL = settings.getIconColor(1);
        var iconColorMidR = settings.getIconColor(3);

        var dataStr1 = dataManager.getFormattedValue(dataType1, settings.batteryDisplayMode);
        var dataStr2 = dataManager.getFormattedValue(dataType2, settings.batteryDisplayMode);
        var dataStrMidL = dataManager.getFormattedValue(dataTypeMidL, settings.batteryDisplayMode);
        var dataStrMidR = dataManager.getFormattedValue(dataTypeMidR, settings.batteryDisplayMode);
        
        var iconId1 = dataType1;
        var iconId2 = dataType2;
        var iconIdMidL = dataTypeMidL;
        var iconIdMidR = dataTypeMidR;

        var smallFontHeight = getTextHeight(:small);
        var dataY = topLineY - smallFontHeight - 10;
        var iconGap = 2; // Reduced gap for tighter fit
        var inactiveColor = Core.Colors.INACTIVE;
        var fontSmall = getFont(:small);

        // Map data to anchors: [TL, MidL, MidR, TR] -> [H1, H2, M1, M2].
        // Fill pre-allocated scratch buffers instead of allocating per frame.
        _fieldStrs[0] = dataStr1; _fieldStrs[1] = dataStrMidL; _fieldStrs[2] = dataStrMidR; _fieldStrs[3] = dataStr2;
        _fieldIcons[0] = iconId1; _fieldIcons[1] = iconIdMidL; _fieldIcons[2] = iconIdMidR; _fieldIcons[3] = iconId2;
        _fieldColors[0] = iconColor1; _fieldColors[1] = iconColorMidL; _fieldColors[2] = iconColorMidR; _fieldColors[3] = iconColor2;

        for (var i = 0; i < 4; i++) {
            if (i >= anchors.size()) { break; }
            var anchorX = anchors[i];

            if (!_fieldStrs[i].equals("")) {
                var iconWidth = getIconWidth(_fieldIcons[i], :small);

                // Align Left: Icon starts at anchorX
                var blockX = anchorX;

                if (_fieldColors[i] != -1) {
                    drawIconWithColor(dc, blockX, dataY, _fieldIcons[i], :small, _fieldColors[i]);
                } else {
                    drawIcon(dc, blockX, dataY, _fieldIcons[i], :small);
                }

                var centerY = (dataY + (smallFontHeight / 2)).toNumber();
                drawDigitBlock(dc, blockX + iconWidth + iconGap, centerY, _fieldStrs[i], fontSmall, inactiveColor, _dotMatrix._color, :small);
            }
        }
    }

    // ============================================
    // drawHeaderInfo - Date, DOW, Secondary Display
    // ============================================
    private function drawHeaderInfo(dc as Dc, startX as Number, headerY as Number, mainTimeWidth as Number, 
                                     visualWH as Number, visualWC as Number, gap as Number, spacing as Number, 
                                     font, sStr as String, secondaryDisplay as Number, suffix as String?) as Void {
        // Calculate date info
        var now = Time.now();
        var clockTime = System.getClockTime();
        var localNow = now.value() + clockTime.timeZoneOffset;
        var dowIndex = (localNow / 86400) % 7;
        
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        var dayStr = info.day.format("/%02d"); // prefix in format string to avoid per-frame "/" concat
        var monthStr = MONTHS_STR[info.month - 1];
        var dowStr = DAYS_STR[dowIndex];
        
        // Calculate X positions for alignment
        var wOneDigit = dc.getTextWidthInPixels("0", font) - spacing;
        var xH1_Right = startX + wOneDigit;
        var xH2_Right = startX + 2 * wOneDigit + spacing;
        var startX_Min = startX + visualWH + gap + visualWC + gap;
        var xM1_Right = startX_Min + wOneDigit;
        var xM2_Right = startX_Min + (mainTimeWidth - visualWH - gap - visualWC - gap - visualWH + visualWH);
        xM2_Right = startX + mainTimeWidth; // Simplified: right edge
        
        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        
        // 1. Month (Above H1, Right Aligned)
        dc.drawText(xH1_Right, headerY, _fontAZ, monthStr, Graphics.TEXT_JUSTIFY_RIGHT);
        
        // 2. Date (Above H2, Right Aligned) - dayStr already carries the "/" prefix
        dc.drawText(xH2_Right, headerY, _fontAZ, dayStr, Graphics.TEXT_JUSTIFY_RIGHT);
        
        // 3. Day of Week (Above M1, Right Aligned)
        dc.drawText(xM1_Right, headerY, _fontAZ, dowStr, Graphics.TEXT_JUSTIFY_RIGHT);
        
        // 4. Secondary Display (Above M2, Right Aligned)
        if (secondaryDisplay == 0) {
            dc.drawText(xM2_Right, headerY, _fontAZ, sStr, Graphics.TEXT_JUSTIFY_RIGHT);
        } else if (secondaryDisplay == 1 && suffix != null) {
            dc.drawText(xM2_Right, headerY, _fontAZ, suffix, Graphics.TEXT_JUSTIFY_RIGHT);
        } else if (secondaryDisplay == 2) {
            var yearStr = (info.year % 100).format("%02d");
            dc.drawText(xM2_Right, headerY, _fontAZ, yearStr, Graphics.TEXT_JUSTIFY_RIGHT);
        }
    }

    // ============================================
    // drawTimeDigits - HH:MM Display
    // ============================================
    private function drawTimeDigits(dc as Dc, startX as Number, y as Number, hStr as String, mStr as String, 
                                     font, visualWH as Number, visualWC as Number, gap as Number, size as Symbol) as Void {
        var inactiveColor = Core.Colors.INACTIVE;
        var currentX = startX;
        
        // Draw Hours
        drawDigitBlock(dc, currentX, y, hStr, font, inactiveColor, _dotMatrix._color, size);
        currentX += visualWH + gap;
        
        // Draw Colon
        drawDigitBlock(dc, currentX, y, ":", font, inactiveColor, _dotMatrix._color, size);
        currentX += visualWC + gap;
        
        // Draw Minutes
        drawDigitBlock(dc, currentX, y, mStr, font, inactiveColor, _dotMatrix._color, size);
    }

    // Helper to draw a string of digits with background
    function drawDigitBlock(dc as Dc, x as Number, y as Number, text as String, font, bgColor as Number, fgColor as Number, size as Symbol) as Void {
        var chars = text.toCharArray();
        var currentX = x;
        
        // Determine Background Char
        var isColon = text.equals(":");
        
        for (var i = 0; i < chars.size(); i++) {
            var charStr = chars[i].toString();
            
            // 1. Draw Modular Digit (Background + Foreground)
            // Use modular rendering for XL/Small digits (excluding colon)
            // Note: colon passed to this function usually triggers isColon=true for the whole block
            if ((size == :xl || size == :small) && !isColon && _dotDigit != null) {
                // We use the generic drawModularDigit which calls _dotDigit.draw
                // Note: drawModularDigit expects 'size' to lookup font, but here we have 'font' derived from helper?
                // Actually drawDigitBlock is called with 'font' resolved.
                // But drawModularDigit resolves font again.
                // For consistency/performance reuse, we can call _dotDigit directly here since we have the font.
               var flags = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
               _dotDigit.draw(dc, currentX, y, charStr, font, fgColor, bgColor, flags);
            } else {
                // 2. Standard Draw (Foreground Only) for other cases
                dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
                dc.drawText(currentX, y, font, charStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
            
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
        var activeColor = _dotMatrix._color;
        var inactiveColor = Core.Colors.INACTIVE;
        
        var chars = text.toCharArray();
        var currentX = x;

        for (var i = 0; i < chars.size(); i++) {
            var charStr = chars[i].toString();
            var charWidth = dc.getTextWidthInPixels(charStr, font);
            
            var isDigit = (charStr.toNumber() != null);
            var flags = Graphics.TEXT_JUSTIFY_LEFT;

            if (isDigit && _dotDigit != null) {
                // Use modular drawing for digits
                drawModularDigit(dc, currentX, y, charStr, size, activeColor, inactiveColor, flags);
            } else {
                // Normal draw for non-digits
                dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
                dc.drawText(currentX, y, font, charStr, flags);
            }
             currentX += charWidth;
        }
    }
    
    function drawCenteredText(dc as Dc, x as Number, y as Number, text as String, size as Symbol) as Void {
        var font = getFont(size);
        var activeColor = _dotMatrix._color;
        var inactiveColor = Core.Colors.INACTIVE;
        
        var width = dc.getTextWidthInPixels(text, font);
        var startX = x - (width / 2);
        
        var chars = text.toCharArray();
        var currentX = startX;

        for (var i = 0; i < chars.size(); i++) {
            var charStr = chars[i].toString();
            var charWidth = dc.getTextWidthInPixels(charStr, font);
            
            var isDigit = (charStr.toNumber() != null);
            
            // Use LEFT | VCENTER to align each character properly on the Y-center line
            // Note: drawCenteredText usually expects 'y' to be the center.
            var flags = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

            if (isDigit && _dotDigit != null) {
                drawModularDigit(dc, currentX, y, charStr, size, activeColor, inactiveColor, flags);
            } else {
                dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
                dc.drawText(currentX, y, font, charStr, flags);
            }
             currentX += charWidth;
        }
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
        // Map iconId to cached Private Use Area glyph (0xE000 + iconId)
        var iconChar = iconCharFor(iconId);

        dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, iconChar, Graphics.TEXT_JUSTIFY_LEFT);
    }

    // Return the cached glyph string for an icon id, falling back to an
    // on-the-fly build only for ids outside the pre-built cache range.
    private function iconCharFor(iconId as Number) as String {
        if (iconId >= 0 && iconId < _iconChars.size()) {
            return _iconChars[iconId];
        }
        return (0xE000 + iconId).toChar().toString();
    }

    function drawIconWithColor(dc as Dc, x as Number, y as Number, iconId as Number, size as Symbol, color as Number) as Void {
        var font = getFont(size);
        var iconChar = iconCharFor(iconId);
        
        // Use specific color for this icon
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, iconChar, Graphics.TEXT_JUSTIFY_LEFT);
        
        // Restore default color? 
        // It's better if the next draw call sets its own color, but to be safe:
        // dc.setColor(_dotMatrix._color, Graphics.COLOR_TRANSPARENT);
    }

    function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number, size as Symbol) as Void {
        // Replicate drawDashedLine logic without DotMatrix
        var dotSize = getDotSize(size);
        var spacing = getSpacing(size);
        var activeColor = _dotMatrix._color; // Still using color from DotMatrix for now, or use set color
        
        var dashWidth = dotSize * 2;
        var gap = dotSize + spacing;
        var step = dashWidth + gap;
        var currentX = x;
        
        dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
        
        while (currentX < x + width) {
             if (_shape == 1) {
                // Square: One long rectangle
                dc.fillRectangle(currentX, y, dashWidth, dotSize);
            } else {
                // Circle: Two circles touching
                var r = dotSize / 2;
                dc.fillCircle(currentX + r, y + r, r);
                dc.fillCircle(currentX + r + dotSize, y + r, r);
            }
            currentX += step;
        }
    }

    function drawBatteryBar(dc as Dc, x as Number, y as Number, width as Number, battery as Float, size as Symbol, color as Number, alignRight as Boolean) as Void {
        // Use the new 3x2 Icon (Index 13)
        var iconId = 13;
        var font = getFont(size);
        var iconChar = iconCharFor(iconId);
        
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
                dc.setColor(Core.Colors.INACTIVE, Graphics.COLOR_TRANSPARENT);
            }
            
            // Draw the 3x2 Icon
            dc.drawText(currentX, y, font, iconChar, Graphics.TEXT_JUSTIFY_LEFT);
            
            currentX += unit;
        }
    }

    function getIconRightPadding(iconId as Number, size as Symbol) as Number {
        // Deprecated: return 0. 
        // With fonts, we rely on natural spacing or fixed gaps.
        return 0;
    }

    function getTextLeftPadding(text as String, size as Symbol) as Number {
        // Deprecated: return 0.
        return 0;
    }
}
