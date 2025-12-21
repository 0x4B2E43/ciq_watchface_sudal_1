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
        } catch (e) {
            // Fallback defaults
        }
        
        if (changed) {
            version++;
        }
    }
}
}
