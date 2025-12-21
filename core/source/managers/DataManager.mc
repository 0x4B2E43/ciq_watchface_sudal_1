import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

module Core {
    class DataManager {
        static var INSTANCE as DataManager?;

        // --- Health & Fitness ---
        public var heartRate as Number = 0;
    public var steps as Number = 0;
    public var calories as Number = 0;
    public var distance as Float = 0.0f; // Meters
    public var floorsClimbed as Number = 0;
    public var activeMinutesDay as Number = 0;

    // --- Environment ---
    public var altitude as Float = 0.0f;
    public var temperature as Float?; // Ambient temperature (Weather)
    public var pressure as Float?;
    public var humidity as Float?;
    public var windSpeed as Float?;

    // --- System & Device ---
    public var battery as Float = 0.0f;
    public var isCharging as Boolean = false;
    public var notificationCount as Number = 0;
    public var alarmCount as Number = 0;
    public var phoneConnected as Boolean = false;

    // --- Time & Date ---
    public var dateString as String = "";

    private var _lastSlowUpdate as Number = 0;
    private const SLOW_UPDATE_INTERVAL_MS = 5000; // 5 seconds

    function initialize() {
    }

    static function getInstance() as DataManager {
        if (INSTANCE == null) {
            INSTANCE = new DataManager();
        }
        return INSTANCE;
    }

    // Update all data. Call this from View.onUpdate().
    function update() as Void {
        // High frequency updates (every second in high power mode)
        updateActivityInfo();
        updateActivityMonitor();

        // Low frequency updates (throttled)
        var now = System.getTimer();
        if (_lastSlowUpdate == 0 || now < _lastSlowUpdate || (now - _lastSlowUpdate) > SLOW_UPDATE_INTERVAL_MS) {
            updateWeather();
            updateSystemStats();
            updateDate();
            _lastSlowUpdate = now;
        }
    }

    // Helper to get Activity.Info (Heart Rate, Altitude, Pressure)
    private function updateActivityInfo() as Void {
        var info = Activity.getActivityInfo();
        if (info == null) { return; }

        if (info.currentHeartRate != null) { heartRate = info.currentHeartRate; } else { heartRate = 0; }
        if (info.altitude != null) { altitude = info.altitude; }
        
        // Check if the device supports ambientPressure using 'has' operator
        // This makes the code safe for devices that don't support this feature
        if (info has :ambientPressure) {
            if (info.ambientPressure != null) { pressure = info.ambientPressure; }
        }
    }

    // Helper to get ActivityMonitor.Info (Steps, Calories, Distance, Floors)
    private function updateActivityMonitor() as Void {
        var info = ActivityMonitor.getInfo();
        if (info == null) { return; }

        if (info has :steps && info.steps != null) { steps = info.steps; }
        if (info has :calories && info.calories != null) { calories = info.calories; }
        if (info has :distance && info.distance != null) { distance = info.distance / 100.0f; } // cm to meters
        if (info has :floorsClimbed && info.floorsClimbed != null) { floorsClimbed = info.floorsClimbed; }
        if (info has :activeMinutesDay && info.activeMinutesDay != null) { activeMinutesDay = info.activeMinutesDay.total; }
    }

    // Helper to get Weather (Temperature, Humidity, Wind)
    private function updateWeather() as Void {
        var conditions = Weather.getCurrentConditions();
        if (conditions == null) { return; }

        if (conditions.temperature != null) { temperature = conditions.temperature; }
        if (conditions.relativeHumidity != null) { humidity = conditions.relativeHumidity; }
        if (conditions.windSpeed != null) { windSpeed = conditions.windSpeed; }
    }

    // Helper to get System Stats (Battery, Notifications, Connection)
    private function updateSystemStats() as Void {
        var stats = System.getSystemStats();
        if (stats != null) {
            battery = stats.battery;
            isCharging = stats.charging;
        }

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings != null) {
            notificationCount = deviceSettings.notificationCount;
            alarmCount = deviceSettings.alarmCount;
            phoneConnected = deviceSettings.phoneConnected;
        }
    }

    private function updateDate() as Void {
        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_MEDIUM);
        // Format: "Day, Month Date" e.g., "Wed, Dec 17"
        dateString = Lang.format("$1$, $2$ $3$", [
            info.day_of_week,
            info.month,
            info.day
        ]);
    }
}
}
