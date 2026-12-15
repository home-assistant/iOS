import Foundation

enum WebViewJavascriptCommands {
    static var searchEntitiesKeyEvent = keyDownEvent(key: "e", code: "KeyE", keyCode: 69)
    static var quickSearchKeyEvent = keyDownEvent(key: "k", code: "KeyK", keyCode: 75, metaKey: true)
    static var searchDevicesKeyEvent = keyDownEvent(key: "d", code: "KeyD", keyCode: 68)
    static var searchCommandsKeyEvent = keyDownEvent(key: "c", code: "KeyC", keyCode: 67)
    static var assistKeyEvent = keyDownEvent(key: "a", code: "KeyA", keyCode: 65)

    static let frontendRenderedProbe = """
    (function() {
        var frontend = document.querySelector('home-assistant');
        if (frontend && frontend.shadowRoot && frontend.shadowRoot.firstElementChild) {
            return true;
        }
        var body = document.body;
        if (!body) {
            return false;
        }
        if ((body.innerText || '').trim().length > 0) {
            return true;
        }
        return body.querySelector('img, svg, canvas, video, input, button, a, iframe, embed, object') !== null;
    })();
    """

    static let closeNotificationDrawerIfOpen = """
    (function() {
        var frontend = document.querySelector('home-assistant');
        var drawer = frontend && frontend.shadowRoot ? frontend.shadowRoot.querySelector('notification-drawer') : null;
        if (!drawer || !drawer.shadowRoot || !drawer.shadowRoot.querySelector('ha-drawer[open]')) {
            return false;
        }
        if (typeof drawer.closeDialog !== 'function') {
            return false;
        }
        drawer.closeDialog();
        return true;
    })();
    """

    /// Whether the frontend has something up that a native view over it has to make room for: a
    /// dialog, or a dashboard in edit mode. Most dialogs push a history entry naming them; the
    /// quick bar does not, so it is asked itself.
    static let isFrontendDialogOpen = """
    (function() {
        if (window.location.search.indexOf('edit=1') !== -1) {
            return true;
        }
        if (window.history.state && window.history.state.dialog) {
            return true;
        }
        var frontend = document.querySelector('home-assistant');
        var quickBar = frontend && frontend.shadowRoot ? frontend.shadowRoot.querySelector('ha-quick-bar') : null;
        return !!(quickBar && (quickBar._open || quickBar._opened));
    })();
    """

    /// Opens the home panel's own editor for the page it is on: the area's on an area view, the
    /// overview's otherwise. The frontend only offers these from its overflow menu, which has no
    /// address to navigate to, so the panel element is asked directly. False when the panel or its
    /// editor cannot be found, which is what a frontend that renamed them looks like.
    static let editHomePanel = """
    (function() {
        function find(node, tag, depth) {
            if (!node || depth > 14) {
                return null;
            }
            if (node.localName === tag) {
                return node;
            }
            var children = [];
            if (node.shadowRoot) {
                children = children.concat(Array.prototype.slice.call(node.shadowRoot.children));
            }
            if (node.children) {
                children = children.concat(Array.prototype.slice.call(node.children));
            }
            for (var index = 0; index < children.length; index++) {
                var found = find(children[index], tag, depth + 1);
                if (found) {
                    return found;
                }
            }
            return null;
        }
        var panel = find(document.querySelector('home-assistant'), 'ha-panel-home', 0);
        if (!panel) {
            return false;
        }
        var view = window.location.pathname.split('/')[2] || '';
        var edit = view.indexOf('areas-') === 0 ? panel._editArea : panel._editHome;
        if (typeof edit !== 'function') {
            return false;
        }
        edit.call(panel);
        return true;
    })();
    """

    private static func keyDownEvent(key: String, code: String, keyCode: Int, metaKey: Bool = false) -> String {
        """
        var event = new KeyboardEvent('keydown', {
            key: '\(key)',
            code: '\(code)',
            keyCode: \(keyCode),
            which: \(keyCode),
            metaKey: \(metaKey),
            bubbles: true,
            cancelable: true
        });
        (document.body || document.documentElement || document).dispatchEvent(event);
        """
    }
}
