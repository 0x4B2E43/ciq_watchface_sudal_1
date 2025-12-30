import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Math;
import Core;

class MainLayoutDrawable extends WatchUi.Drawable {

    private var _renderer as ThemeRenderer?;
    private var _settings as Core.SettingsManager?;
    private var _dataManager as Core.DataManager?;

    // Components
    private var _timeElement as Core.TimeElement?;
    private var _dateElement as Core.DateElement?;
    
    // Top Row
    private var _topLeftElement as Core.DataFieldElement?;
    private var _topCenterElement as Core.DataFieldElement?;
    private var _topRightElement as Core.DataFieldElement?;
    
    // Bottom Row
    private var _bottomLeftElement as Core.DataFieldElement?;
    private var _bottomCenterElement as Core.DataFieldElement?;
    private var _bottomRightElement as Core.DataFieldElement?;

    // Layout Cache
    private var _centerX as Number?;
    private var _centerY as Number?;
    private var _width as Number?;
    
    // Static Positions
    private var _line1Y as Number?;
    private var _line2Y as Number?;
    private var _line3Y as Number?;
    
    private var _topRowY as Number?;
    private var _dateCenterY as Number?;
    private var _bottomRowY as Number?;
    
    private var _leftX as Number?;
    private var _rightX as Number?;
    
    // Dynamic Margins
    private var _line1Margin as Number = 20;
    private var _line2Margin as Number = 20;
    private var _line3Margin as Number = 20;
    
    // Layout Constants
    private const MARGIN = 20;
    private const LINE_SPACING = 12;
    
    private var _lastSettingsVersion as Number = -1;

    function initialize(params as Dictionary?) {
        Drawable.initialize(params);
        
        // Initialize Renderer (This is the only place coupled to DotMatrix style)
        // In a real multi-style build, this could be injected or factory-created.
        _renderer = new ThemeRenderer();
        
        _settings = Core.SettingsManager.getInstance();
        _dataManager = Core.DataManager.getInstance();

        // Initialize Components with generic renderer
        _timeElement = new Core.TimeElement(_renderer);
        _dateElement = new Core.DateElement(_renderer);
        
        // Top Row (Anchor: 0=Left, 2=Center, 1=Right)
        _topLeftElement = new Core.DataFieldElement(_renderer, _dataManager, _settings.dataFieldTopLeft, 0, :small);
        _topCenterElement = new Core.DataFieldElement(_renderer, _dataManager, _settings.dataFieldTopCenter, 2, :small);
        _topRightElement = new Core.DataFieldElement(_renderer, _dataManager, _settings.dataFieldTopRight, 1, :small);
        
        // Bottom Row
        _bottomLeftElement = new Core.DataFieldElement(_renderer, _dataManager, _settings.dataFieldBottomLeft, 0, :small);
        _bottomCenterElement = new Core.DataFieldElement(_renderer, _dataManager, _settings.dataFieldBottomCenter, 2, :small);
        _bottomRightElement = new Core.DataFieldElement(_renderer, _dataManager, _settings.dataFieldBottomRight, 1, :small);
    }

    function calculateLayout(dc as Dc) as Void {
        System.println("[DEBUG] calculateLayout Start");
        _width = dc.getWidth();
        var height = dc.getHeight();
        var radius = _width / 2;
        System.println("[DEBUG] Width: " + _width + ", Height: " + height + ", Radius: " + radius);
        
        if (_renderer == null) {
            System.println("[DEBUG] Error: _renderer is null");
            return;
        }
        if (_timeElement == null || _dateElement == null) {
            System.println("[DEBUG] Error: Elements are null");
            return;
        }

        // 1. Get Heights
        var timeHeight = _timeElement.getHeight();
        var dateHeight = _dateElement.getHeight();
        // Use renderer directly to get height, as element might return 0 if type is None
        var rowHeight = _renderer.getTextHeight(:small); 
        
        System.println("[DEBUG] Heights - Time: " + timeHeight + ", Date: " + dateHeight + ", Row: " + rowHeight);

        // 2. Calculate Total Height and Offsets
        // Top Part (Above Time Center)
        // Structure: TopRow -> Spacing -> Line1 -> Spacing -> TimeCenter
        
        var line1Height = 0; // Default for dashed line (0 height in layout calc, just spacing)
        if (_settings.showBatteryBar) {
            line1Height = rowHeight;
        }
        
        var topDist = (timeHeight / 2) + LINE_SPACING + line1Height + LINE_SPACING + rowHeight;
        
        // Bottom Part (Below Time Center)
        // Structure: TimeCenter -> Spacing -> Line2 -> Spacing -> Date -> Spacing -> Line3 -> Spacing -> BottomRow
        var bottomDist = (timeHeight / 2) + LINE_SPACING + LINE_SPACING + dateHeight + LINE_SPACING + LINE_SPACING + rowHeight;
        
        // 3. Center Vertically
        // User requested Time to be vertically centered on the screen
        _centerY = height / 2;
        
        // Previous logic (Center the entire block):
        // var idealTop = (height - totalHeight) / 2;
        // _centerY = idealTop + topDist;
        
        System.println("[DEBUG] CenterY: " + _centerY);

        // 4. Calculate Y Positions
        var timeTopY = _centerY - (timeHeight / 2);
        var timeBottomY = _centerY + (timeHeight / 2);
        
        if (_settings.showBatteryBar) {
            // Line 1 is a text row now, so we need to move up by rowHeight
            _line1Y = timeTopY - LINE_SPACING - rowHeight;
        } else {
            // Line 1 is just a line
            _line1Y = timeTopY - LINE_SPACING;
        }
        
        _line2Y = timeBottomY + LINE_SPACING;
        
        _topRowY = _line1Y - rowHeight - LINE_SPACING;
        
        var dateY = _line2Y + LINE_SPACING;
        _dateCenterY = dateY + (dateHeight / 2);
        _line3Y = dateY + dateHeight + LINE_SPACING;
        _bottomRowY = _line3Y + LINE_SPACING;
        
        // 5. Calculate Safe X Margins (Round Screen Logic)
        var isRound = System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND;
        var margin = MARGIN + 10; // Base margin
        
        // Reset dynamic margins to default
        _line1Margin = MARGIN;
        _line2Margin = MARGIN;
        _line3Margin = MARGIN;
        
        if (isRound) {
            System.println("[DEBUG] Round Screen Detected");
            // Check Top Row Top-Left Corner
            var topY = _topRowY;
            var safeXTop = calculateSafeX(topY, radius);
            System.println("[DEBUG] TopY: " + topY + ", SafeXTop: " + safeXTop);
            
            // Check Bottom Row Bottom-Left Corner
            var bottomY = _bottomRowY + rowHeight;
            var safeXBottom = calculateSafeX(bottomY, radius);
            System.println("[DEBUG] BottomY: " + bottomY + ", SafeXBottom: " + safeXBottom);
            
            // Use the larger required margin
            // STRATEGY: To ensure the Top Row and Bottom Row have consistent widths and alignment,
            // we calculate the safe margin for both, and then apply the MAXIMUM margin (narrowest width)
            // to BOTH rows. This prevents the "wider" row from expanding and misaligning with the other.
            var safeX = (safeXTop > safeXBottom) ? safeXTop : safeXBottom;
            if (safeX > margin) {
                margin = safeX;
            }
            
            // Calculate Dynamic Margins for Lines
            _line1Margin = calculateSafeX(_line1Y, radius);
            _line2Margin = calculateSafeX(_line2Y, radius);
            _line3Margin = calculateSafeX(_line3Y, radius);
        }
        
        // Layout Strategy: Left-Center-Right Alignment
        // Left: Anchored to left margin
        // Center: Anchored to screen center
        // Right: Anchored to right margin
        
        _leftX = margin;
        _centerX = _width / 2;
        _rightX = _width - margin;
        
        System.println("[DEBUG] calculateLayout End. Margin: " + margin);
    }

    function calculateSafeX(y as Number, radius as Number) as Number {
        var dy = (y - radius).abs(); // y relative to center
        if (dy >= radius) { return radius; } // Should not happen if vertically fits
        
        // Use Float for Math operations to avoid potential type issues
        var rFloat = radius.toFloat();
        var dyFloat = dy.toFloat();
        var dx = Math.sqrt(Math.pow(rFloat, 2) - Math.pow(dyFloat, 2));
        
        return (radius - dx + 5).toNumber(); // Add 5px padding
    }

    hidden function drawDataBar(dc as Dc, x1 as Number, x2 as Number, y as Number, label as Object, value as Float, max as Float, alignRight as Boolean, color as Number) as Void {
        var barSize = :small;
        var gap = 6;
        var labelWidth = 0;
        
        if (label instanceof String) {
            labelWidth = _renderer.getTextWidth(label, barSize);
        } else if (label instanceof Number) {
            labelWidth = _renderer.getIconWidth(label, barSize);
        } else if (label instanceof Symbol && label == :dot) {
            labelWidth = _renderer.getStatusDotWidth(barSize);
        }
        
        var barStartX, barWidth, labelX;
        
        if (alignRight) {
            // Right Side: [Bar] [Gap] [Label]
            // x1 = start, x2 = end (margin)
            labelX = x2 - labelWidth;
            barStartX = x1;
            var barEndX = labelX - gap;
            barWidth = barEndX - barStartX;
        } else {
            // Left Side: [Label] [Gap] [Bar]
            // x1 = start (margin), x2 = end
            labelX = x1;
            barStartX = labelX + labelWidth + gap;
            barWidth = x2 - barStartX;
        }
        
        if (barWidth > 0) {
            var percentage = (value / max) * 100.0;
            if (percentage > 100) { percentage = 100.0; }
            
            // Set color for label if provided
            if (color != -1) {
                dc.setColor(color, Graphics.COLOR_TRANSPARENT);
                // We need to ensure the renderer uses this color.
                // Since ThemeRenderer.drawText/drawIcon usually sets the color to theme color,
                // we might need to temporarily override it or use a specific method.
                // For now, let's assume we can use drawIconWithColor for icons.
                // For text, we might need to add drawTextWithColor or rely on the fact that we set it here?
                // ThemeRenderer.drawText calls dc.setColor(_dotMatrix._color, ...).
                // So setting it here is useless for text unless we change ThemeRenderer.
                
                // Hack: If it's text and we have color, we can't easily do it without modifying ThemeRenderer further.
                // But wait, I modified drawBatteryBar to take color.
                // I should modify drawText too or just use drawIcon if possible.
                // But label is String ".".
                
                // Let's modify ThemeRenderer to support colored text or just set the color globally.
                _renderer.setColor(color);
            }

            if (label instanceof String) {
                _renderer.drawText(dc, labelX, y, label, barSize);
            } else if (label instanceof Number) {
                _renderer.drawIcon(dc, labelX, y, label, barSize);
            } else if (label instanceof Symbol && label == :dot) {
                // Use the active color for the dot
                var dotColor = (color != -1) ? color : _settings.foregroundColor;
                _renderer.drawStatusDot(dc, labelX, y, barSize, dotColor);
            }
            
            // Restore color if we changed it
            if (color != -1) {
                _renderer.setColor(_settings.foregroundColor);
            }
            
            // Pass -1 to force theme color for the bar segments
            _renderer.drawBatteryBar(dc, barStartX, y, barWidth, percentage, barSize, -1, alignRight);
        }
    }

    hidden function drawMessageBar(dc as Dc, x1 as Number, x2 as Number, y as Number, label as Object, message as String, alignRight as Boolean, color as Number) as Void {
        var barSize = :small;
        var gap = 6;
        var labelWidth = 0;
        
        if (label instanceof String) {
            labelWidth = _renderer.getTextWidth(label, barSize);
        } else if (label instanceof Number) {
            labelWidth = _renderer.getIconWidth(label, barSize);
        }
        
        var messageStartX, labelX;
        var messageWidth = _renderer.getTextWidth(message, barSize);
        
        var messageAreaStart = 0;
        var messageAreaEnd = 0;

        if (alignRight) {
            // Right Side: [Message Area] [Gap] [Label]
            labelX = x2 - labelWidth;
            messageAreaEnd = labelX - gap;
            messageAreaStart = x1;
            
            // Center message in available area
            // Available Width = messageAreaEnd - messageAreaStart
            // StartX = Start + (Available - TextWidth) / 2
            messageStartX = messageAreaStart + ((messageAreaEnd - messageAreaStart - messageWidth) / 2);
        } else {
            // Left Side: [Label] [Gap] [Message Area]
            labelX = x1;
            messageAreaStart = labelX + labelWidth + gap;
            messageAreaEnd = x2;
            
            // Center message in available area
            messageStartX = messageAreaStart + ((messageAreaEnd - messageAreaStart - messageWidth) / 2);
        }
        
        // Draw Background Bar (Gray Segments)
        // We use 0% battery to force all segments to be inactive (Gray)
        var barWidth = messageAreaEnd - messageAreaStart;
        if (barWidth > 0) {
            // Pass alignRight=false because we already calculated the exact start position (messageAreaStart)
            _renderer.drawBatteryBar(dc, messageAreaStart, y, barWidth, 0.0, barSize, -1, false);
        }
        
        // Draw Label
        if (color != -1) { _renderer.setColor(color); }
        
        if (label instanceof String) {
            _renderer.drawText(dc, labelX, y, label, barSize);
        } else if (label instanceof Number) {
            _renderer.drawIcon(dc, labelX, y, label, barSize);
        }
        
        if (color != -1) { _renderer.setColor(_settings.foregroundColor); }
        
        // Draw Message
        // Use Theme Color for message
        _renderer.drawText(dc, messageStartX, y, message, barSize);
    }

    function draw(dc as Dc) as Void {
        // 1. Calculate Night Mode (Needed for Settings Logic)
        var isNight = false;
        if (_settings != null) {
            var clockTime = System.getClockTime();
            var hour = clockTime.hour;
            var start = _settings.nightStartHour;
            var end = _settings.nightEndHour;
            
            if (start < end) {
                isNight = (hour >= start && hour < end);
            } else {
                isNight = (hour >= start || hour < end);
            }
        }

        // 2. Apply Settings if changed OR Night Mode changed
        // We need to check isNight changes too because data fields might swap
        if (_settings != null && _renderer != null) {
            // TODO: Optimize this to not run every frame if isNight hasn't changed
            // For now, we rely on setType internal check to avoid heavy lifting
            
            _renderer.setColor(_settings.foregroundColor);
            _renderer.setShape(_settings.dotShape);
            
            // Use getDataFieldType(position, isNight)
            // Positions: 0=TL, 1=TC, 2=TR, 3=BL, 4=BC, 5=BR
            var tlType = _settings.getDataFieldType(0, isNight);
            var tcType = _settings.getDataFieldType(1, isNight);
            var trType = _settings.getDataFieldType(2, isNight);
            var blType = _settings.getDataFieldType(3, isNight);
            var bcType = _settings.getDataFieldType(4, isNight);
            var brType = _settings.getDataFieldType(5, isNight);

            _topLeftElement.setType(tlType);
            _topCenterElement.setType(tcType);
            _topRightElement.setType(trType);
            
            _bottomLeftElement.setType(blType);
            _bottomCenterElement.setType(bcType);
            _bottomRightElement.setType(brType);
            
            // Apply Icon Colors
            _topLeftElement.setIconColor(_settings.iconColorTopLeft);
            _topCenterElement.setIconColor(_settings.iconColorTopCenter);
            _topRightElement.setIconColor(_settings.iconColorTopRight);
            
            _bottomLeftElement.setIconColor(_settings.iconColorBottomLeft);
            _bottomCenterElement.setIconColor(_settings.iconColorBottomCenter);
            _bottomRightElement.setIconColor(_settings.iconColorBottomRight);
            
            if (_settings.version != _lastSettingsVersion) {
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
            // Use cached dynamic margins
            var line1Width = _width - (2 * _line1Margin);
            var line2Width = _width - (2 * _line2Margin);
            var line3Width = _width - (2 * _line3Margin);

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
            
            // In Low Power Mode, we ONLY draw the time to save pixels and prevent burn-in
            if (burnInManager.isLowPower()) {
                return;
            }

            // --- 2. Draw Static Lines ---
            // Use variables calculated at the top of the block
            
            _renderer.drawDashedLine(dc, _line2Margin, _line2Y, line2Width, :lines);
            _renderer.drawDashedLine(dc, _line3Margin, _line3Y, line3Width, :lines);
            
            if (!_settings.showBatteryBar) {
                _renderer.drawDashedLine(dc, _line1Margin, _line1Y, line1Width, :lines);
            } else if (_settings.rightBarData == 0) {
                    var gap = 6;
                    var centerX = _width / 2;
                    var rightSideStart = centerX + gap;
                    var rightSideEnd = _width - _line1Margin;
                    var rightLineWidth = rightSideEnd - rightSideStart;
                    if (rightLineWidth > 0) {
                    _renderer.drawDashedLine(dc, rightSideStart, _line1Y, rightLineWidth, :lines);
                    }
            }

            // --- 3. Draw Dynamic Data Bars (Line 1) ---
            if (_settings.showBatteryBar) {
                // Line 1: Battery Bar (Left Side)
                var battery = System.getSystemStats().battery;
                var gap = 6;
                
                // --- Left Side Layout ---
                var centerX = _width / 2;
                var leftSideEnd = centerX - gap;
                
                // Draw Left Side (Battery)
                // Determine Color
                var batColor = Graphics.COLOR_GREEN;
                if (battery < 30) {
                    batColor = Graphics.COLOR_RED;
                } else if (battery <= 60) {
                    batColor = Graphics.COLOR_YELLOW;
                }
                
                // Use Lightning Icon (Index 14)
                drawDataBar(dc, _line1Margin, leftSideEnd, _line1Y, 14, battery, 100.0, false, batColor);
                
                // --- Right Side Layout ---
                var rightData = _settings.rightBarData; // 0: None, 1: Steps, 2: Floors, 3: Battery
                
                if (rightData != 0) {
                    var rightSideStart = centerX + gap;
                    var rightSideEnd = _width - _line1Margin;
                    
                    // Draw Data Bar
                    var rLabel = "";
                    var rValue = 0.0;
                    var rMax = 100.0;
                    var rColor = -1; // Default
                    
                    if (rightData == 1) { // Steps
                        rLabel = 1; // Icon ID 1 (Steps)
                        var info = Toybox.ActivityMonitor.getInfo();
                        if (info != null && info.steps != null) {
                            rValue = info.steps.toFloat();
                            rMax = (info.stepGoal != null) ? info.stepGoal.toFloat() : 10000.0;
                            if (rMax < 1) { rMax = 1.0; }
                            
                            // Check Goal
                            if (rValue >= rMax || _settings.debugGoalReached) {
                                // Draw Goal Text
                                drawMessageBar(dc, rightSideStart, rightSideEnd, _line1Y, rLabel, "GOAL!", true, -1);
                                // Skip standard bar drawing
                                rightData = 0; // Hack to skip the next block
                            }
                        }
                    } else if (rightData == 2) { // Floors
                        rLabel = "FL";
                        var info = Toybox.ActivityMonitor.getInfo();
                        if (info != null && info.floorsClimbed != null) {
                            rValue = info.floorsClimbed.toFloat();
                            rMax = (info.floorsClimbedGoal != null) ? info.floorsClimbedGoal.toFloat() : 10.0;
                            if (rMax < 1) { rMax = 1.0; }
                        }
                    } else if (rightData == 3) { // Battery
                        rLabel = "BT";
                        var stats = System.getSystemStats();
                        rValue = stats.battery;
                        rMax = 100.0;
                        // Apply same color logic for right side battery?
                        if (rValue < 30) { rColor = Graphics.COLOR_RED; }
                        else if (rValue <= 60) { rColor = Graphics.COLOR_YELLOW; }
                        else { rColor = Graphics.COLOR_GREEN; }
                    }
                    
                    if (rightData != 0) {
                        drawDataBar(dc, rightSideStart, rightSideEnd, _line1Y, rLabel, rValue, rMax, true, rColor);
                    }
                }
            }
            
            // --- 4. Top Row Data ---
            if (_topLeftElement != null) { _topLeftElement.draw(dc, _leftX, _topRowY); }
            if (_topCenterElement != null) { _topCenterElement.draw(dc, _centerX, _topRowY); }
            if (_topRightElement != null) { _topRightElement.draw(dc, _rightX, _topRowY); }
            
            // --- 5. Date (Below Line 2) ---
            if (_dateElement != null) {
                _dateElement.draw(dc, _centerX, _dateCenterY);
            }
            
            // --- 6. Bottom Row Data ---
            if (_bottomLeftElement != null) { _bottomLeftElement.draw(dc, _leftX, _bottomRowY); }
            if (_bottomCenterElement != null) { _bottomCenterElement.draw(dc, _centerX, _bottomRowY); }
            if (_bottomRightElement != null) { _bottomRightElement.draw(dc, _rightX, _bottomRowY); }
        }
    }
}
