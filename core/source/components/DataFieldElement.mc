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

        private var _lastVal as Float = -1.0; // Use Float to cover both Number and Float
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

        function getHeight() as Number {
            if (_type == 4) { return 0; } // None
            return _renderer.getHeight(_font);
        }

        function draw(dc as Dc, x as Number, y as Number) as Void {
            if (_type == 4) { return; }

            var val = 0.0;
            var str = "";
            var changed = false;

            if (_type == 0) { // Battery
                val = _dataManager.battery;
                if (val != _lastVal) {
                    str = val.format("%d");
                    changed = true;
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
            } else if (_type == 6) { // Altitude
                val = _dataManager.altitude;
                if (val != _lastVal) {
                    str = val.format("%d");
                    changed = true;
                }
            } else if (_type == 7) { // Pulse Ox
                val = _dataManager.pulseOx.toFloat();
                if (val != _lastVal) {
                    str = _dataManager.pulseOx.format("%d") + "%";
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
            var iconWidth = _renderer.getIconWidth(_font);
            var textWidth = _renderer.getTextWidth(_cachedStr, _font);
            var gap = 6; // Spacing between icon and text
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
            _renderer.drawIcon(dc, startX, iconY, iconId, _font);
            _renderer.drawText(dc, startX + iconWidth + gap, textY, _cachedStr, _font);
        }
    }
}
