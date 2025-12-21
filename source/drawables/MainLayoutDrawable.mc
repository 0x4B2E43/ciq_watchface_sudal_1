import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Core;

class MainLayoutDrawable extends WatchUi.Drawable {

    private var _renderer as ThemeRenderer?;
    private var _settings as Core.SettingsManager?;
    private var _dataManager as Core.DataManager?;

    // Components
    private var _timeElement as Core.TimeElement?;
    private var _dateElement as Core.DateElement?;
    private var _batteryElement as Core.BatteryElement?;
    private var _hrElement as Core.HeartRateElement?;

    // Layout Cache
    private var _centerX as Number?;
    private var _centerY as Number?;
    private var _width as Number?;
    
    // Static Positions
    private var _line1Y as Number?;
    private var _line2Y as Number?;
    private var _line3Y as Number?;
    private var _batteryX as Number?;
    private var _batteryY as Number?;
    private var _dateCenterY as Number?;
    private var _hrY as Number?;
    
    // Layout Constants
    private const MARGIN = 20;
    private const LINE_SPACING = 12;
    
    private var _lastSettingsVersion as Number = -1;

    function initialize() {
        var dictionary = {
            :identifier => "MainLayoutDrawable"
        };
        Drawable.initialize(dictionary);
        
        // Initialize Renderer (This is the only place coupled to DotMatrix style)
        // In a real multi-style build, this could be injected or factory-created.
        _renderer = new ThemeRenderer();
        
        _settings = Core.SettingsManager.getInstance();
        _dataManager = Core.DataManager.getInstance();

        // Initialize Components with generic renderer
        _timeElement = new Core.TimeElement(_renderer);
        _dateElement = new Core.DateElement(_renderer);
        _batteryElement = new Core.BatteryElement(_renderer, _dataManager);
        _hrElement = new Core.HeartRateElement(_renderer, _dataManager);
    }

    function calculateLayout(dc as Dc) as Void {
        _width = dc.getWidth();
        var height = dc.getHeight();
        _centerX = _width / 2;
        _centerY = height / 2;

        // Get Heights from Components
        var timeHeight = _timeElement.getHeight();
        var dateHeight = _dateElement.getHeight();
        var batteryHeight = _batteryElement.getHeight();
        // var statusHeight = _hrElement.getHeight(); // Not used for Y calc currently

        // Calculate Y positions relative to center
        var timeTopY = _centerY - (timeHeight / 2);
        var timeBottomY = _centerY + (timeHeight / 2);
        
        _line1Y = timeTopY - LINE_SPACING;
        _line2Y = timeBottomY + LINE_SPACING;
        
        // Battery (Top Left)
        _batteryY = _line1Y - batteryHeight - LINE_SPACING;
        _batteryX = MARGIN + 10;
        
        // Date (Below Line 2)
        var dateY = _line2Y + LINE_SPACING;
        _dateCenterY = dateY + (dateHeight / 2);
        
        // Line 3 (Below Date)
        _line3Y = dateY + dateHeight + LINE_SPACING;
        
        // Heart Rate (Bottom Right)
        _hrY = _line3Y + LINE_SPACING;
    }

    function draw(dc as Dc) as Void {
        if (_centerX == null) {
            calculateLayout(dc);
        }

        // Apply Settings only if changed
        if (_settings != null && _renderer != null) {
            if (_settings.version != _lastSettingsVersion) {
                _renderer.setColor(_settings.foregroundColor);
                _renderer.setShape(_settings.dotShape);
                _lastSettingsVersion = _settings.version;
            }
        }

        if (_renderer != null) {
            var lineWidth = _width - (2 * MARGIN);

            // --- 1. Draw Time (Center) ---
            if (_timeElement != null) {
                var is24Hour = true;
                if (_settings != null) {
                    is24Hour = _settings.is24Hour;
                }
                _timeElement.draw(dc, _centerX, _centerY, is24Hour);
            }
            
            // --- 2. Draw Dashed Lines ---
            _renderer.drawDashedLine(dc, MARGIN, _line1Y, lineWidth, :lines);
            _renderer.drawDashedLine(dc, MARGIN, _line2Y, lineWidth, :lines);
            
            // --- 3. Battery (Top Left) ---
            if (_batteryElement != null) {
                _batteryElement.draw(dc, _batteryX, _batteryY);
            }
            
            // --- 4. Date (Below Line 2) ---
            if (_dateElement != null) {
                _dateElement.draw(dc, _centerX, _dateCenterY);
            }
            
            // --- 5. Line 3 (Below Date) ---
            _renderer.drawDashedLine(dc, MARGIN, _line3Y, lineWidth, :lines);
            
            // --- 6. Heart Rate (Bottom Right) ---
            if (_hrElement != null) {
                var rightX = _width - MARGIN - 10;
                _hrElement.draw(dc, rightX, _hrY);
            }
        }
    }
}
