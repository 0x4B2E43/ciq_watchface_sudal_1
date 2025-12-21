import Toybox.Graphics;
import Toybox.Lang;

module Core {
    class HeartRateElement {
        private var _renderer as BaseRenderer;
        private var _dataManager as DataManager;
        
        private var _lastHr as Number = -1;
        private var _cachedStr as String = "";
        
        function initialize(renderer as BaseRenderer, dataManager as DataManager) {
            _renderer = renderer;
            _dataManager = dataManager;
        }

    function getHeight() as Number {
        return _renderer.getHeight(:medium);
    }

    function draw(dc as Dc, rightX as Number, y as Number) as Void {
        var currentHr = _dataManager.heartRate;
        if (currentHr != _lastHr) {
            _cachedStr = "^ " + currentHr.format("%d");
            _lastHr = currentHr;
        }
        
        var hrWidth = _renderer.getTextWidth(_cachedStr, :medium);
        var x = rightX - hrWidth;
        _renderer.drawText(dc, x, y, _cachedStr, :medium);
    }
}
}
