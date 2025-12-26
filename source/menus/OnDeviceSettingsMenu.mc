import Toybox.WatchUi;
import Toybox.Graphics;
import Core;

class OnDeviceSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title=>"Settings"});
        
        // Foreground Color
        addItem(new WatchUi.MenuItem("Color", null, "color", null));
        
        // Dot Shape
        var currentShape = Core.SettingsManager.getInstance().dotShape;
        var shapeLabel = (currentShape == 0) ? "Circle" : "Square";
        addItem(new WatchUi.MenuItem("Shape", shapeLabel, "shape", null));
    }
}

class OnDeviceSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var id = item.getId();
        if (id.equals("color")) {
            WatchUi.pushView(new ColorMenu(), new ColorMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id.equals("shape")) {
            // Toggle Shape
            var currentShape = Core.SettingsManager.getInstance().dotShape;
            var newShape = (currentShape == 0) ? 1 : 0; // Toggle 0/1
            Core.SettingsManager.getInstance().setAndSaveValue("DotShape", newShape);
            
            // Update Label
            var shapeLabel = (newShape == 0) ? "Circle" : "Square";
            item.setSubLabel(shapeLabel);
        }
    }
}

class ColorMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title=>"Color"});
        addItem(new WatchUi.MenuItem("White", null, 0xFFFFFF, null));
        addItem(new WatchUi.MenuItem("Red", null, 0xFF0000, null));
        addItem(new WatchUi.MenuItem("Orange", null, 0xFFA500, null));
        addItem(new WatchUi.MenuItem("Yellow", null, 0xFFFF00, null));
        addItem(new WatchUi.MenuItem("Green", null, 0x00FF00, null));
        addItem(new WatchUi.MenuItem("Blue", null, 0x0000FF, null));
        addItem(new WatchUi.MenuItem("Purple", null, 0x800080, null));
        addItem(new WatchUi.MenuItem("Pink", null, 0xFFC0CB, null));
    }
}

class ColorMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var color = item.getId();
        Core.SettingsManager.getInstance().setAndSaveValue("ForegroundColor", color);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
