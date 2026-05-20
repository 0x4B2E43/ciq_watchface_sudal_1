import Toybox.Graphics;
import Toybox.Math;
import Toybox.Lang;
import Core;

module Core {
    class ProgressBarElement {
        private var _renderer as BaseRenderer;
        // We use BaseRenderer in type, but likely assume ThemeRenderer features for modular text
        // Actually, BaseRenderer has drawModularDigit? No, ThemeRenderer has, BaseRenderer has abstract.
        // Good.
        
        private var _settings as SettingsManager;
        private var _dataManager as DataManager;

        // Constant label table, allocated once (avoids per-frame allocation in the draw path).
        private const LABELS = ["BATT", "STEP", "FLR", "CAL", "ACT"];

        function initialize(renderer as BaseRenderer) {
            _renderer = renderer;
            _settings = SettingsManager.getInstance();
            _dataManager = DataManager.getInstance();
        }

        function draw(dc as Dc, centerX as Number, centerY as Number) as Void {
            // Draw Ring Segment Progress Bar (Bottom)
            var radius = (dc.getWidth() / 2.0) - 15;
            var barWidth = 10;
            var trackWidth = 4;
            var startAngle = 240;
            var endAngle = 300;
            var deg2rad = Math.PI / 180.0;
            
            // Draw Background Track
            var inactiveColor = Core.Colors.TRACK;
            dc.setPenWidth(trackWidth);
            dc.setColor(inactiveColor, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(centerX, centerY, radius, Graphics.ARC_COUNTER_CLOCKWISE, startAngle, endAngle);
            
            // Track Caps
            var trackCapR = trackWidth / 2.0;
            var sRad = startAngle * deg2rad;
            var sx = centerX + radius * Math.cos(sRad);
            var sy = centerY - radius * Math.sin(sRad);
            dc.fillCircle(sx, sy, trackCapR);
            
            var eRad = endAngle * deg2rad;
            var ex = centerX + radius * Math.cos(eRad);
            var ey = centerY - radius * Math.sin(eRad);
            dc.fillCircle(ex, ey, trackCapR);
    
            // Get Progress Value
            var p = getProgressValue();
            if (p > 1.0) { p = 1.0; }
            if (p < 0.0) { p = 0.0; }
    
            var barColor = _settings.foregroundColor;
    
            // Draw Progress Arc
            if (p > 0.0) {
                var pAngleInt = Math.round(startAngle + ((endAngle - startAngle) * p)).toNumber();
                
                dc.setPenWidth(barWidth);
                dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(centerX, centerY, radius, Graphics.ARC_COUNTER_CLOCKWISE, startAngle, pAngleInt);
                
                // Start Cap
                dc.fillCircle(sx, sy, barWidth / 2.0);
                
                // End Knob
                var pRad = pAngleInt * deg2rad;
                var px = centerX + radius * Math.cos(pRad);
                var py = centerY - radius * Math.sin(pRad);
                
                // Draw Knob Style
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(px, py, 12);
                dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(px, py, 10);
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(px, py, 4);
            }
            
            // Draw Label
            drawProgressLabel(dc, centerX, centerY, radius, barWidth);
        }

        // ============================================
        // getProgressValue - Get Progress (0.0 - 1.0)
        // ============================================
        private function getProgressValue() as Float {
            var dataType = _settings.bottomBarData;

            if (dataType == BottomBarType.BATTERY) {
                return _dataManager.battery / 100.0;
            } else if (dataType == BottomBarType.STEPS) {
                if (_dataManager.stepGoal == 0) { return 0.0; }
                return _dataManager.steps.toFloat() / _dataManager.stepGoal;
            } else if (dataType == BottomBarType.FLOORS) {
                if (_dataManager.floorsClimbedGoal == 0) { return 0.0; }
                return _dataManager.floorsClimbed.toFloat() / _dataManager.floorsClimbedGoal;
            } else if (dataType == BottomBarType.CALORIES) {
                return _dataManager.calories.toFloat() / 3000.0;
            } else if (dataType == BottomBarType.ACTIVE_MINUTES) {
                 if (_dataManager.activeMinutesWeekGoal == 0) { return 0.0; }
                // Garmin intensity-minutes goal is weekly, so use the weekly total.
                return _dataManager.activeMinutesWeek.toFloat() / _dataManager.activeMinutesWeekGoal;
            }
            return 0.0;
        }

        // ============================================
        // drawProgressLabel - Label Above Progress Bar
        // ============================================
        // ============================================
        // drawProgressLabel - Label Above Progress Bar
        // ============================================
        private function drawProgressLabel(dc as Dc, centerX as Number, centerY as Number, radius as Float, barWidth as Number) as Void {
            
            var dataType = _settings.bottomBarData;
            var label = "";
            if (dataType >= 0 && dataType < LABELS.size()) {
                label = LABELS[dataType];
            }
            
            var valueStr = getProgressValueString(dataType);
            
            var displayText = label;
            if (!valueStr.equals("")) {
                displayText = label + ": " + valueStr;
            }
            
            // Use Renderer to get height (matches what drawCenteredText will use)
            var fontHeight = 20; 
            if (_renderer has :getTextHeight) {
                fontHeight = _renderer.getTextHeight(:small);
            }
            
            var barTopEdge = radius - (barWidth / 2.0);
            var ly = centerY + barTopEdge - 20 - (fontHeight / 2.0);
            
            // Draw Separator Line (10px above Label Top)
            // Label Top = ly - (fontHeight / 2)
            var lineY = ly - (fontHeight / 2.0) - 10;
            // Width: Use a reasonable fixed width (e.g., 60% of screen width) to match visual balance
            var lineWidth = dc.getWidth() * 0.6;
            var lineStartX = centerX - (lineWidth / 2.0);
            
            _renderer.setColor(Core.Colors.INACTIVE);
            dc.setColor(Core.Colors.INACTIVE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(lineStartX, lineY, lineWidth, 2);
            
            // Use Renderer to draw
            // 1. Set Color to Foreground (White) for the whole string
            _renderer.setColor(_settings.foregroundColor); 
            
            // 2. Draw Text (ThemeRenderer handles modular digits for numbers)
            _renderer.drawCenteredText(dc, centerX, ly.toNumber(), displayText, :small);
        }

        // ============================================
        // getProgressValueString - Get Formatted Value
        // ============================================
        private function getProgressValueString(dataType as Number) as String {
            var batteryMode = _settings.batteryDisplayMode;
            return _dataManager.getFormattedValue(dataType, batteryMode);
        }
    }
}
