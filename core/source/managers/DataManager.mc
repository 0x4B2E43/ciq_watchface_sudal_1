import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;
import Toybox.SensorHistory;
import Toybox.UserProfile;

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
    
    // --- Goals ---
    public var stepGoal as Number = 1; // Avoid divide by zero
    public var floorsClimbedGoal as Number = 1;
    public var activeMinutesWeekGoal as Number = 1;
    
    // --- Advanced Health ---
    public var pulseOx as Number = 0;
    public var bodyBattery as Number = 0;
    public var vo2Max as Number = 0;
    public var hrvStatus as Number = 0;
    public var stress as Number = 0;

    // --- Environment ---
    public var temperature as Float?; // Ambient temperature (Weather)
    public var pressure as Float?;
    public var humidity as Float?;
    public var windSpeed as Float?;

    // --- System & Device ---
    public var battery as Float = 0.0f;
    public var batteryInDays as Number = 0;
    public var isCharging as Boolean = false;
    public var notificationCount as Number = 0;
    public var alarmCount as Number = 0;
    public var phoneConnected as Boolean = false;

    // --- Time & Date ---
    public var dateString as String = "";

    // --- Debug Switch ---
    private const DEBUG = false;

    // --- Update Frequency Configuration (ms) ---
    private const FREQ_FAST = 1000;         // 1 sec (Steps)
    private const FREQ_NORMAL = 5000;       // 5 sec (Battery, System)
    private const FREQ_SLOW = 60000;        // 1 min (Weather, History)

    private var _lastFastUpdate as Number = 0;
    private var _lastNormalUpdate as Number = 0;
    private var _lastSlowUpdate as Number = 0;

    function initialize() {
        // Initialize battery data immediately
        updateSystemStats();
    }

    static function getInstance() as DataManager {
        if (INSTANCE == null) {
            INSTANCE = new DataManager();
        }
        return INSTANCE;
    }

    // Update all data. Call this from View.onUpdate().
    function update() as Void {
        var now = System.getTimer();

        // 1. Realtime (Always)
        updateActivityInfo(); // HR, Altitude

        // 2. Fast (1 sec)
        if (shouldUpdate(now, _lastFastUpdate, FREQ_FAST)) {
            updateActivityMonitor(); // Steps, Calories
            _lastFastUpdate = now;
        }

        // 3. Normal (5 sec)
        if (shouldUpdate(now, _lastNormalUpdate, FREQ_NORMAL)) {
            updateSystemStats(); // Battery, Notifications
            updateDate();
            _lastNormalUpdate = now;
        }

        // 4. Slow (1 min)
        if (shouldUpdate(now, _lastSlowUpdate, FREQ_SLOW)) {
            updateWeather();
            updateSensorHistory();
            updateUserProfile();
            _lastSlowUpdate = now;
        }
    }

    private function shouldUpdate(now as Number, lastUpdate as Number, interval as Number) as Boolean {
        // Handle first run (0), timer wrap-around (now < last), or interval elapsed
        return (lastUpdate == 0) || (now < lastUpdate) || ((now - lastUpdate) >= interval);
    }

    // Helper to get SensorHistory (Stress, Body Battery, Pulse Ox)
    private function updateSensorHistory() as Void {
        if (DEBUG) { System.println("--- Sensor History ---"); }
        // Body Battery
        if ((Toybox has :SensorHistory) && (Toybox.SensorHistory has :getBodyBatteryHistory)) {
            var bbIter = Toybox.SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            if (bbIter != null) {
                var sample = bbIter.next();
                if (sample != null && sample.data != null) {
                    bodyBattery = sample.data.toNumber();
                    if (DEBUG) { System.println("BodyBattery: " + bodyBattery); }
                }
            }
        }
        
        // Stress
        if ((Toybox has :SensorHistory) && (Toybox.SensorHistory has :getStressHistory)) {
            var stressIter = Toybox.SensorHistory.getStressHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            if (stressIter != null) {
                var sample = stressIter.next();
                if (sample != null && sample.data != null) {
                    stress = sample.data.toNumber();
                    if (DEBUG) { System.println("Stress: " + stress); }
                }
            }
        }
        
        // Pulse Ox
        if ((Toybox has :SensorHistory) && (Toybox.SensorHistory has :getOxygenSaturationHistory)) {
            var oxIter = Toybox.SensorHistory.getOxygenSaturationHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            if (oxIter != null) {
                var sample = oxIter.next();
                if (sample != null && sample.data != null) {
                    pulseOx = sample.data.toNumber();
                    if (DEBUG) { System.println("PulseOx: " + pulseOx); }
                }
            }
        }
        if (DEBUG) { System.println("----------------------"); }
        
        // HRV Status (If available)
        // Note: getHeartRateVariabilityStatusHistory is available since API 4.1.0
        // We use a safe check, but if the compiler complains, we might need to exclude it for some devices.
        if ((Toybox has :SensorHistory) && (Toybox.SensorHistory has :getHeartRateVariabilityStatusHistory)) {
             // var hrvIter = Toybox.SensorHistory.getHeartRateVariabilityStatusHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
             // if (hrvIter != null) {
             //    var sample = hrvIter.next();
             //    if (sample != null && sample.data != null) {
             //        hrvStatus = sample.data.toNumber();
             //    }
             // }
        }
    }

    // Helper to get UserProfile (VO2 Max)
    private function updateUserProfile() as Void {
        if (!(Toybox has :UserProfile)) { return; }
        var profile = UserProfile.getProfile();
        if (profile != null) {
            if (profile.vo2maxRunning != null) {
                vo2Max = profile.vo2maxRunning.toNumber();
            } else if (profile.vo2maxCycling != null) {
                vo2Max = profile.vo2maxCycling.toNumber();
            }
        }
    }

    // Helper to get Activity.Info (Heart Rate, Altitude, Pressure)
    private function updateActivityInfo() as Void {
        var info = Activity.getActivityInfo();
        if (info == null) { return; }

        // --- DEBUG START ---
        if (DEBUG) {
            System.println("--- Activity.Info ---");
            if (info.currentHeartRate != null) { System.println("HR: " + info.currentHeartRate); }
            if (info has :ambientPressure && info.ambientPressure != null) { System.println("Pressure: " + info.ambientPressure); }
            if (info has :currentSpeed && info.currentSpeed != null) { System.println("Speed: " + info.currentSpeed); }
            if (info has :currentCadence && info.currentCadence != null) { System.println("Cadence: " + info.currentCadence); }
            System.println("---------------------");
        }
        // --- DEBUG END ---

        if (info.currentHeartRate != null) { heartRate = info.currentHeartRate; } else { heartRate = 0; }
        
        // Check if the device supports ambientPressure using 'has' operator
        // This makes the code safe for devices that don't support this feature
        if (info has :ambientPressure) {
            var p = info.ambientPressure;
            if (p != null) { pressure = p; }
        }
    }

    // Helper to get ActivityMonitor.Info (Steps, Calories, Distance, Floors)
    private function updateActivityMonitor() as Void {
        var info = ActivityMonitor.getInfo();
        
        // --- DEBUG START ---
        if (DEBUG) {
            System.println("--- ActivityMonitor.Info ---");
            if (info has :steps) { System.println("steps: " + info.steps); }
            if (info has :stepGoal) { System.println("stepGoal: " + info.stepGoal); }
            if (info has :calories) { System.println("calories: " + info.calories); }
            if (info has :distance) { System.println("distance: " + info.distance); }
            if (info has :floorsClimbed) { System.println("floorsClimbed: " + info.floorsClimbed); }
            if (info has :floorsDescended) { System.println("floorsDescended: " + info.floorsDescended); }
            if (info has :floorsClimbedGoal) { System.println("floorsClimbedGoal: " + info.floorsClimbedGoal); }
            if (info has :moveBarLevel) { System.println("moveBarLevel: " + info.moveBarLevel); }
            if (info has :activeMinutesDay && info.activeMinutesDay != null) { 
                System.println("activeMinutesDay.total: " + info.activeMinutesDay.total);
                System.println("activeMinutesDay.moderate: " + info.activeMinutesDay.moderate);
                System.println("activeMinutesDay.vigorous: " + info.activeMinutesDay.vigorous);
            }
            if (info has :activeMinutesWeek && info.activeMinutesWeek != null) { 
                System.println("activeMinutesWeek.total: " + info.activeMinutesWeek.total);
                System.println("activeMinutesWeek.moderate: " + info.activeMinutesWeek.moderate);
                System.println("activeMinutesWeek.vigorous: " + info.activeMinutesWeek.vigorous);
            }
            if (info has :activeMinutesWeekGoal) { System.println("activeMinutesWeekGoal: " + info.activeMinutesWeekGoal); }
            System.println("----------------------------");
        }
        // --- DEBUG END ---

        if (info has :steps && info.steps != null) { steps = info.steps; }
        if (info has :calories && info.calories != null) { calories = info.calories; }
        if (info has :distance && info.distance != null) { distance = info.distance / 100.0f; } // cm to meters
        if (info has :floorsClimbed && info.floorsClimbed != null) { floorsClimbed = info.floorsClimbed; }
        if (info has :activeMinutesDay && info.activeMinutesDay != null) { activeMinutesDay = info.activeMinutesDay.total; }
        
        // Goals
        if (info has :stepGoal && info.stepGoal != null) { stepGoal = info.stepGoal; }
        if (info has :floorsClimbedGoal && info.floorsClimbedGoal != null) { floorsClimbedGoal = info.floorsClimbedGoal; }
        if (info has :activeMinutesWeekGoal && info.activeMinutesWeekGoal != null) { activeMinutesWeekGoal = info.activeMinutesWeekGoal; }
    }

    // Helper to get Weather (Temperature, Humidity, Wind)
    private function updateWeather() as Void {
        var conditions = Weather.getCurrentConditions();
        if (conditions == null) { return; }

        // --- DEBUG START ---
        if (DEBUG) {
            System.println("--- Weather ---");
            if (conditions.temperature != null) { System.println("Temp: " + conditions.temperature); }
            if (conditions.feelsLikeTemperature != null) { System.println("FeelsLike: " + conditions.feelsLikeTemperature); }
            if (conditions.relativeHumidity != null) { System.println("Humidity: " + conditions.relativeHumidity); }
            if (conditions.windSpeed != null) { System.println("WindSpeed: " + conditions.windSpeed); }
            if (conditions.windBearing != null) { System.println("WindBearing: " + conditions.windBearing); }
            if (conditions.precipitationChance != null) { System.println("PrecipChance: " + conditions.precipitationChance); }
            if (conditions.condition != null) { System.println("Condition: " + conditions.condition); }
            System.println("---------------");
        }
        // --- DEBUG END ---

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
            
            // Battery in days (if available - API 3.2.0+)
            // Use reflection to check if batteryInDays exists
            var statsDict = stats as Object;
            if (statsDict has :batteryInDays) {
                var bid = statsDict.batteryInDays;
                if (bid != null) {
                    batteryInDays = (bid as Float).toNumber();
                }
            }
            
            // --- DEBUG START ---
            if (DEBUG) {
                System.println("--- System Stats ---");
                System.println("Battery: " + stats.battery);
                System.println("Charging: " + stats.charging);
                System.println("BatteryInDays: " + batteryInDays);
                if (stats has :solarIntensity && stats.solarIntensity != null) { System.println("Solar: " + stats.solarIntensity); }
            }
            // --- DEBUG END ---
        }

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings != null) {
            notificationCount = deviceSettings.notificationCount;
            alarmCount = deviceSettings.alarmCount;
            phoneConnected = deviceSettings.phoneConnected;
            
            // --- DEBUG START ---
            if (DEBUG) {
                System.println("Notif: " + deviceSettings.notificationCount);
                System.println("Alarm: " + deviceSettings.alarmCount);
                System.println("Phone: " + deviceSettings.phoneConnected);
                if (deviceSettings has :doNotDisturb) { System.println("DND: " + deviceSettings.doNotDisturb); }
                System.println("--------------------");
            }
            // --- DEBUG END ---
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

    // ============================================
    // getFormattedValue - Unified Data Formatting
    // ============================================
    // See Core.DataFieldType for the id->meaning mapping.
    function getFormattedValue(dataType as Number, batteryMode as Number) as String {
        if (dataType == DataFieldType.BATTERY) {
            if (batteryMode == BatteryMode.DAYS) {
                return batteryInDays.format("%03dD"); // literal 'D' in format string, no concat temporary
            }
            return battery.format("%03d%%"); // '%%' -> literal '%', avoids concat temporary
        }
        else if (dataType == DataFieldType.STEPS) { return steps.format("%03d"); }
        else if (dataType == DataFieldType.CALORIES) { return calories.format("%03d"); }
        else if (dataType == DataFieldType.HEART_RATE) { return heartRate.format("%03d"); }
        else if (dataType == DataFieldType.NONE) { return ""; } // None renders nothing (previously leaked active-minutes)
        else if (dataType == DataFieldType.PRESSURE) {
            if (pressure != null) {
                return (pressure / 100).format("%d");
            }
            return "--";
        }
        else if (dataType == DataFieldType.PULSE_OX) { return pulseOx.format("%d"); }
        else if (dataType == DataFieldType.BODY_BATTERY) { return bodyBattery.format("%d"); }
        else if (dataType == DataFieldType.VO2_MAX) { return vo2Max.format("%d"); }
        else if (dataType == DataFieldType.HRV) { return hrvStatus.format("%d"); }
        else if (dataType == DataFieldType.STRESS) { return stress.format("%d"); }
        else if (dataType == DataFieldType.FLOORS) { return floorsClimbed.format("%d"); }

        return "";
    }
}
}
