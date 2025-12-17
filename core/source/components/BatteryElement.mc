import Toybox.Graphics;
import Toybox.Lang;

module Core {
    class BatteryElement {
        private var _renderer as BaseRenderer;
        private var _dataManager as DataManager;
        
        function initialize(renderer as BaseRenderer, dataManager as DataManager) {
            _renderer = renderer;
            _dataManager = dataManager;
        }

    function getHeight() as Number {
        return _renderer.getHeight(:tiny);
    }

    function draw(dc as Dc, x as Number, y as Number) as Void {
        var batStr = _dataManager.battery.format("%d") + "%";
        _renderer.drawText(dc, x, y, batStr, :tiny);
    }
}
}
