import Toybox.Graphics;
import Toybox.Lang;

module Core {
    class BatteryElement {
        private var _renderer as BaseRenderer;
        private var _dataManager as DataManager;
        
        private var _lastBat as Float = -1.0;
        private var _cachedStr as String = "";
        
        function initialize(renderer as BaseRenderer, dataManager as DataManager) {
            _renderer = renderer;
            _dataManager = dataManager;
        }

    function getHeight() as Number {
        return _renderer.getHeight(:tiny);
    }

    function draw(dc as Dc, x as Number, y as Number) as Void {
        var currentBat = _dataManager.battery;
        if (currentBat != _lastBat) {
            _cachedStr = currentBat.format("%d") + "%";
            _lastBat = currentBat;
        }
        _renderer.drawText(dc, x, y, _cachedStr, :tiny);
    }
}
}
