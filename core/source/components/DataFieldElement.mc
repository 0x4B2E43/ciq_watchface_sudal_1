import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

module Core {
    class DataFieldElement {
        private var _renderer as BaseRenderer;
        private var _dataManager as DataManager;
        private var _type as Number; // 0: Bat, 1: Steps, 2: Cal, 3: HR, 4: None
        private var _anchor as Number; // 0: Left, 1: Right
        private var _font as Symbol;
        private var _iconColor as Number = -1; // -1 means use default/foreground color
        private var _batteryDisplayMode as Number = 0; // 0: Percentage, 1: Days

        private var _lastVal as Float = -1.0; // Use Float to cover both Number and Float
        private var _lastBatteryMode as Number = -1; // Track battery mode changes
        private var _cachedStr as String = "";

        function initialize(renderer as BaseRenderer, dataManager as DataManager, type as Number, anchor as Number, font as Symbol) {
            _renderer = renderer;
            _dataManager = dataManager;
            _type = type;
            _anchor = anchor;
            _font = font;
        }

        function setType(type as Number) as Void {
            if (_type != type) {
                _type = type;
                _lastVal = -1.0; // Force refresh
                _cachedStr = "";
            }
        }
        
        function setIconColor(color as Number) as Void {
            _iconColor = color;
        }

        function setBatteryDisplayMode(mode as Number) as Void {
            _batteryDisplayMode = mode;
        }

        function getHeight() as Number {
            if (_type == 4 || _type == 6) { return 0; } // None or Altitude (Removed)
            return _renderer.getHeight(_font);
        }

        function draw(dc as Dc, x as Number, y as Number) as Void {
            if (_type == 4 || _type == 6) { return; }

            var val = 0.0;
            var str = "";
            var changed = false;

            if (_type == 0) { // Battery
                // Check if battery mode changed
                if (_batteryDisplayMode != _lastBatteryMode) {
                    _lastVal = -1.0; // Force refresh
                    _lastBatteryMode = _batteryDisplayMode;
                }
                
                if (_batteryDisplayMode == 1) { // Days mode
                    val = _dataManager.batteryInDays.toFloat();
                    if (val != _lastVal) {
                        str = _dataManager.batteryInDays.format("%d"); // Only take the number part
                        changed = true;
                    }
                } else { // Percentage mode (default)
                    val = _dataManager.battery;
                    if (val != _lastVal) {
                        str = val.format("%d");
                        changed = true;
                    }
                }
            } else if (_type == 1) { // Steps
                val = _dataManager.steps.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.steps.format("%d");
                    changed = true;
                }
            } else if (_type == 2) { // Calories
                val = _dataManager.calories.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.calories.format("%d") + "k";
                    changed = true;
                }
            } else if (_type == 3) { // Heart Rate
                val = _dataManager.heartRate.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.heartRate.format("%d");
                    changed = true;
                }
            } else if (_type == 5) { // Pressure
                if (_dataManager.pressure != null) {
                    val = _dataManager.pressure;
                    if (val != _lastVal) {
                        str = (val / 100).format("%d"); // hPa
                        changed = true;
                    }
                }
            } else if (_type == 7) { // Pulse Ox
                val = _dataManager.pulseOx.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.pulseOx.format("%d");
                    changed = true;
                }
            } else if (_type == 8) { // Body Battery
                val = _dataManager.bodyBattery.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.bodyBattery.format("%d");
                    changed = true;
                }
            } else if (_type == 9) { // VO2 Max
                val = _dataManager.vo2Max.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.vo2Max.format("%d");
                    changed = true;
                }
            } else if (_type == 10) { // HRV
                val = _dataManager.hrvStatus.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.hrvStatus.format("%d") + "ms";
                    changed = true;
                }
            } else if (_type == 11) { // Stress
                val = _dataManager.stress.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.stress.format("%d");
                    changed = true;
                }
            } else if (_type == 12) { // Floors
                val = _dataManager.floorsClimbed.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.floorsClimbed.format("%d");
                    changed = true;
                }
            }

            if (changed) {
                _cachedStr = str;
                _lastVal = val;
            }

            var iconId = _type;
            var iconWidth = _renderer.getIconWidth(iconId, _font);
            var textWidth = _renderer.getTextWidth(_cachedStr, _font);
            
            // Dynamic Gap Calculation
            // We want a consistent VISUAL gap.
            // Standard spacing between digits is _dotSize.
            // unit = _dotSize + _spacing.
            // Let's use 1 unit as the target visual gap for a tight but distinct separation.
            var unit = _renderer.getTextWidth("0", _font) / 5;
            var targetVisualGap = 2 * unit; 
            
            // 2. Get paddings
            var iconRightPadding = _renderer.getIconRightPadding(iconId, _font);
            var textLeftPadding = _renderer.getTextLeftPadding(_cachedStr, _font);
            
            // 3. Calculate physical gap
            // VisualGap = iconRightPadding + physicalGap + textLeftPadding
            // physicalGap = VisualGap - iconRightPadding - textLeftPadding
            // We allow negative physical gap (overlap of bounding boxes) to achieve tight visual spacing
            var gap = targetVisualGap - iconRightPadding - textLeftPadding;
            
            // Total width is the visual width of the combined shape plus the visual gap
            // Or simply: (iconWidth + textWidth + gap)
            // Example: Icon(7) + Gap(-2) + Text(5) = 10. 
            // Visual check: IconVisual(5) + Padding(2) + Gap(-2) + Padding(1) + TextVisual(4)
            // Wait, gap is physical. 
            // Draw X: 0. Icon ends at 7. Text starts at 7 + (-2) = 5.
            // Icon visual end: 7 - 2 = 5.
            // Text visual start: 5 + 1 = 6.
            // Visual distance: 6 - 5 = 1. 
            // Target was 2? 
            // Formula: gap = target - iconRight - textLeft
            // gap = 2 - 2 - 1 = -1.
            // Text starts at 7 + (-1) = 6.
            // Text visual start: 6 + 1 = 7.
            // Visual distance: 7 - 5 = 2. Correct.
            
            var totalWidth = iconWidth + gap + textWidth;

            var startX = x;
            if (_anchor == 1) { // Right aligned
                startX = x - totalWidth;
            } else if (_anchor == 2) { // Center aligned
                startX = x - (totalWidth / 2);
            }
            
            var iconHeight = _renderer.getIconHeight(_font);
            var textHeight = _renderer.getTextHeight(_font);
            var maxHeight = (iconHeight > textHeight) ? iconHeight : textHeight;
            
            var iconY = y + (maxHeight - iconHeight) / 2;
            var textY = y + (maxHeight - textHeight) / 2;
            
            // Always draw Icon then Text (Left Icon, Right Value)
            if (_iconColor != -1) {
                _renderer.drawIconWithColor(dc, startX, iconY, iconId, _font, _iconColor);
            } else {
                _renderer.drawIcon(dc, startX, iconY, iconId, _font);
            }
            
            // Text always uses default color (set by renderer before calling draw)
            // But wait, drawIconWithColor might change the color.
            // We should ensure text color is correct.
            // The renderer usually sets the color at the start of drawText.
            if (_type == 0 && _batteryDisplayMode == 1) {
                // Battery days mode: draw number then 'd' with Orbitron_az font
                var fontNum = _renderer.getFont(_font); // Get number font
                var fontAZ = _renderer.getFontAZ(); // Get Orbitron_az font
                _renderer.drawText(dc, startX + iconWidth + gap, textY, str, fontNum);
                var numWidth = _renderer.getTextWidth(str, fontNum);
                _renderer.drawText(dc, startX + iconWidth + gap + numWidth, textY, "d", fontAZ);
            } else {
                _renderer.drawText(dc, startX + iconWidth + gap, textY, _cachedStr, _font);
            }
        }
    }
}
