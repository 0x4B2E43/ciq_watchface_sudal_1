import Toybox.Graphics;
import Toybox.Lang;

module Core {
    class HeartRateElement {
        private var _renderer as BaseRenderer;
        private var _dataManager as DataManager;
        
        function initialize(renderer as BaseRenderer, dataManager as DataManager) {
            _renderer = renderer;
            _dataManager = dataManager;
        }

    function getHeight() as Number {
        return _renderer.getHeight(:small);
    }

    function draw(dc as Dc, rightX as Number, y as Number) as Void {
        var hrStr = _dataManager.heartRate.format("%d");
        var hrWidth = _renderer.getTextWidth(hrStr, :small);
        var x = rightX - hrWidth;
        _renderer.drawText(dc, x, y, hrStr, :small);
    }
}
}
