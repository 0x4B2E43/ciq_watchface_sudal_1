import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

class sudal_1View extends WatchUi.WatchFace {

    // 1. Cache UI element references (avoid repeated findDrawableById in onUpdate)
    private var _timeLabel as Text?;
    // private var _dateLabel as Text?;
    // private var _stepsLabel as Text?;
    // private var _hrLabel as Text?;
    // private var _tempLabel as Text?;
    // private var _altLabel as Text?;
    
    // 2. Reference SettingsManager (avoid repeated getInstance)
    private var _settings as SettingsManager?;
    private var _dataManager as DataManager?;

    // 3. DotMatrix Component
    private var _dotMatrix as DotMatrix?;
    
    // 4. Layout Coordinates (from XML)
    private var _timeX as Number = 0;
    private var _timeY as Number = 0;

    function initialize() {
        WatchFace.initialize();
        // Initialize SettingsManager
        _settings = SettingsManager.getInstance();
        _dataManager = DataManager.getInstance();
        
        // Initialize DotMatrix with size 8, spacing 2, Green color
        _dotMatrix = new DotMatrix(8, 2, Graphics.COLOR_GREEN);
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        
        // Find once after Layout is loaded
        // We use the XML layout to define the position of the time
        var label = View.findDrawableById("TimeLabel") as Text;
        if (label != null) {
            _timeX = label.locX;
            _timeY = label.locY;
            // We don't need the label to draw anything, so we can set it to empty or just ignore it
            // Since it has no text in XML, it won't draw.
        }
    }

    function onShow() as Void {
        // Ensure settings are up-to-date on show (double safety, though onSettingsChanged handles it)
        if (_settings != null) {
            _settings.loadSettings();
        }
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Clear screen manually to ensure clean slate for custom drawing
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        // Update Data
        if (_dataManager != null) {
            _dataManager.update();
        }

        // Get Time
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        var minutes = clockTime.min;
        var suffix = null;

        // Apply Settings
        if (_settings != null) {
            if (_dotMatrix != null) {
                _dotMatrix.setColor(_settings.foregroundColor);
                _dotMatrix.setShape(_settings.dotShape);
            }

            if (!_settings.is24Hour) {
                suffix = (hours >= 12) ? "PM" : "AM";
                if (hours > 12) {
                    hours = hours - 12;
                }
                if (hours == 0) {
                    hours = 12;
                }
            }
        }

        if (_dotMatrix != null) {
            // Layout Constants
            var margin = 20;
            var lineWidth = width - (2 * margin);
            var lineSpacing = 12; 

            // --- Sizes ---
            // Time: Large
            var timeDotSize = 8;
            var timeSpacing = 2;
            var timeUnit = timeDotSize + timeSpacing;
            var timeHeight = 7 * timeUnit;

            // Date: Medium
            var dateDotSize = 5;
            var dateSpacing = 1;
            var dateUnit = dateDotSize + dateSpacing;
            var dateHeight = 7 * dateUnit;

            // Status (Bat/HR): Small
            var statusDotSize = 4;
            var statusSpacing = 1;
            var statusUnit = statusDotSize + statusSpacing;
            var statusHeight = 7 * statusUnit;

            // --- 1. Draw Time (Center) ---
            _dotMatrix.setSize(timeDotSize, timeSpacing);
            _dotMatrix.drawTime(dc, centerX, centerY, hours, minutes, suffix);
            
            // Calculate Y positions relative to center
            var timeTopY = centerY - (timeHeight / 2);
            var timeBottomY = centerY + (timeHeight / 2);
            
            var line1Y = timeTopY - lineSpacing;
            var line2Y = timeBottomY + lineSpacing;
            
            // --- 2. Draw Dashed Lines ---
            _dotMatrix.setSize(2, 1); // Small dots for lines
            _dotMatrix.drawDashedLine(dc, margin, line1Y, lineWidth);
            _dotMatrix.drawDashedLine(dc, margin, line2Y, lineWidth);
            
            // --- 3. Battery (Top Left) ---
            var batteryY = line1Y - statusHeight - lineSpacing;
            var batteryX = margin + 10;
            if (_dataManager != null) {
                _dotMatrix.setSize(statusDotSize, statusSpacing);
                var batStr = _dataManager.battery.format("%d") + "%";
                _dotMatrix.drawTextAt(dc, batteryX, batteryY, batStr);
            }
            
            // --- 4. Date (Below Line 2) ---
            var dateY = line2Y + lineSpacing;
            var now = Time.now();
            var info = Gregorian.info(now, Time.FORMAT_SHORT);
            var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
            var dayName = days[info.day_of_week - 1];
            var dayNum = info.day.format("%02d");
            var dateStr = dayName + " " + dayNum;
            
            var dateCenterY = dateY + (dateHeight / 2);
            _dotMatrix.setSize(dateDotSize, dateSpacing);
            _dotMatrix.drawCenteredText(dc, centerX, dateCenterY, dateStr);
            
            // --- 5. Line 3 (Below Date) ---
            var line3Y = dateY + dateHeight + lineSpacing;
            _dotMatrix.setSize(2, 1);
            _dotMatrix.drawDashedLine(dc, margin, line3Y, lineWidth);
            
            // --- 6. Heart Rate (Bottom Right) ---
            var hrY = line3Y + lineSpacing;
            if (_dataManager != null) {
                _dotMatrix.setSize(statusDotSize, statusSpacing);
                var hrStr = _dataManager.heartRate.format("%d");
                var hrWidth = _dotMatrix.getTextWidth(hrStr);
                var hrX = width - margin - hrWidth - 10;
                _dotMatrix.drawTextAt(dc, hrX, hrY, hrStr);
            }
        }
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }
}
