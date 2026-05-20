import Toybox.Lang;

module Core {
    // Tracks low-power (always-on) state. Pixel-shift burn-in protection is
    // handled by Garmin OS on supported devices, so this manager intentionally
    // does NOT apply a manual offset (that would double-shift / cause artifacts).
    class BurnInManager {
        static var INSTANCE as BurnInManager?;

        private var _isLowPower as Boolean = false;

        function initialize() {
        }

        static function getInstance() as BurnInManager {
            if (INSTANCE == null) {
                INSTANCE = new BurnInManager();
            }
            return INSTANCE;
        }

        function setLowPowerMode(isLowPower as Boolean) as Void {
            _isLowPower = isLowPower;
        }

        function isLowPower() as Boolean {
            return _isLowPower;
        }
    }
}
