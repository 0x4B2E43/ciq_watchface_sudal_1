import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class DotMatrix {

    // 5x7 Dot Matrix Patterns (0-9)
    // Each number is an array of 7 rows.
    // 1 = Dot, 0 = Empty
    // We use simple arrays for readability, though bitmasks would be more memory efficient.
    // Given the small size (10 numbers), arrays are fine and easier to edit.
    static const PATTERNS = [
        // 0
        [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,1,1],
            [1,0,1,0,1],
            [1,1,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        // 1
        [
            [0,0,1,0,0],
            [0,1,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,1,1,1,0]
        ],
        // 2
        [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,0,0,0,1],
            [0,0,0,1,0],
            [0,0,1,0,0],
            [0,1,0,0,0],
            [1,1,1,1,1]
        ],
        // 3
        [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,0,0,0,1],
            [0,0,1,1,0],
            [0,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        // 4
        [
            [0,0,0,1,0],
            [0,0,1,1,0],
            [0,1,0,1,0],
            [1,0,0,1,0],
            [1,1,1,1,1],
            [0,0,0,1,0],
            [0,0,0,1,0]
        ],
        // 5
        [
            [1,1,1,1,1],
            [1,0,0,0,0],
            [1,1,1,1,0],
            [0,0,0,0,1],
            [0,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        // 6
        [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,0],
            [1,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        // 7
        [
            [1,1,1,1,1],
            [0,0,0,0,1],
            [0,0,0,1,0],
            [0,0,1,0,0],
            [0,1,0,0,0],
            [0,1,0,0,0],
            [0,1,0,0,0]
        ],
        // 8
        [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        // 9
        [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,1],
            [0,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ]
    ];

    static const COLON_PATTERN = [
        [0], [1], [0], [0], [0], [1], [0] // Simple 2 dots
    ];

    // Dictionary of 5x7 patterns for A-Z and %
    static const LETTERS = {
        'A' => [[0,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1]],
        'B' => [[1,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,0]],
        'C' => [[0,1,1,1,0],[1,0,0,0,1],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,1],[0,1,1,1,0]],
        'D' => [[1,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,0]],
        'E' => [[1,1,1,1,1],[1,0,0,0,0],[1,0,0,0,0],[1,1,1,1,0],[1,0,0,0,0],[1,0,0,0,0],[1,1,1,1,1]],
        'F' => [[1,1,1,1,1],[1,0,0,0,0],[1,0,0,0,0],[1,1,1,1,0],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0]],
        'G' => [[0,1,1,1,0],[1,0,0,0,1],[1,0,0,0,0],[1,0,1,1,1],[1,0,0,0,1],[1,0,0,0,1],[0,1,1,1,0]],
        'H' => [[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1]],
        'I' => [[0,1,1,1,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,1,1,1,0]],
        'J' => [[0,0,0,0,1],[0,0,0,0,1],[0,0,0,0,1],[0,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[0,1,1,1,0]],
        'K' => [[1,0,0,0,1],[1,0,0,1,0],[1,0,1,0,0],[1,1,0,0,0],[1,0,1,0,0],[1,0,0,1,0],[1,0,0,0,1]],
        'L' => [[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0],[1,1,1,1,1]],
        'M' => [[1,0,0,0,1],[1,1,0,1,1],[1,0,1,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1]],
        'N' => [[1,0,0,0,1],[1,1,0,0,1],[1,0,1,0,1],[1,0,0,1,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1]],
        'O' => [[0,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[0,1,1,1,0]],
        'P' => [[1,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,0],[1,0,0,0,0],[1,0,0,0,0],[1,0,0,0,0]],
        'Q' => [[0,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,1,0,1],[1,0,0,1,0],[0,1,1,0,1]],
        'R' => [[1,1,1,1,0],[1,0,0,0,1],[1,0,0,0,1],[1,1,1,1,0],[1,0,1,0,0],[1,0,0,1,0],[1,0,0,0,1]],
        'S' => [[0,1,1,1,0],[1,0,0,0,1],[1,0,0,0,0],[0,1,1,1,0],[0,0,0,0,1],[1,0,0,0,1],[0,1,1,1,0]],
        'T' => [[1,1,1,1,1],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0]],
        'U' => [[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[0,1,1,1,0]],
        'V' => [[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[0,1,0,1,0],[0,0,1,0,0]],
        'W' => [[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,0,0,1],[1,0,1,0,1],[1,1,0,1,1],[1,0,0,0,1]],
        'X' => [[1,0,0,0,1],[1,0,0,0,1],[0,1,0,1,0],[0,0,1,0,0],[0,1,0,1,0],[1,0,0,0,1],[1,0,0,0,1]],
        'Y' => [[1,0,0,0,1],[1,0,0,0,1],[0,1,0,1,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0],[0,0,1,0,0]],
        'Z' => [[1,1,1,1,1],[0,0,0,0,1],[0,0,0,1,0],[0,0,1,0,0],[0,1,0,0,0],[1,0,0,0,0],[1,1,1,1,1]],
        '%' => [[1,1,0,0,1],[0,0,0,1,0],[0,0,1,0,0],[0,1,0,0,0],[1,0,0,1,1],[0,0,0,0,0],[0,0,0,0,0]]
    };

    var _dotSize as Number = 6;
    var _spacing as Number = 2;
    var _color as Number = Graphics.COLOR_GREEN;
    var _shape as Number = 0; // 0: Circle, 1: Square

    // Cache: { sizeKey => { charKey => BufferedBitmap } }
    // sizeKey = (dotSize << 8) | spacing
    // charKey = Number (0-9) or Char ('A')
    private var _cache as Dictionary<Number, Dictionary<Number, BufferedBitmap>> = {};

    function initialize(dotSize as Number, spacing as Number, color as Number) {
        _dotSize = dotSize;
        _spacing = spacing;
        _color = color;
        _cache = {};
    }

    function setColor(color as Number) as Void {
        if (_color != color) {
            _color = color;
            _cache = {}; // Clear cache on color change
        }
    }

    function setSize(dotSize as Number, spacing as Number) as Void {
        _dotSize = dotSize;
        _spacing = spacing;
    }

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
        
        var sizeCache = _cache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            _cache[sizeKey] = sizeCache;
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
                pattern = PATTERNS[key];
            }
        } else {
            // Handle Char
            if (LETTERS.hasKey(key)) {
                pattern = LETTERS[key];
            }
        }

        if (pattern == null) { return null; }

        var rows = 7;
        var cols = 5;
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
            for (var c = 0; c < cols; c++) {
                if (pattern[r][c] == 1) {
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
        
        return 5 * (_dotSize + _spacing);
    }

    function drawColon(dc as Dc, x as Number, y as Number) as Number {
        // Colon is special, maybe cache it as key -1 or similar?
        // Or just draw it manually since it's simple. 
        // For consistency, let's cache it as key 999 (arbitrary)
        var sizeKey = (_dotSize << 8) | _spacing;
        var dictKey = 999;
        
        var sizeCache = _cache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            _cache[sizeKey] = sizeCache;
        }
        
        var bitmap = sizeCache[dictKey];
        if (bitmap == null) {
            // Create Colon Bitmap
            var rows = 7;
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
                if (COLON_PATTERN[r][0] == 1) {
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

        var wH1 = (h1 == 1) ? 3 * unit : 5 * unit;
        var wH2 = (h2 == 1) ? 3 * unit : 5 * unit;
        var wM1 = (m1 == 1) ? 3 * unit : 5 * unit;
        var wM2 = (m2 == 1) ? 3 * unit : 5 * unit;
        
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

        // Determine widths for each digit (handle '1' being narrower)
        var wH1 = (h1 == 1) ? 3 * unit : 5 * unit;
        var wH2 = (h2 == 1) ? 3 * unit : 5 * unit;
        var wM1 = (m1 == 1) ? 3 * unit : 5 * unit;
        var wM2 = (m2 == 1) ? 3 * unit : 5 * unit;
        
        var totalWidth = getTimeWidth(hours, minutes);
        
        // Adjust startX to center
        var startX = x - (totalWidth / 2);
        var startY = y - ((7 * unit) / 2) + (_spacing / 2);

        var currentX = startX;

        // Draw H1
        var offset = (h1 == 1) ? -1 * unit : 0;
        drawDigit(dc, currentX + offset, startY, h1);
        currentX += wH1 + digitPadding;

        // Draw H2
        var offsetH2 = (h2 == 1) ? -1 * unit : 0;
        drawDigit(dc, currentX + offsetH2, startY, h2);
        currentX += wH2 + digitPadding;

        // Draw Colon
        drawColon(dc, currentX, startY);
        currentX += colonWidth + digitPadding;

        // Draw M1
        var offsetM1 = (m1 == 1) ? -1 * unit : 0;
        drawDigit(dc, currentX + offsetM1, startY, m1);
        currentX += wM1 + digitPadding;

        // Draw M2
        var offsetM2 = (m2 == 1) ? -1 * unit : 0;
        drawDigit(dc, currentX + offsetM2, startY, m2);
    }

    // Helper to get width of text string
    function getTextWidth(text as String) as Number {
        var chars = text.toCharArray();
        var width = 0;
        var unit = _dotSize + _spacing;
        var padding = _dotSize;
        
        for (var i = 0; i < chars.size(); i++) {
            var char = chars[i];
            if (char == ' ') {
                width += 3 * unit;
            } else {
                width += 5 * unit;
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

        for (var i = 0; i < chars.size(); i++) {
            var char = chars[i];
            if (char == ' ') {
                currentX += 3 * unit + padding;
            } else {
                if (LETTERS.hasKey(char)) {
                    drawChar(dc, currentX, y, char);
                } else {
                    var s = char.toString();
                    if (s.toNumber() != null) {
                         drawDigit(dc, currentX, y, s.toNumber());
                    }
                }
                currentX += 5 * unit + padding;
            }
        }
    }

    function drawCenteredText(dc as Dc, x as Number, y as Number, text as String) as Void {
        var width = getTextWidth(text);
        var startX = x - (width / 2);
        var startY = y - ((7 * (_dotSize + _spacing)) / 2) + (_spacing / 2);
        drawTextAt(dc, startX, startY, text);
    }

    function drawChar(dc as Dc, x as Number, y as Number, char as Char) as Void {
        var bitmap = getCachedBitmap(char, false);
        if (bitmap != null) {
            dc.drawBitmap(x, y, bitmap);
        }
    }

    function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number) as Void {
        var unit = _dotSize + _spacing;
        var dashWidth = unit; // 1 dot wide dashes
        var gap = unit;
        var currentX = x;
        
        // Cache the dash dot
        // Use a special key for dash, e.g. 998
        var sizeKey = (_dotSize << 8) | _spacing;
        var dictKey = 998;
        
        var sizeCache = _cache[sizeKey];
        if (sizeCache == null) {
            sizeCache = {};
            _cache[sizeKey] = sizeCache;
        }
        
        var bitmap = sizeCache[dictKey];
        if (bitmap == null) {
            // Create Dash Bitmap (1 dot)
            var bWidth = _dotSize;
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
                bdc.fillRectangle(0, 0, _dotSize, _dotSize);
            } else {
                bdc.fillCircle(_dotSize/2, _dotSize/2, _dotSize/2);
            }
            sizeCache[dictKey] = bitmap;
        }
        
        while (currentX < x + width) {
            dc.drawBitmap(currentX, y, bitmap);
            currentX += dashWidth + gap;
        }
    }
}
