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
        return _renderer.getHeight(:small);
    }

    function draw(dc as Dc, centerX as Number, centerY as Number) as Void {
        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        var months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
        
        var dayName = days[info.day_of_week - 1];
        var dayNum = info.day.format("%02d");
        var monthStr = months[info.month - 1];
        var yearNum = info.year.format("%d");
        
        var settings = SettingsManager.getInstance();
        var format = settings.dateFormat;
        var dateStr = "";

        if (format == 0) { // DD MMM YYYY
            dateStr = dayName + " " + dayNum + " " + monthStr + " " + yearNum;
        } else if (format == 1) { // MMM DD YYYY
            dateStr = dayName + " " + monthStr + " " + dayNum + " " + yearNum;
        } else if (format == 2) { // YYYY MMM DD
            dateStr = dayName + " " + yearNum + " " + monthStr + " " + dayNum;
        } else {
            dateStr = dayName + " " + dayNum + " " + monthStr + " " + yearNum;
        }
        
        _renderer.drawCenteredText(dc, centerX, centerY, dateStr, :small);
    }
}
}
