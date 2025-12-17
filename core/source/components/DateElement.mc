import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

module Core {
    class DateElement {
        private var _renderer as BaseRenderer;
        
        function initialize(renderer as BaseRenderer) {
            _renderer = renderer;
        }

    function getHeight() as Number {
        return _renderer.getHeight(:medium);
    }

    function draw(dc as Dc, centerX as Number, centerY as Number) as Void {
        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        var dayName = days[info.day_of_week - 1];
        var dayNum = info.day.format("%02d");
        var dateStr = dayName + " " + dayNum;
        
        _renderer.drawCenteredText(dc, centerX, centerY, dateStr, :medium);
    }
}
}
