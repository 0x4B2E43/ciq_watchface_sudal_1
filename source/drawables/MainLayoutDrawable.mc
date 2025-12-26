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
        var topDist = (timeHeight / 2) + LINE_SPACING + LINE_SPACING + rowHeight;
        
        // Bottom Part (Below Time Center)
        // Structure: TimeCenter -> Spacing -> Line2 -> Spacing -> Date -> Spacing -> Line3 -> Spacing -> BottomRow
        var bottomDist = (timeHeight / 2) + LINE_SPACING + LINE_SPACING + dateHeight + LINE_SPACING + LINE_SPACING + rowHeight;
        
        var totalHeight = topDist + bottomDist;
        
        // 3. Center Vertically
        // Calculate ideal top Y to center the entire block
        var idealTop = (height - totalHeight) / 2;
        // Set _centerY (Time Center) based on idealTop
        _centerY = idealTop + topDist;
        
        System.println("[DEBUG] CenterY: " + _centerY);

        // 4. Calculate Y Positions
        var timeTopY = _centerY - (timeHeight / 2);
        var timeBottomY = _centerY + (timeHeight / 2);
        
        _line1Y = timeTopY - LINE_SPACING;
        _line2Y = timeBottomY + LINE_SPACING;
        
        _topRowY = _line1Y - rowHeight - LINE_SPACING;
        
        var dateY = _line2Y + LINE_SPACING;
        _dateCenterY = dateY + (dateHeight / 2);
        _line3Y = dateY + dateHeight + LINE_SPACING;
        _bottomRowY = _line3Y + LINE_SPACING;
        
        // 5. Calculate Safe X Margins (Round Screen Logic)
        var isRound = System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND;
        var margin = MARGIN + 10; // Base margin
        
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
            var lineWidth = _width - (2 * MARGIN);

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

            // --- 2. Draw Dashed Lines ---
            _renderer.drawDashedLine(dc, MARGIN, _line1Y, lineWidth, :lines);
            _renderer.drawDashedLine(dc, MARGIN, _line2Y, lineWidth, :lines);
            
            // --- 3. Top Row Data ---
            if (_topLeftElement != null) { _topLeftElement.draw(dc, _leftX, _topRowY); }
            if (_topCenterElement != null) { _topCenterElement.draw(dc, _centerX, _topRowY); }
            if (_topRightElement != null) { _topRightElement.draw(dc, _rightX, _topRowY); }
            
            // --- 4. Date (Below Line 2) ---
            if (_dateElement != null) {
                _dateElement.draw(dc, _centerX, _dateCenterY);
            }
            
            // --- 5. Line 3 (Below Date) ---
            _renderer.drawDashedLine(dc, MARGIN, _line3Y, lineWidth, :lines);
            
            // --- 6. Bottom Row Data ---
            if (_bottomLeftElement != null) { _bottomLeftElement.draw(dc, _leftX, _bottomRowY); }
            if (_bottomCenterElement != null) { _bottomCenterElement.draw(dc, _centerX, _bottomRowY); }
            if (_bottomRightElement != null) { _bottomRightElement.draw(dc, _rightX, _bottomRowY); }
        }
    }
}
