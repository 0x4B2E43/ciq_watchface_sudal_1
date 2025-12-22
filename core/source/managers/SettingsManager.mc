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
    public var useMilitaryFormat as Boolean = false;
    public var foregroundColor as Number = 0xFFFFFF;
    public var backgroundColor as Number = 0x000000;
    public var dotShape as Number = 1; // 0: Circle, 1: Square
    public var dateFormat as Number = 0; // 0: DD MMM YYYY, 1: MMM DD YYYY, 2: YYYY MMM DD
    public var dataFieldTopLeft as Number = 0; // Default Battery
    public var dataFieldTopCenter as Number = 4; // Default None
    public var dataFieldTopRight as Number = 4; // Default None
    public var dataFieldBottomLeft as Number = 4; // Default None
    public var dataFieldBottomCenter as Number = 4; // Default None
    public var dataFieldBottomRight as Number = 3; // Default Heart Rate
    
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
            var val = Application.Properties.getValue("UseMilitaryFormat");
            if (useMilitaryFormat != val) { useMilitaryFormat = val; changed = true; }
            
            val = Application.Properties.getValue("ForegroundColor");
            if (foregroundColor != val) { foregroundColor = val; changed = true; }
            
            val = Application.Properties.getValue("BackgroundColor");
            if (backgroundColor != val) { backgroundColor = val; changed = true; }
            
            val = Application.Properties.getValue("DotShape");
            if (dotShape != val) { dotShape = val; changed = true; }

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
        } catch (e) {
            // Fallback defaults
        }
        
        if (changed) {
            version++;
        }
    }
}
}
