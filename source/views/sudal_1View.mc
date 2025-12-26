import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Core;

class sudal_1View extends WatchUi.WatchFace {

    private var _dataManager as Core.DataManager?;

    function initialize() {
        WatchFace.initialize();
        _dataManager = Core.DataManager.getInstance();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    function onShow() as Void {
        // Settings are loaded in App.onStart and updated in App.onSettingsChanged
        // No need to reload here
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Update Data
        if (_dataManager != null) {
            _dataManager.update();
        }

        // Call the parent onUpdate function to redraw the layout
        // This will call draw() on our MainLayoutDrawable
        View.onUpdate(dc);
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
        Core.BurnInManager.getInstance().setLowPowerMode(false);
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        Core.BurnInManager.getInstance().setLowPowerMode(true);
        WatchUi.requestUpdate();
    }
}
