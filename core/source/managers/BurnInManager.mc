import Toybox.Math;
import Toybox.System;
import Toybox.Lang;

module Core {
    class BurnInManager {
        static var INSTANCE as BurnInManager?;
        
        private var _isLowPower as Boolean = false;
        private var _offsetX as Number = 0;
        private var _offsetY as Number = 0;
        
        // Configuration
        private const MAX_OFFSET = 5; // +/- 5 pixels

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
            if (!_isLowPower) {
                resetOffsets();
            }
        }

        function isLowPower() as Boolean {
            return _isLowPower;
        }

        // Should be called before drawing in Low Power Mode
        function updateOffsets() as Void {
            if (_isLowPower) {
                // Generate random offset between -MAX_OFFSET and +MAX_OFFSET
                // Math.rand() % 11 -> 0..10. -5 -> -5..5.
                var range = (MAX_OFFSET * 2) + 1;
                _offsetX = (Math.rand() % range) - MAX_OFFSET;
                _offsetY = (Math.rand() % range) - MAX_OFFSET;
            } else {
                resetOffsets();
            }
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
