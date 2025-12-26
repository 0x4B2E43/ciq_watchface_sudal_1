import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Lang;
import Core;

class ColorIcon extends WatchUi.Drawable {
    private var _color as Number;

    function initialize(color as Number) {
        Drawable.initialize({});
        _color = color;
    }

    function draw(dc as Graphics.Dc) as Void {
        dc.setColor(_color, _color);
        dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());
    }
}

class OnDeviceSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title=>"Settings"});
        
        // Foreground Color
        addItem(new WatchUi.MenuItem("Global Color", null, "color", null));
        
        // Icon Colors Submenu
        addItem(new WatchUi.MenuItem("Icon Colors", null, "icon_colors", null));
        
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
            // Global Foreground Color
            WatchUi.pushView(new ColorMenu("ForegroundColor"), new ColorMenuDelegate("ForegroundColor"), WatchUi.SLIDE_LEFT);
        } else if (id.equals("icon_colors")) {
            WatchUi.pushView(new IconPositionMenu(), new IconPositionMenuDelegate(), WatchUi.SLIDE_LEFT);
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

class IconPositionMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title=>"Icon Pos"});
        addItem(new WatchUi.MenuItem("Top Left", null, "IconColorTopLeft", null));
        addItem(new WatchUi.MenuItem("Top Center", null, "IconColorTopCenter", null));
        addItem(new WatchUi.MenuItem("Top Right", null, "IconColorTopRight", null));
        addItem(new WatchUi.MenuItem("Bottom Left", null, "IconColorBottomLeft", null));
        addItem(new WatchUi.MenuItem("Bottom Center", null, "IconColorBottomCenter", null));
        addItem(new WatchUi.MenuItem("Bottom Right", null, "IconColorBottomRight", null));
    }
}

class IconPositionMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var key = item.getId() as String; // e.g. "IconColorTopLeft"
        WatchUi.pushView(new ColorMenu(key), new ColorMenuDelegate(key), WatchUi.SLIDE_LEFT);
    }
}

class ColorMenu extends WatchUi.Menu2 {
    private var _key as String;
    
    function initialize(key as String) {
        Menu2.initialize({:title=>"Select Color"});
        _key = key;
        
        // Add "Default" option for Icon Colors
        if (!_key.equals("ForegroundColor")) {
             addItem(new WatchUi.MenuItem("Default", null, -1, null));
        }
        
        // Add Colors with Icons
        addColorItem("White", 0xFFFFFF);
        addColorItem("Haze Blue", 0x6A8493);
        addColorItem("Sage Green", 0x8FA691);
        addColorItem("Dusty Rose", 0xBC8F8F);
        addColorItem("Ochre", 0xD4C4A8);
        addColorItem("Lavender", 0xB6A6CA);
        addColorItem("Warm Grey", 0xA9A9A9);
    }
    
    function addColorItem(label as String, color as Number) as Void {
        addItem(new WatchUi.MenuItem(label, null, color, {:icon=>new ColorIcon(color)}));
    }
}

class ColorMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _key as String;

    function initialize(key as String) {
        Menu2InputDelegate.initialize();
        _key = key;
    }

    function onSelect(item) {
        var color = item.getId();
        Core.SettingsManager.getInstance().setAndSaveValue(_key, color);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
