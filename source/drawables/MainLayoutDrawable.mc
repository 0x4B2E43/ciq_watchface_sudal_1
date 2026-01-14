import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Math;
import Toybox.ActivityMonitor;
import Core;

class MainLayoutDrawable extends WatchUi.Drawable {

    private var _renderer as ThemeRenderer?;
    private var _settings as Core.SettingsManager?;

    // Components
    private var _timeElement as Core.TimeElement?;
    
    // Layout Cache
    private var _centerX as Number?;
    private var _centerY as Number?;
    private var _width as Number?;
    
    private var _lastSettingsVersion as Number = -1;

    function initialize(params as Dictionary?) {
        Drawable.initialize(params);
        
        // Initialize Renderer (This is the only place coupled to DotMatrix style)
        // In a real multi-style build, this could be injected or factory-created.
        _renderer = new ThemeRenderer();
        
        _settings = Core.SettingsManager.getInstance();

        // Initialize Components with generic renderer
        _timeElement = new Core.TimeElement(_renderer);
    }

    function calculateLayout(dc as Dc) as Void {
        System.println("[DEBUG] calculateLayout Start");
        _width = dc.getWidth();
        var height = dc.getHeight();
        
        if (_renderer == null) {
            System.println("[DEBUG] Error: _renderer is null");
            return;
        }
        if (_timeElement == null) {
            System.println("[DEBUG] Error: TimeElement is null");
            return;
        }

        // Center Vertically
        // User requested Time to be vertically centered on the screen
        _centerY = height / 2;
        _centerX = _width / 2;
        
        System.println("[DEBUG] calculateLayout End. Center: " + _centerX + "," + _centerY);
    }

    function draw(dc as Dc) as Void {
        // 1. Clear Background
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // 2. Update Settings if needed
        if (_settings != null) {
            if (_settings.version != _lastSettingsVersion) {
                // Settings Changed
                if (_renderer != null) {
                    _renderer.setColor(_settings.foregroundColor);
                    _renderer.setShape(_settings.dotShape);
                }
                
                _lastSettingsVersion = _settings.version;
                // Force layout recalculation
                _centerX = null; 
            }
        }

        // 3. Calculate Layout if needed (After settings update)
        if (_centerX == null) {
            calculateLayout(dc);
        }

        // 4. Update Burn-in Offset (Only in Low Power)
        var burnInManager = Core.BurnInManager.getInstance();
        if (burnInManager.isLowPower()) {
            burnInManager.updateOffsets();
        }

        if (_renderer != null) {
            // Apply Offsets
            var offsets = burnInManager.getOffsets();
            var drawX = _centerX + offsets[0];
            var drawY = _centerY + offsets[1];

            // --- 1. Draw Time (Center) ---
            if (_timeElement != null) {
                var is24Hour = true;
                if (_settings != null) {
                    is24Hour = _settings.is24Hour;
                }
                _timeElement.draw(dc, drawX, drawY, is24Hour);
            }

            // --- 2. Ring Segment Progress Bar (Bottom) ---
            drawProgressBar(dc, drawX, drawY);
        }
    }

    // ============================================
    // drawProgressBar - Bottom Arc Progress Bar
    // ============================================
    private function drawProgressBar(dc as Dc, centerX as Number, centerY as Number) as Void {
        var radius = (dc.getWidth() / 2) - 15;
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
        var trackCapR = trackWidth / 2;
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

        var barColor = (_settings != null) ? _settings.foregroundColor : Graphics.COLOR_GREEN;

        // Draw Progress Arc
        if (p > 0.0) {
            var pAngleInt = Math.round(startAngle + ((endAngle - startAngle) * p)).toNumber();
            
            dc.setPenWidth(barWidth);
            dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(centerX, centerY, radius, Graphics.ARC_COUNTER_CLOCKWISE, startAngle, pAngleInt);
            
            // Start Cap
            dc.fillCircle(sx, sy, barWidth / 2);
            
            // End Knob
            var pRad = pAngleInt * deg2rad;
            var px = centerX + radius * Math.cos(pRad);
            var py = centerY - radius * Math.sin(pRad);
            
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
        var dataType = (_settings != null) ? _settings.bottomBarData : 0;
        
        if (dataType == 0) {
            return System.getSystemStats().battery / 100.0;
        }
        
        var info = ActivityMonitor.getInfo();
        if (dataType == 1 && info has :steps && info has :stepGoal && info.stepGoal > 0) {
            return info.steps.toFloat() / info.stepGoal;
        } else if (dataType == 2 && info has :floorsClimbed && info has :floorsClimbedGoal && info.floorsClimbedGoal > 0) {
            return info.floorsClimbed.toFloat() / info.floorsClimbedGoal;
        } else if (dataType == 3 && info has :calories) {
            return info.calories.toFloat() / 3000.0;
        } else if (dataType == 4 && info has :activeMinutesWeek && info has :activeMinutesWeekGoal && info.activeMinutesWeekGoal > 0) {
            var actMin = info.activeMinutesWeek;
            if (actMin != null && actMin instanceof ActivityMonitor.ActiveMinutes) {
                return actMin.total.toFloat() / info.activeMinutesWeekGoal;
            }
        }
        return 0.0;
    }

    // ============================================
    // drawProgressLabel - Label Above Progress Bar
    // ============================================
    private function drawProgressLabel(dc as Dc, centerX as Number, centerY as Number, radius as Number, barWidth as Number) as Void {
        if (_renderer == null) { return; }
        
        var dataType = (_settings != null) ? _settings.bottomBarData : 0;
        var labels = ["BATT", "STEP", "FLR", "CAL", "ACT"];
        var label = labels[dataType];
        var valueStr = getProgressValueString(dataType);
        
        var displayText = label;
        if (!valueStr.equals("")) {
            displayText = label + ": " + valueStr;
        }
        
        var font = _renderer.getFont(:small);
        var fontHeight = dc.getFontHeight(font);
        var barTopEdge = radius - (barWidth / 2);
        var ly = centerY + barTopEdge - 20 - (fontHeight / 2);
        
        dc.setColor(Core.Colors.LABEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, ly, font, displayText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ============================================
    // getProgressValueString - Get Formatted Value
    // ============================================
    private function getProgressValueString(dataType as Number) as String {
        if (dataType == 0) {
            if (_settings != null && _settings.batteryDisplayMode == 1) {
                return Core.DataManager.getInstance().batteryInDays.format("%d") + "d";
            }
            return System.getSystemStats().battery.format("%d");
        }
        
        var info = ActivityMonitor.getInfo();
        if (dataType == 1 && info has :steps && info.steps != null) {
            return info.steps.format("%d");
        } else if (dataType == 2 && info has :floorsClimbed && info.floorsClimbed != null) {
            return info.floorsClimbed.format("%d");
        } else if (dataType == 3 && info has :calories && info.calories != null) {
            return info.calories.format("%d");
        } else if (dataType == 4 && info has :activeMinutesDay && info.activeMinutesDay != null) {
            return info.activeMinutesDay.total.format("%d");
        }
        return "";
    }
}
