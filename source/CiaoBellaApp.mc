import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class CiaoBellaApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
        Config.load();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [ initialView() ];
    }

    function onSettingsChanged() as Void {
        Config.load();
        WatchUi.requestUpdate();
    }
}

(:nogallery)
function initialView() as WatchUi.Views {
    return new CiaoBellaView();
}

// gallery.jungle swaps the face for a sheet of every glyph and icon.
(:gallery)
function initialView() as WatchUi.Views {
    return new GalleryView();
}
