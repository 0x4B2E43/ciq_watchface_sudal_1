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
    public var showBatteryBar as Boolean = true;
    public var showSeconds as Boolean = true;
    public var rightBarData as Number = 1; // 0: None, 1: Steps, 2: Floors, 3: Battery
    public var dateFormat as Number = 0; // 0: DD MMM YYYY, 1: MMM DD YYYY, 2: YYYY MMM DD
    public var dataFieldTopLeft as Number = 0; // Default Battery
    public var dataFieldTopCenter as Number = 1; // Default Steps
    public var dataFieldTopRight as Number = 2; // Default Calories
    public var dataFieldBottomLeft as Number = 11; // Default Stress
    public var dataFieldBottomCenter as Number = 12; // Default Floors
    public var dataFieldBottomRight as Number = 7; // Default Pulse Ox
    
    // Icon Colors (Default -1: Use Foreground Color)
    public var iconColorTopLeft as Number = -1;
    public var iconColorTopCenter as Number = -1;
    public var iconColorTopRight as Number = -1;
    public var iconColorBottomLeft as Number = -1;
    public var iconColorBottomCenter as Number = -1;
    public var iconColorBottomRight as Number = -1;
    
    // Night Mode
    public var nightStartHour as Number = 22;
    public var nightEndHour as Number = 7;
    
    // Night Data Fields (Default -1: Same as Day)
    public var dataFieldTopLeftNight as Number = -1;
    public var dataFieldTopCenterNight as Number = -1;
    public var dataFieldTopRightNight as Number = -1;
    public var dataFieldBottomLeftNight as Number = -1;
    public var dataFieldBottomCenterNight as Number = -1;
    public var dataFieldBottomRightNight as Number = -1;
    
    // Premium Status (Simulated)
    public var isPremium as Boolean = true;
    
    // Debug
    public var debugGoalReached as Boolean = false;
    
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

            val = Application.Properties.getValue("ShowBatteryBar");
            if (val != null && showBatteryBar != val) { showBatteryBar = val; changed = true; }

            val = Application.Properties.getValue("ShowSeconds");
            if (val != null && showSeconds != val) { showSeconds = val; changed = true; }

            val = Application.Properties.getValue("RightBarData");
            if (val != null && rightBarData != val) { rightBarData = val; changed = true; }

            val = Application.Properties.getValue("DebugGoalReached");
            if (val != null && debugGoalReached != val) { debugGoalReached = val; changed = true; }

            val = Application.Properties.getValue("DateFormat");
            if (dateFormat != val) { dateFormat = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopLeft");
            if (dataFieldTopLeft != val) { dataFieldTopLeft = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopCenter");
            if (dataFieldTopCenter != val) { dataFieldTopCenter = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopRight");
            if (dataFieldTopRight != val) { dataFieldTopRight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldBottomLeft");
            if (dataFieldBottomLeft != val) { dataFieldBottomLeft = val; changed = true; }

            val = Application.Properties.getValue("DataFieldBottomCenter");
            if (dataFieldBottomCenter != val) { dataFieldBottomCenter = val; changed = true; }

            val = Application.Properties.getValue("DataFieldBottomRight");
            if (dataFieldBottomRight != val) { dataFieldBottomRight = val; changed = true; }

            // Icon Colors
            val = Application.Properties.getValue("IconColorTopLeft");
            if (val != null && iconColorTopLeft != val) { iconColorTopLeft = val; changed = true; }
            
            val = Application.Properties.getValue("IconColorTopCenter");
            if (val != null && iconColorTopCenter != val) { iconColorTopCenter = val; changed = true; }
            
            val = Application.Properties.getValue("IconColorTopRight");
            if (val != null && iconColorTopRight != val) { iconColorTopRight = val; changed = true; }
            
            val = Application.Properties.getValue("IconColorBottomLeft");
            if (val != null && iconColorBottomLeft != val) { iconColorBottomLeft = val; changed = true; }
            
            val = Application.Properties.getValue("IconColorBottomCenter");
            if (val != null && iconColorBottomCenter != val) { iconColorBottomCenter = val; changed = true; }
            
            val = Application.Properties.getValue("IconColorBottomRight");
            if (val != null && iconColorBottomRight != val) { iconColorBottomRight = val; changed = true; }

            // Night Mode
            val = Application.Properties.getValue("NightStartHour");
            if (nightStartHour != val) { nightStartHour = val; changed = true; }

            val = Application.Properties.getValue("NightEndHour");
            if (nightEndHour != val) { nightEndHour = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopLeftNight");
            if (dataFieldTopLeftNight != val) { dataFieldTopLeftNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopCenterNight");
            if (dataFieldTopCenterNight != val) { dataFieldTopCenterNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldTopRightNight");
            if (dataFieldTopRightNight != val) { dataFieldTopRightNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldBottomLeftNight");
            if (dataFieldBottomLeftNight != val) { dataFieldBottomLeftNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldBottomCenterNight");
            if (dataFieldBottomCenterNight != val) { dataFieldBottomCenterNight = val; changed = true; }

            val = Application.Properties.getValue("DataFieldBottomRightNight");
            if (dataFieldBottomRightNight != val) { dataFieldBottomRightNight = val; changed = true; }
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
            System.println("Error saving setting: " + key);
        }
    }

    // Helper to determine which data field to show
    // position: 0=TL, 1=TC, 2=TR, 3=BL, 4=BC, 5=BR
    function getDataFieldType(position as Number, isNight as Boolean) as Number {
        var dayType = 4; // Default None
        var nightType = -1; // Default Same as Day

        if (position == 0) { dayType = dataFieldTopLeft; nightType = dataFieldTopLeftNight; }
        else if (position == 1) { dayType = dataFieldTopCenter; nightType = dataFieldTopCenterNight; }
        else if (position == 2) { dayType = dataFieldTopRight; nightType = dataFieldTopRightNight; }
        else if (position == 3) { dayType = dataFieldBottomLeft; nightType = dataFieldBottomLeftNight; }
        else if (position == 4) { dayType = dataFieldBottomCenter; nightType = dataFieldBottomCenterNight; }
        else if (position == 5) { dayType = dataFieldBottomRight; nightType = dataFieldBottomRightNight; }

        // Free Version: Always return Day Type
        if (!isPremium) {
            return dayType;
        }

        // Paid Version: Check Night Mode
        if (isNight) {
            if (nightType == -1) { return dayType; } // Same as Day
            return nightType; // Override
        }

        return dayType;
    }
}
}
