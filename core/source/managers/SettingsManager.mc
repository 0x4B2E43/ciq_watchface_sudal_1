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
        var deviceSettings = System.getDeviceSettings();
        is24Hour = deviceSettings.is24Hour;

        // Read Properties (This operation is slow, so do it only when changed).
        try {
            useMilitaryFormat = Application.Properties.getValue("UseMilitaryFormat");
            foregroundColor = Application.Properties.getValue("ForegroundColor");
            backgroundColor = Application.Properties.getValue("BackgroundColor");
            dotShape = Application.Properties.getValue("DotShape");
        } catch (e) {
            // Fallback defaults
        }
    }
}
}
