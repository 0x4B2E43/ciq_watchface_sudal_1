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

    function initialize(dotSize as Number, spacing as Number, color as Number) {
        _dotSize = dotSize;
        _spacing = spacing;
        _color = color;
    }

    function setColor(color as Number) as Void {
        _color = color;
    }

    function setSize(dotSize as Number, spacing as Number) as Void {
        _dotSize = dotSize;
        _spacing = spacing;
    }

    function setShape(shape as Number) as Void {
        _shape = shape;
    }

    // Draw a single digit at (x, y)
    // Returns the width of the drawn digit
    function drawDigit(dc as Dc, x as Number, y as Number, digit as Number) as Number {
        if (digit < 0 || digit > 9) { return 0; }
        
        var pattern = PATTERNS[digit];
        var rows = 7;
        var cols = 5;

        dc.setColor(_color, Graphics.COLOR_TRANSPARENT);

        for (var r = 0; r < rows; r++) {
            for (var c = 0; c < cols; c++) {
                if (pattern[r][c] == 1) {
                    if (_shape == 1) {
                        // Square
                        dc.fillRectangle(
                            x + c * (_dotSize + _spacing),
                            y + r * (_dotSize + _spacing),
                            _dotSize,
                            _dotSize
                        );
                    } else {
                        // Circle (Default)
                        dc.fillCircle(
                            x + c * (_dotSize + _spacing) + _dotSize / 2,
                            y + r * (_dotSize + _spacing) + _dotSize / 2,
                            _dotSize / 2
                        );
                    }
                }
            }
        }
        return cols * (_dotSize + _spacing);
    }

    function drawColon(dc as Dc, x as Number, y as Number) as Number {
        var rows = 7;
        dc.setColor(_color, Graphics.COLOR_TRANSPARENT);
        for (var r = 0; r < rows; r++) {
            if (COLON_PATTERN[r][0] == 1) {
                 if (_shape == 1) {
                    // Square
                    dc.fillRectangle(
                        x + (_dotSize + _spacing) / 2 - _dotSize / 2, // Center horizontally
                        y + r * (_dotSize + _spacing),
                        _dotSize,
                        _dotSize
                    );
                 } else {
                    // Circle
                    dc.fillCircle(
                        x + (_dotSize + _spacing) / 2, // Center horizontally in the column
                        y + r * (_dotSize + _spacing) + _dotSize / 2,
                        _dotSize / 2
                    );
                 }
            }
        }
        return 2 * (_dotSize + _spacing); // Width of colon space
    }

    // Draw time string "HH:MM" with optional suffix
    function drawTime(dc as Dc, x as Number, y as Number, hours as Number, minutes as Number, suffix as String?) as Void {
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
        
        // Calculate actual width based on whether leading zero is shown
        var totalWidth = 0;
        totalWidth += wH1 + digitPadding;
        totalWidth += wH2 + digitPadding; // H2
        totalWidth += colonWidth; // Colon
        totalWidth += wM1 + digitPadding; // M1
        totalWidth += wM2;                // M2 (No padding after last digit)
        
        if (suffix != null) {
            totalWidth += digitPadding + getTextWidth(suffix);
        }
        
        // Adjust startX to center, with a slight manual offset to the left as requested
        var startX = x - (totalWidth / 2) - _dotSize;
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
        
        // Draw Suffix
        if (suffix != null) {
            currentX += digitPadding;
            drawTextAt(dc, currentX, startY, suffix);
        }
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
        var pattern = LETTERS[char];
        if (pattern == null) { return; }
        
        var rows = 7;
        var cols = 5;
        var unit = _dotSize + _spacing;

        dc.setColor(_color, Graphics.COLOR_TRANSPARENT);

        for (var r = 0; r < rows; r++) {
            for (var c = 0; c < cols; c++) {
                if (pattern[r][c] == 1) {
                    if (_shape == 1) {
                        dc.fillRectangle(x + c * unit, y + r * unit, _dotSize, _dotSize);
                    } else {
                        dc.fillCircle(x + c * unit + _dotSize / 2, y + r * unit + _dotSize / 2, _dotSize / 2);
                    }
                }
            }
        }
    }

    function drawDashedLine(dc as Dc, x as Number, y as Number, width as Number) as Void {
        var unit = _dotSize + _spacing;
        var dashWidth = unit; // 1 dot wide dashes
        var gap = unit;
        var currentX = x;
        
        dc.setColor(_color, Graphics.COLOR_TRANSPARENT);
        
        while (currentX < x + width) {
            if (_shape == 1) {
                dc.fillRectangle(currentX, y, _dotSize, _dotSize);
            } else {
                dc.fillCircle(currentX + _dotSize/2, y + _dotSize/2, _dotSize/2);
            }
            currentX += dashWidth + gap;
        }
    }
}
