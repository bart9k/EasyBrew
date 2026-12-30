import Toybox.Lang;
import Toybox.WatchUi;

// Texts from the resources. They are kept in memory, loading them on every redraw is slow.
module Texts {
    var _loaded as Dictionary<ResourceId, String> = {} as Dictionary<ResourceId, String>;

    function get(id as ResourceId) as String {
        var text = _loaded[id];
        if (text == null) {
            text = WatchUi.loadResource(id) as String;
            _loaded[id] = text;
        }
        return text;
    }
}
