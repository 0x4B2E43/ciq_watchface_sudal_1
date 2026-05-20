import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

module Core {
    // Use Module + Variables or Singleton Class.
    // In Monkey C, Module variable access is usually slightly faster and uses less memory than Singleton instance.
    // However, for structural clarity, we use a simple Class and ensure it is instantiated only once.
    class SettingsManager {
    // Static instance for global access.
    static var INSTANCE as SettingsManager?;

    // Cached settings values (Public access to save getter function call overhead).
    public var is24Hour as Boolean = true;
    public var foregroundColor as Number = 0xFFFFFF;
    public var backgroundColor as Number = 0x000000;
    public var dotShape as Number = 1; // 0: Circle, 1: Square
    public var secondaryDisplay as Number = 0; // 0: Seconds, 1: AM/PM, 2: Year, 3: None
    public var bottomBarData as Number = 0; // 0: Battery, 1: Steps, 2: Floors, 3: Calories, 4: Active Min
    public var dateFormat as Number = 0; // 0: DD MMM YYYY, 1: MMM DD YYYY, 2: YYYY MMM DD
    public var batteryDisplayMode as Number = 0; // 0: Percentage, 1: Days
    public var dataFieldTopLeft as Number = 0; // Default Battery
    public var dataFieldTopMidLeft as Number = 1; // Default Steps
    public var dataFieldTopMidRight as Number = 3; // Default Floors
    public var dataFieldTopRight as Number = 2; // Default Calories
    
    // Icon Colors (Default -1: Use Foreground Color)
    public var iconColorTopLeft as Number = -1;
    public var iconColorTopMidLeft as Number = -1;
    public var iconColorTopMidRight as Number = -1;
    public var iconColorTopRight as Number = -1;
    
    // Night Mode
    public var nightStartHour as Number = 22;
    public var nightEndHour as Number = 7;
    
    // Night Data Fields (Default -1: Same as Day)
    public var dataFieldTopLeftNight as Number = -1;
    public var dataFieldTopMidLeftNight as Number = -1;
    public var dataFieldTopMidRightNight as Number = -1;
    public var dataFieldTopRightNight as Number = -1;
    
    // Premium Status (Simulated)
    public var isPremium as Boolean = true;
    
    // Version counter to track changes
    public var version as Number = 0;

    function initialize() {
        loadSettings();
    }

    static function getInstance() as SettingsManager {
        if (INSTANCE == null) {
            INSTANCE = new SettingsManager();
        }
        return INSTANCE;
    }

    // Load all settings, usually called in initialize or onSettingsChanged.
    function loadSettings() as Void {
        var changed = false;
        var deviceSettings = System.getDeviceSettings();
        if (is24Hour != deviceSettings.is24Hour) {
            is24Hour = deviceSettings.is24Hour;
            changed = true;
        }

        // Read Properties (This operation is slow, so do it only when changed).
        try {
            var val = Application.Properties.getValue("ForegroundColor");
            if (foregroundColor != val) { foregroundColor = val; changed = true; }
            
            val = Application.Properties.getValue("BackgroundColor");
            if (backgroundColor != val) { backgroundColor = val; changed = true; }
            
            val = Application.Properties.getValue("DotShape");
            if (dotShape != val) { dotShape = val; changed = true; }

            val = Application.Properties.getValue("SecondaryDisplay");
            if (val != null && secondaryDisplay != val) { secondaryDisplay = val; changed = true; }

            val = Application.Properties.getValue("BottomBarData");
            if (val != null && bottomBarData != val) { bottomBarData = val; changed = true; }

            val = Application.Properties.getValue("DateFormat");
            if (dateFormat != val) { dateFormat = val; changed = true; }

            val = Application.Properties.getValue("BatteryDisplayMode");
            if (val != null && batteryDisplayMode != val) { batteryDisplayMode = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopLeft");
            if (dataFieldTopLeft != val) { dataFieldTopLeft = val; changed = true; }
            val = Application.Properties.getValue("DataFieldTopMidLeft");
            if (dataFieldTopMidLeft != val) { dataFieldTopMidLeft = val; changed = true; }
            val = Application.Properties.getValue("DataFieldTopMidRight");
            if (dataFieldTopMidRight != val) { dataFieldTopMidRight = val; changed = true; }
            val = Application.Properties.getValue("DataFieldTopRight");
            if (dataFieldTopRight != val) { dataFieldTopRight = val; changed = true; }

            // Icon Colors
            val = Application.Properties.getValue("IconColorTopLeft");
            if (val != null && iconColorTopLeft != val) { iconColorTopLeft = val; changed = true; }
            val = Application.Properties.getValue("IconColorTopMidLeft");
            if (val != null && iconColorTopMidLeft != val) { iconColorTopMidLeft = val; changed = true; }
            val = Application.Properties.getValue("IconColorTopMidRight");
            if (val != null && iconColorTopMidRight != val) { iconColorTopMidRight = val; changed = true; }
            val = Application.Properties.getValue("IconColorTopRight");
            if (val != null && iconColorTopRight != val) { iconColorTopRight = val; changed = true; }
            
            // Night Mode
            val = Application.Properties.getValue("NightStartHour");
            if (nightStartHour != val) { nightStartHour = val; changed = true; }

            val = Application.Properties.getValue("NightEndHour");
            if (nightEndHour != val) { nightEndHour = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopLeftNight");
            if (dataFieldTopLeftNight != val) { dataFieldTopLeftNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopMidLeftNight");
            if (dataFieldTopMidLeftNight != val) { dataFieldTopMidLeftNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopMidRightNight");
            if (dataFieldTopMidRightNight != val) { dataFieldTopMidRightNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopRightNight");
            if (dataFieldTopRightNight != val) { dataFieldTopRightNight = val; changed = true; }
        } catch (e) {
            // Fallback defaults
        }
        
        if (changed) {
            version++;
        }
    }

    // Save a setting and update the cache
    function setAndSaveValue(key as String, value as Object?) as Void {
        try {
            Application.Properties.setValue(key, value);
            loadSettings(); // Reload to update cache and version
        } catch (e) {
            // Swallow: a failed property write is non-fatal; cache keeps last good value.
        }
    }

    // Check if current time is in night mode period
    function isNightMode() as Boolean {
        var clockTime = System.getClockTime();
        var currentHour = clockTime.hour;
        
        // Handle overnight case (e.g., 22:00 - 07:00)
        if (nightStartHour > nightEndHour) {
            // Night spans midnight: 22 <= current OR current < 7
            return (currentHour >= nightStartHour || currentHour < nightEndHour);
        } else if (nightStartHour < nightEndHour) {
            // Night within same day: e.g., 01:00 - 05:00
            return (currentHour >= nightStartHour && currentHour < nightEndHour);
        } else {
            // nightStartHour == nightEndHour means disabled
            return false;
        }
    }
    
    // Get icon color for a position
    // position: 0=TL, 2=TR
    // Returns the color value, or -1 if should use default foreground color
    function getIconColor(position as Number) as Number {
        if (position == Position.TOP_LEFT) { return iconColorTopLeft; }
        else if (position == Position.MID_LEFT) { return iconColorTopMidLeft; }
        else if (position == Position.TOP_RIGHT) { return iconColorTopRight; }
        else if (position == Position.MID_RIGHT) { return iconColorTopMidRight; }
        return -1;
    }

    // Helper to determine which data field to show
    // position: 0=TL, 2=TR
    function getDataFieldType(position as Number, isNight as Boolean) as Number {
        var dayType = DataFieldType.NONE; // Default None
        var nightType = -1; // Default Same as Day

        if (position == Position.TOP_LEFT) { dayType = dataFieldTopLeft; }
        else if (position == Position.MID_LEFT) { dayType = dataFieldTopMidLeft; }
        else if (position == Position.TOP_RIGHT) { dayType = dataFieldTopRight; }
        else if (position == Position.MID_RIGHT) { dayType = dataFieldTopMidRight; }

        if (position == Position.TOP_LEFT) { nightType = dataFieldTopLeftNight; }
        else if (position == Position.MID_LEFT) { nightType = dataFieldTopMidLeftNight; }
        else if (position == Position.TOP_RIGHT) { nightType = dataFieldTopRightNight; }
        else if (position == Position.MID_RIGHT) { nightType = dataFieldTopMidRightNight; }

        // Free Version: Always return Day Type
        if (!isPremium) {
            return dayType;
        }

        // Paid Version: Check Night Mode
        // (Night mode support for new fields can be added as needed)
        if (isNight) {
            if (nightType == -1) { return dayType; } // Same as Day
            return nightType; // Override
        }

        return dayType;
    }
}
}
