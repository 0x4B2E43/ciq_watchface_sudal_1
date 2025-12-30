import Toybox.Math;
import Toybox.System;
import Toybox.Lang;

module Core {
    class BurnInManager {
        static var INSTANCE as BurnInManager?;
        
        private var _isLowPower as Boolean = false;
        private var _offsetX as Number = 0;
        private var _offsetY as Number = 0;
        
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
            resetOffsets();
        }

        function isLowPower() as Boolean {
            return _isLowPower;
        }

        // Should be called before drawing in Low Power Mode
        function updateOffsets() as Void {
            // Garmin OS handles burn-in protection (pixel shifting) automatically on supported devices.
            // We disable manual shifting to avoid double-shifting or visual artifacts.
            resetOffsets();
        }

        function getOffsets() as [Number, Number] {
            return [_offsetX, _offsetY];
        }

        private function resetOffsets() as Void {
            _offsetX = 0;
            _offsetY = 0;
        }
    }
}
