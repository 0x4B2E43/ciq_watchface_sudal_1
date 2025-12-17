import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Core;

class Background extends WatchUi.Drawable {

    function initialize() {
        var dictionary = {
            :identifier => "Background"
        };

        Drawable.initialize(dictionary);
    }

    function draw(dc as Dc) as Void {
        // Set the background color then call to clear the screen
        var color = Core.SettingsManager.getInstance().backgroundColor;
        dc.setColor(Graphics.COLOR_TRANSPARENT, color);
        dc.clear();
    }

}
