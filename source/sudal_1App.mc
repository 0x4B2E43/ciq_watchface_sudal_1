import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Core;

class sudal_1App extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        Core.SettingsManager.getInstance().loadSettings();
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new sudal_1View() ];
    }

    // Return the settings view and delegate for the app
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [ new OnDeviceSettingsMenu(), new OnDeviceSettingsMenuDelegate() ];
    }

    // New app settings have been received so trigger a UI update
    function onSettingsChanged() as Void {
        // Update cached settings
        if (Core.SettingsManager.INSTANCE != null) {
            Core.SettingsManager.INSTANCE.loadSettings();
        }
        WatchUi.requestUpdate();
    }

}

function getApp() as sudal_1App {
    return Application.getApp() as sudal_1App;
}
