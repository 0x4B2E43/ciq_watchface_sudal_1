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
            // Move up by reducing radius (distance from center)
            // Original: width/2 - 10. Let's move it up by 15 more pixels -> width/2 - 25
            var radius = (dc.getWidth() / 2) - 15;
            var barWidth = 10;
            var trackWidth = 4; // Thinner track creates "Floating" effect for the bar
            
            // Total Span: 60 degrees
            // Center: 270 degrees (Bottom)
            // Start: 270 - 30 = 240
            // End: 270 + 30 = 300
            
            var startAngle = 240; 
            var endAngle = 300;   
            
            var deg2rad = Math.PI / 180.0;
            
            // -- Background Track --
            // Thinner and darker
            var inactiveColor = 0x444444;
            dc.setPenWidth(trackWidth);
            dc.setColor(inactiveColor, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(drawX, drawY, radius, Graphics.ARC_COUNTER_CLOCKWISE, startAngle, endAngle);
            
            // Track Caps
            var trackCapR = trackWidth / 2;
            var sRad = startAngle * deg2rad;
            var sx = drawX + radius * Math.cos(sRad);
            var sy = drawY - radius * Math.sin(sRad);
            dc.fillCircle(sx, sy, trackCapR);
            
            var eRad = endAngle * deg2rad;
            var ex = drawX + radius * Math.cos(eRad);
            var ey = drawY - radius * Math.sin(eRad);
            dc.fillCircle(ex, ey, trackCapR);

            // -- Progress Data --
            var p = 0.0;
            var dataType = 0; // Default: Battery
            if (_settings != null) {
                dataType = _settings.bottomBarData;
            }
            
            if (dataType == 0) {
                // Battery
                var stats = System.getSystemStats();
                p = stats.battery / 100.0;
            } else {
                var info = ActivityMonitor.getInfo();
                if (dataType == 1) { // Steps
                     if (info has :steps && info has :stepGoal && info.stepGoal > 0) {
                         p = info.steps.toFloat() / info.stepGoal;
                     }
                } else if (dataType == 2) { // Floors
                     if (info has :floorsClimbed && info has :floorsClimbedGoal && info.floorsClimbedGoal > 0) {
                         p = info.floorsClimbed.toFloat() / info.floorsClimbedGoal;
                     }
                } else if (dataType == 3) { // Calories (Estimated Goal 3000)
                     if (info has :calories) {
                         p = info.calories.toFloat() / 3000.0;
                     }
                } else if (dataType == 4) { // Active Minutes (Weekly)
                     if (info has :activeMinutesWeek && info has :activeMinutesWeekGoal && info.activeMinutesWeekGoal > 0) {
                         var actMin = info.activeMinutesWeek;
                         if (actMin != null) {
                             // Fix: Explicit type checking to satisfy compiler
                             if (actMin instanceof ActivityMonitor.ActiveMinutes) {
                                 p = actMin.total.toFloat() / info.activeMinutesWeekGoal;
                             } else if (actMin instanceof Number) {
                                 p = actMin.toFloat() / info.activeMinutesWeekGoal;
                             }
                         }
                     }
                }
            }
            
            if (p > 1.0) { p = 1.0; }
            if (p < 0.0) { p = 0.0; }

            var barColor = Graphics.COLOR_GREEN;
            if (_settings != null) {
                barColor = _settings.foregroundColor;
            }

            if (p > 0.0) {
                var pAngle = startAngle + ((endAngle - startAngle) * p);
                var pAngleInt = Math.round(pAngle).toNumber();
                
                // --- Main Bar (Thicker than track) ---
                // Drawing it thicker creates a lip over the track, making it look like it's riding on top.
                dc.setPenWidth(barWidth);
                dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
                
                // Draw Arc
                dc.drawArc(drawX, drawY, radius, Graphics.ARC_COUNTER_CLOCKWISE, startAngle, pAngleInt);
                
                // Draw Start Cap
                var barCapR = barWidth / 2;
                dc.fillCircle(sx, sy, barCapR);
                
                // Draw End Knob
                var pRad = pAngleInt * deg2rad;
                var px = drawX + radius * Math.cos(pRad);
                var py = drawY - radius * Math.sin(pRad);
                
                // 1. Black Outline (Creates a "cutout" effect against the bar)
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(px, py, 12); // 10px radius + 2px border
                
                // 2. Colored Knob
                dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
                var knobRadius = 10; 
                dc.fillCircle(px, py, knobRadius);
                
                // 3. Inner Dot
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(px, py, 4);
            }
            
            // -- Label (Above Bar) --
            // 0: Battery, 1: Steps, 2: Floors, 3: Calories, 4: Active Min
            var label = "BATT";
            var valueStr = "";
            
            if (dataType == 0) {
                // Battery - check display mode
                var dataManager = Core.DataManager.getInstance();
                if (_settings != null && _settings.batteryDisplayMode == 1) {
                    valueStr = dataManager.batteryInDays.format("%d") + "d";
                } else {
                    var stats = System.getSystemStats();
                    valueStr = stats.battery.format("%d");
                }
            } else if (dataType == 1) { 
                label = "STEP"; 
                var info = ActivityMonitor.getInfo();
                if (info has :steps && info.steps != null) {
                    valueStr = info.steps.format("%d");
                }
            } else if (dataType == 2) { 
                label = "FLR"; 
                var info = ActivityMonitor.getInfo();
                if (info has :floorsClimbed && info.floorsClimbed != null) {
                    valueStr = info.floorsClimbed.format("%d");
                }
            } else if (dataType == 3) { 
                label = "CAL"; 
                var info = ActivityMonitor.getInfo();
                if (info has :calories && info.calories != null) {
                    valueStr = info.calories.format("%d");
                }
            } else if (dataType == 4) { 
                label = "ACT"; 
                var info = ActivityMonitor.getInfo();
                if (info has :activeMinutesDay && info.activeMinutesDay != null) {
                    valueStr = info.activeMinutesDay.total.format("%d");
                }
            }
            
            // Combine label and value: "BATT: 85" or "STEP: 1234"
            var displayText = label;
            if (!valueStr.equals("")) {
                displayText = label + ": " + valueStr;
            }
            
            if (_renderer != null) {
                var font = _renderer.getFont(:small);
                var fontHeight = dc.getFontHeight(font);
                
                // Position Calculation
                // We want the text to be centered horizontally at drawX.
                // Vertically, we want it above the bar.
                // Radius is the center line of the bar.
                // Top edge of bar = radius - (barWidth / 2)
                
                var barTopEdgeRadial = radius - (barWidth / 2);
                var spacing = 20; // Space between text bottom and bar top
                
                // Text Y (Center)
                // Y = CenterY + (BarTop - Spacing - FontHeight/2)
                // Note: In screen coords, Y increases downwards.
                // So "Above" implies a smaller Y value.
                
                var offSetY = barTopEdgeRadial - spacing - (fontHeight / 2);
                var ly = drawY + offSetY; // Since we are at the bottom (positive Y offset from center)
                
                // Use a dim color for the label
                var labelColor = 0x888888;
                dc.setColor(labelColor, Graphics.COLOR_TRANSPARENT);
                dc.drawText(drawX, ly, font, displayText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
    }
}
