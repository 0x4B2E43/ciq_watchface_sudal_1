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
        
        // Data Fields Submenu
        addItem(new WatchUi.MenuItem("Data Fields", null, "data_fields", null));
        
        // Dot Shape
        var currentShape = Core.SettingsManager.getInstance().dotShape;
        var shapeLabel = (currentShape == 0) ? "Circle" : "Square";
        addItem(new WatchUi.MenuItem("Shape", shapeLabel, "shape", null));

        // Show Seconds
        var showSeconds = Core.SettingsManager.getInstance().showSeconds;
        addItem(new WatchUi.ToggleMenuItem("Show Seconds", null, "show_seconds", showSeconds, null));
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
        } else if (id.equals("data_fields")) {
            WatchUi.pushView(new DataFieldsMenu(), new DataFieldsMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id.equals("shape")) {
            // Toggle Shape
            var currentShape = Core.SettingsManager.getInstance().dotShape;
            var newShape = (currentShape == 0) ? 1 : 0; // Toggle 0/1
            Core.SettingsManager.getInstance().setAndSaveValue("DotShape", newShape);
            
            // Update Label
            var shapeLabel = (newShape == 0) ? "Circle" : "Square";
            item.setSubLabel(shapeLabel);
        } else if (id.equals("show_seconds")) {
            // Toggle Show Seconds
            if (item instanceof WatchUi.ToggleMenuItem) {
                var showSeconds = item.isEnabled();
                Core.SettingsManager.getInstance().setAndSaveValue("ShowSeconds", showSeconds);
            }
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

class DataFieldsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title=>"Data Fields"});
        var settings = Core.SettingsManager.getInstance();
        
        addItem(new WatchUi.MenuItem("Top Left", getLabel(settings.dataFieldTopLeft), "DataFieldTopLeft", null));
        addItem(new WatchUi.MenuItem("Top Center", getLabel(settings.dataFieldTopCenter), "DataFieldTopCenter", null));
        addItem(new WatchUi.MenuItem("Top Right", getLabel(settings.dataFieldTopRight), "DataFieldTopRight", null));
        addItem(new WatchUi.MenuItem("Bottom Left", getLabel(settings.dataFieldBottomLeft), "DataFieldBottomLeft", null));
        addItem(new WatchUi.MenuItem("Bottom Center", getLabel(settings.dataFieldBottomCenter), "DataFieldBottomCenter", null));
        addItem(new WatchUi.MenuItem("Bottom Right", getLabel(settings.dataFieldBottomRight), "DataFieldBottomRight", null));
    }
    
    function getLabel(type as Number) as String {
        if (type == 4) { return "None"; }
        else if (type == 0) { return "Battery"; }
        else if (type == 1) { return "Steps"; }
        else if (type == 2) { return "Calories"; }
        else if (type == 3) { return "Heart Rate"; }
        else if (type == 5) { return "Pressure"; }
        else if (type == 7) { return "Pulse Ox"; }
        else if (type == 8) { return "Body Battery"; }
        else if (type == 9) { return "VO2 Max"; }
        else if (type == 10) { return "HRV"; }
        else if (type == 11) { return "Stress"; }
        else if (type == 12) { return "Floors"; }
        return "Unknown";
    }
}

class DataFieldsMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var key = item.getId() as String;
        // Pass the item itself so we can update its label later
        WatchUi.pushView(new DataFieldTypeMenu(key, item), new DataFieldTypeMenuDelegate(key, item), WatchUi.SLIDE_LEFT);
    }
}

class DataFieldTypeMenu extends WatchUi.Menu2 {
    private var _key as String;
    private var _parentItem as MenuItem;

    function initialize(key as String, parentItem as MenuItem) {
        Menu2.initialize({:title=>"Select Type"});
        _key = key;
        _parentItem = parentItem;
        
        // Add Data Types
        addItem(new WatchUi.MenuItem("None", null, 4, null));
        addItem(new WatchUi.MenuItem("Battery", null, 0, null));
        addItem(new WatchUi.MenuItem("Steps", null, 1, null));
        addItem(new WatchUi.MenuItem("Calories", null, 2, null));
        addItem(new WatchUi.MenuItem("Heart Rate", null, 3, null));
        addItem(new WatchUi.MenuItem("Pressure", null, 5, null));
        addItem(new WatchUi.MenuItem("Pulse Ox", null, 7, null));
        addItem(new WatchUi.MenuItem("Body Battery", null, 8, null));
        addItem(new WatchUi.MenuItem("VO2 Max", null, 9, null));
        addItem(new WatchUi.MenuItem("HRV", null, 10, null));
        addItem(new WatchUi.MenuItem("Stress", null, 11, null));
        addItem(new WatchUi.MenuItem("Floors", null, 12, null));
    }
}

class DataFieldTypeMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _key as String;
    private var _parentItem as MenuItem;

    function initialize(key as String, parentItem as MenuItem) {
        Menu2InputDelegate.initialize();
        _key = key;
        _parentItem = parentItem;
    }

    function onSelect(item) {
        var type = item.getId();
        var label = item.getLabel();
        
        // Update Parent Item Label
        _parentItem.setSubLabel(label);
        
        Core.SettingsManager.getInstance().setAndSaveValue(_key, type);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
