import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class CiaoBellaApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
        Config.load();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [ new CiaoBellaView() ];
    }

    function onSettingsChanged() as Void {
        Config.load();
        WatchUi.requestUpdate();
    }
}
