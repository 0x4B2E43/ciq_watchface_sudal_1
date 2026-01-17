import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class DotMatrix {

    // Patterns loaded from JSON
    static var _digits as Array<Array<Array<Number>>>?;
    static var _digitsSmall as Array<Array<Array<Number>>>?;
    static var _letters as Dictionary?;
    static var _lettersSmall as Dictionary?;
    static var _colon as Array<Array<Number>>?;
    static var _colonSmall as Array<Array<Number>>?;
    static var _icons as Array<Array<Array<Number>>>?;

    var _dotSize as Number = 6;
    var _spacing as Number = 2;
    var _color as Number = Graphics.COLOR_GREEN;
    var _shape as Number = 0; // 0: Circle, 1: Square
    // var _isSmallFont as Boolean = false; // Removed: Unified 7x7 scheme

    // Cache: { color => { sizeKey => { charKey => BufferedBitmap } } }
    // sizeKey = (dotSize << 8) | spacing
    // charKey = Number (0-9) or Char ('A')
    private var _cache as Dictionary<Number, Dictionary<Number, Dictionary<Number, BufferedBitmap>>> = {};

    function initialize(dotSize as Number, spacing as Number, color as Number) {
        _dotSize = dotSize;
        _spacing = spacing;
        _color = color;
        _cache = {};
        
        if (_digits == null) {
            loadPatterns();
        }
    }
    
    private function loadPatterns() as Void {
        var json = WatchUi.loadResource(Rez.JsonData.DotMatrixPatterns) as Dictionary;
        _digits = json["digits"] as Array<Array<Array<Number>>>;
        _digitsSmall = json["digitsSmall"] as Array<Array<Array<Number>>>;
        _letters = json["letters"] as Dictionary;
        _lettersSmall = json["lettersSmall"] as Dictionary;
        _colon = json["colon"] as Array<Array<Number>>;
        _colonSmall = json["colonSmall"] as Array<Array<Number>>;
        _icons = json["icons"] as Array<Array<Array<Number>>>;
    }

    function setColor(color as Number) as Void {
        if (_color != color) {
            _color = color;
            // Cache is now color-aware, so we don't need to clear it
        }
    }

    function setSize(dotSize as Number, spacing as Number) as Void {
        _dotSize = dotSize;
        _spacing = spacing;
    }

    // function setSmallFont(isSmall as Boolean) as Void {
    //     _isSmallFont = isSmall;
    // }

    function setShape(shape as Number) as Void {
        if (_shape != shape) {
            _shape = shape;
            _cache = {}; // Clear cache on shape change
        }
    }

    // Helper to get or create a cached bitmap for a character/digit
    // key: The character (Char) or digit (Number) to draw
    // isDigit: true if 'key' is an index into PATTERNS, false if 'key' is a key in LETTERS
    private function getCachedBitmap(key as Number or Char, isDigit as Boolean) as BufferedBitmap? {
        var sizeKey = (_dotSize << 8) | _spacing;
        // if (_isSmallFont) {
        //     sizeKey = sizeKey | 0x10000;
        // }
        
        var colorCache = _cache[_color];
        if (colorCache == null) {
            colorCache = {};
            _cache[_color] = colorCache;
        }

        var sizeCache = colorCache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            colorCache[sizeKey] = sizeCache;
        }

        // Cast key to Number for dictionary key consistency
        var dictKey = key;
        if (key instanceof Char) {
            dictKey = key.toNumber();
        }

        var bitmap = sizeCache[dictKey];
        if (bitmap != null) {
            return bitmap;
        }

        // Cache miss: Create bitmap
        var pattern = null;
        if (isDigit) {
            if (key instanceof Number && key >= 0 && key <= 9) {
                var digits = _digits;
                if (digits != null) {
                    pattern = digits[key];
                }
            }
        } else {
            // Handle Char
            var letters = _letters;
            if (letters != null) {
                var keyStr = key.toString();
                if (letters.hasKey(keyStr)) {
                    pattern = letters[keyStr] as Array<Array<Number>>;
                }
            }
        }

        if (pattern == null) { return null; }

        var rows = pattern.size();
        var cols = (pattern[0] as Array<Number>).size();
        var width = cols * (_dotSize + _spacing);
        var height = rows * (_dotSize + _spacing);

        // Create BufferedBitmap
        // Note: In CIQ 4.0+, createBufferedBitmap is preferred. 
        // For compatibility with older devices, we might use 'new BufferedBitmap'.
        // Since minApi is 5.2.0, we use createBufferedBitmap or new BufferedBitmap with options.
        var bbOptions = {
            :width => width,
            :height => height
        };

        if (Graphics has :createBufferedBitmap) {
            bitmap = Graphics.createBufferedBitmap(bbOptions).get();
        } else {
            bitmap = new Graphics.BufferedBitmap(bbOptions);
        }

        var dc = bitmap.getDc();
        // Clear to transparent (index 0)
        dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
        dc.clear();
        
        // Draw dots
        dc.setColor(_color, Graphics.COLOR_TRANSPARENT);
        for (var r = 0; r < rows; r++) {
            var row = pattern[r] as Array<Number>;
            for (var c = 0; c < cols; c++) {
                if (row[c] == 1) {
                    if (_shape == 1) {
                        dc.fillRectangle(
                            c * (_dotSize + _spacing),
                            r * (_dotSize + _spacing),
                            _dotSize,
                            _dotSize
                        );
                    } else {
                        dc.fillCircle(
                            c * (_dotSize + _spacing) + _dotSize / 2,
                            r * (_dotSize + _spacing) + _dotSize / 2,
                            _dotSize / 2
                        );
                    }
                }
            }
        }

        sizeCache[dictKey] = bitmap;
        return bitmap;
    }

    // Draw a single digit at (x, y)
    // Returns the width of the drawn digit
    function drawDigit(dc as Dc, x as Number, y as Number, digit as Number) as Number {
        if (digit < 0 || digit > 9) { return 0; }
        
        var bitmap = getCachedBitmap(digit, true);
        if (bitmap != null) {
            dc.drawBitmap(x, y, bitmap);
        }
        
        var cols = 5;
        if (digit == 1) { cols = 3; }
        return cols * (_dotSize + _spacing);
    }

    function drawIcon(dc as Dc, x as Number, y as Number, iconId as Number) as Number {
        var icons = _icons;
        if (icons == null || iconId < 0 || iconId >= icons.size()) { return 0; }
        
        var sizeKey = (_dotSize << 8) | _spacing;
        // if (_isSmallFont) { sizeKey = sizeKey | 0x10000; } // Removed
        var dictKey = 1000 + iconId;

        var colorCache = _cache[_color];
        if (colorCache == null) {
            colorCache = {};
            _cache[_color] = colorCache;
        }

        var sizeCache = colorCache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            colorCache[sizeKey] = sizeCache;
        }

        var bitmap = sizeCache[dictKey];
        if (bitmap == null) {
            var pattern = icons[iconId];
            var rows = pattern.size();
            var cols = pattern[0].size();
            var width = cols * (_dotSize + _spacing);
            var height = rows * (_dotSize + _spacing);

            var bbOptions = {
                :width => width,
                :height => height
            };

            if (Graphics has :createBufferedBitmap) {
                bitmap = Graphics.createBufferedBitmap(bbOptions).get();
            } else {
                bitmap = new Graphics.BufferedBitmap(bbOptions);
            }

            var bdc = bitmap.getDc();
            bdc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
            bdc.clear();
            bdc.setColor(_color, Graphics.COLOR_TRANSPARENT);

            for (var r = 0; r < rows; r++) {
                for (var c = 0; c < cols; c++) {
                    if (pattern[r][c] == 1) {
                        if (_shape == 1) {
                            bdc.fillRectangle(
                                c * (_dotSize + _spacing),
                                r * (_dotSize + _spacing),
                                _dotSize,
                                _dotSize
                            );
                        } else {
                            bdc.fillCircle(
                                c * (_dotSize + _spacing) + _dotSize / 2,
                                r * (_dotSize + _spacing) + _dotSize / 2,
                                _dotSize / 2
                            );
                        }
                    }
                }
            }
            sizeCache[dictKey] = bitmap;
        }

        if (bitmap != null) {
            dc.drawBitmap(x, y, bitmap);
        }
        
        var cols = 7;
        return cols * (_dotSize + _spacing);
    }

    function getIconWidth(iconId as Number) as Number {
        if (_icons != null && iconId >= 0 && iconId < _icons.size()) {
            var cols = _icons[iconId][0].size();
            return cols * (_dotSize + _spacing);
        }
        var cols = 7;
        return cols * (_dotSize + _spacing);
    }

    function drawColon(dc as Dc, x as Number, y as Number) as Number {
        // Colon is special, maybe cache it as key -1 or similar?
        // Or just draw it manually since it's simple. 
        // For consistency, let's cache it as key 999 (arbitrary)
        var sizeKey = (_dotSize << 8) | _spacing;
        var dictKey = 999;
        
        var colorCache = _cache[_color];
        if (colorCache == null) {
            colorCache = {};
            _cache[_color] = colorCache;
        }

        var sizeCache = colorCache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            colorCache[sizeKey] = sizeCache;
        }
        
        var bitmap = sizeCache[dictKey];
        if (bitmap == null) {
            // Create Colon Bitmap
            var pattern = _colon;
            if (pattern == null) { return 0; }
            var rows = pattern.size();
            var width = 2 * (_dotSize + _spacing); // Colon width
            var height = rows * (_dotSize + _spacing);
            
             var bbOptions = {
                :width => width,
                :height => height
            };
            
            if (Graphics has :createBufferedBitmap) {
                bitmap = Graphics.createBufferedBitmap(bbOptions).get();
            } else {
                bitmap = new Graphics.BufferedBitmap(bbOptions);
            }
            
            var bdc = bitmap.getDc();
            bdc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
            bdc.clear();
            bdc.setColor(_color, Graphics.COLOR_TRANSPARENT);
            
            for (var r = 0; r < rows; r++) {
                if (pattern[r][0] == 1) {
                     if (_shape == 1) {
                        bdc.fillRectangle(
                            (_dotSize + _spacing) / 2 - _dotSize / 2, 
                            r * (_dotSize + _spacing),
                            _dotSize,
                            _dotSize
                        );
                     } else {
                        bdc.fillCircle(
                            (_dotSize + _spacing) / 2, 
                            r * (_dotSize + _spacing) + _dotSize / 2,
                            _dotSize / 2
                        );
                     }
                }
            }
            sizeCache[dictKey] = bitmap;
        }
        
        dc.drawBitmap(x, y, bitmap);
        return 2 * (_dotSize + _spacing); 
    }

    // Calculate width of time string "HH:MM"
    function getTimeWidth(hours as Number, minutes as Number) as Number {
        var h1 = hours / 10;
        var h2 = hours % 10;
        var m1 = minutes / 10;
        var m2 = minutes % 10;

        var unit = _dotSize + _spacing;
        var digitPadding = _dotSize * 2; 
        var colonWidth = 1 * unit;

        var wH1 = 0;
        var wH2 = 0;
        var wM1 = 0;
        var wM2 = 0;

        // Normal font: 5 wide, except 1 is 3 wide
        wH1 = (h1 == 1) ? 3 * unit : 5 * unit;
        wH2 = (h2 == 1) ? 3 * unit : 5 * unit;
        wM1 = (m1 == 1) ? 3 * unit : 5 * unit;
        wM2 = (m2 == 1) ? 3 * unit : 5 * unit;
        
        var totalWidth = 0;
        totalWidth += wH1 + digitPadding;
        totalWidth += wH2 + digitPadding;
        totalWidth += colonWidth + digitPadding; // Colon + Padding
        totalWidth += wM1 + digitPadding;
        totalWidth += wM2;
        
        return totalWidth;
    }

    // Draw time string "HH:MM"
    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number) as Void {
        var h1 = hours / 10;
        var h2 = hours % 10;
        var m1 = minutes / 10;
        var m2 = minutes % 10;

        var unit = _dotSize + _spacing;
        var digitPadding = _dotSize * 2; 
        var colonWidth = 1 * unit;

        // Determine widths for each digit
        var wH1 = 0;
        var wH2 = 0;
        var wM1 = 0;
        var offsetH1 = 0;
        var offsetH2 = 0;
        var offsetM1 = 0;
        var offsetM2 = 0;

        wH1 = (h1 == 1) ? 3 * unit : 5 * unit;
        wH2 = (h2 == 1) ? 3 * unit : 5 * unit;
        wM1 = (m1 == 1) ? 3 * unit : 5 * unit;
        
        offsetH1 = (h1 == 1) ? -1 * unit : 0;
        offsetH2 = (h2 == 1) ? -1 * unit : 0;
        offsetM1 = (m1 == 1) ? -1 * unit : 0;
        offsetM2 = (m2 == 1) ? -1 * unit : 0;
        
        var totalWidth = getTimeWidth(hours, minutes);
        var rows = 7;
        
        // Adjust startX to center
        var startX = x - (totalWidth / 2);
        var startY = y - ((rows * unit) / 2) + (_spacing / 2);

        var currentX = startX;

        // Draw H1
        drawDigit(dc, currentX + offsetH1, startY, h1);
        currentX += wH1 + digitPadding;

        // Draw H2
        drawDigit(dc, currentX + offsetH2, startY, h2);
        currentX += wH2 + digitPadding;

        // Draw Colon
        drawColon(dc, currentX, startY);
        currentX += colonWidth + digitPadding;

        // Draw M1
        drawDigit(dc, currentX + offsetM1, startY, m1);
        currentX += wM1 + digitPadding;

        // Draw M2
        drawDigit(dc, currentX + offsetM2, startY, m2);
    }

    // Helper to get width of text string
    function getTextWidth(text as String) as Number {
        var chars = text.toCharArray();
        var width = 0;
        var unit = _dotSize + _spacing;
        var padding = _dotSize;
        var charWidth = 5 * unit;
        
        for (var i = 0; i < chars.size(); i++) {
            var char = chars[i];
            if (char == ' ') {
                width += 3 * unit;
            } else if (char == 'k') { // Special handling for 'k'
                width += 4 * unit; // 'k' is 4 dots wide
            } else if (char == '1') {
                width += 3 * unit; // '1' is 3 dots wide
            } else {
                width += charWidth;
            }
            if (i < chars.size() - 1) {
                width += padding;
            }
        }
        return width;
    }

    // Helper to draw text at specific location (left aligned)
    function drawTextAt(dc as Dc, x as Number, y as Number, text as String) as Void {
        var chars = text.toCharArray();
        var currentX = x;
        var unit = _dotSize + _spacing;
        var padding = _dotSize;
        var charWidth = 5 * unit;

        for (var i = 0; i < chars.size(); i++) {
            var char = chars[i];
            var currentWidth = charWidth;

            if (char == ' ') {
                currentX += 3 * unit + padding;
                continue;
            } else if (char == 'k') {
                currentWidth = 4 * unit; // 'k' is 4 dots wide
            } else if (char == '1') {
                currentWidth = 3 * unit; // '1' is 3 dots wide
            }

            var hasChar = false;
            var charStr = char.toString();
            hasChar = _letters.hasKey(charStr);

            if (hasChar) {
                drawChar(dc, currentX, y, char);
            } else {
                var s = char.toString();
                if (s.toNumber() != null) {
                        drawDigit(dc, currentX, y, s.toNumber());
                }
            }
            currentX += currentWidth + padding;
        }
    }

    function drawCenteredText(dc as Dc, x as Number, y as Number, text as String) as Void {
        var width = getTextWidth(text);
        var rows = 7;
        var startX = x - (width / 2);
        var startY = y - ((rows * (_dotSize + _spacing)) / 2) + (_spacing / 2);
        drawTextAt(dc, startX, startY, text);
    }

    function drawChar(dc as Dc, x as Number, y as Number, char as Char) as Void {
        var bitmap = getCachedBitmap(char, false);
        if (bitmap != null) {
            dc.drawBitmap(x, y, bitmap);
        }
    }

    function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number) as Void {
        var currentX = x;
        
        // Cache the "Double Dot" Dash
        // Use a special key for dash, e.g. 997 (Double Dot)
        var sizeKey = (_dotSize << 8) | _spacing;
        var dictKey = 997;
        
        var colorCache = _cache[_color];
        if (colorCache == null) {
            colorCache = {};
            _cache[_color] = colorCache;
        }

        var sizeCache = colorCache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            colorCache[sizeKey] = sizeCache;
        }
        
        var bitmap = sizeCache[dictKey];
        if (bitmap == null) {
            // Create Dash Bitmap (2 dots wide)
            var bWidth = _dotSize * 2;
            var bHeight = _dotSize;
            
            var bbOptions = {
                :width => bWidth,
                :height => bHeight
            };
            
            if (Graphics has :createBufferedBitmap) {
                bitmap = Graphics.createBufferedBitmap(bbOptions).get();
            } else {
                bitmap = new Graphics.BufferedBitmap(bbOptions);
            }
            
            var bdc = bitmap.getDc();
            bdc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
            bdc.clear();
            bdc.setColor(_color, Graphics.COLOR_TRANSPARENT);
            
            if (_shape == 1) {
                // Square: One long rectangle
                bdc.fillRectangle(0, 0, bWidth, bHeight);
            } else {
                // Circle: Two circles touching
                var r = _dotSize / 2;
                bdc.fillCircle(r, r, r);
                bdc.fillCircle(r + _dotSize, r, r);
            }
            sizeCache[dictKey] = bitmap;
        }
        
        // Draw the double-dot dashes
        // Dash Width = 2 * dotSize
        // Gap = dotSize + spacing
        var dashWidth = _dotSize * 2;
        var gap = _dotSize + _spacing;
        var step = dashWidth + gap;
        
        while (currentX < x + width) {
            dc.drawBitmap(currentX, y, bitmap);
            currentX += step;
        }
    }

    // --- Padding Calculation Helpers ---

    function getIconRightPadding(iconId as Number) as Number {
        var icons = _icons;
        if (icons == null || iconId < 0 || iconId >= icons.size()) { return 0; }
        
        var pattern = icons[iconId];
        var rows = pattern.size();
        var cols = pattern[0].size();
        var unit = _dotSize + _spacing;
        
        for (var c = cols - 1; c >= 0; c--) {
            for (var r = 0; r < rows; r++) {
                if (pattern[r][c] == 1) {
                    // Found the right-most pixel
                    // Padding is the number of empty columns to the right
                    return (cols - 1 - c) * unit;
                }
            }
        }
        return cols * unit; // Empty icon
    }

    function getTextLeftPadding(text as String) as Number {
        if (text.length() == 0) { return 0; }
        
        var char = text.toCharArray()[0];
        var unit = _dotSize + _spacing;

        var pattern = null;
        
        // Check if digit
        var s = char.toString();
        if (s.toNumber() != null) {
            var digit = s.toNumber();
            if (_digits != null && digit >= 0 && digit <= 9) {
                pattern = _digits[digit];
            }
        } else {
            // Check letters
            if (_letters != null && _letters.hasKey(s)) {
                pattern = _letters[s];
            }
        }
        
        if (pattern == null) { return 0; }
        
        var rows = pattern.size();
        var cols = (pattern as Array<Array<Number>>)[0].size();
        
        for (var c = 0; c < cols; c++) {
            for (var r = 0; r < rows; r++) {
                if ((pattern as Array<Array<Number>>)[r][c] == 1) {
                    // Found the left-most pixel
                    return c * unit;
                }
            }
        }
        return cols * unit;
    }

    // Draw a digit grid with background dots (inactive) and foreground dots (active)
    function drawDigitWithBackground(dc as Dc, x as Number, y as Number, grid as Array<Array<Number>>, dotSize as Number, dotSpacing as Number, activeColor as Number, inactiveColor as Number, shape as Number) as Void {
        var rows = grid.size();
        var cols = grid[0].size();
        var unit = dotSize + dotSpacing;
        // Draw background dots (inactive)
        for (var r = 0; r < rows; r++) {
            for (var c = 0; c < cols; c++) {
                var x0 = x + c * unit;
                var y0 = y + r * unit;
                if (shape == 1) {
                    dc.setColor(inactiveColor, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(x0, y0, dotSize, dotSize);
                } else {
                    dc.setColor(inactiveColor, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(x0 + dotSize/2, y0 + dotSize/2, dotSize/2);
                }
            }
        }
        // Draw foreground dots (active)
        for (var r = 0; r < rows; r++) {
            for (var c = 0; c < cols; c++) {
                if (grid[r][c] == 1) {
                    var x0 = x + c * unit;
                    var y0 = y + r * unit;
                    if (shape == 1) {
                        dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
                        dc.fillRectangle(x0, y0, dotSize, dotSize);
                    } else {
                        dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
                        dc.fillCircle(x0 + dotSize/2, y0 + dotSize/2, dotSize/2);
                    }
                }
            }
        }
    }
}
