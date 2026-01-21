import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Math;
import Toybox.Math;
import Core;

class MainLayoutDrawable extends WatchUi.Drawable {

    private var _renderer as ThemeRenderer?;
    private var _settings as Core.SettingsManager?;

    // Components
    private var _timeElement as Core.TimeElement?;
    private var _progressBarElement as Core.ProgressBarElement?;
    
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
        _progressBarElement = new Core.ProgressBarElement(_renderer);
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
                // Settings Changed: properties that affect layout or heavy resources
                if (_renderer != null) {
                    _renderer.setShape(_settings.dotShape);
                }
                
                _lastSettingsVersion = _settings.version;
                // Force layout recalculation
                _centerX = null; 
            }
            
            // Ensure Color is set correct for this frame (Reset State)
            // Because sub-components (like ProgressBar) might change it during the previous frame
            if (_renderer != null) {
                _renderer.setColor(_settings.foregroundColor);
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
            if (_progressBarElement != null) {
                _progressBarElement.draw(dc, drawX, drawY);
            }
        }
    }

}
