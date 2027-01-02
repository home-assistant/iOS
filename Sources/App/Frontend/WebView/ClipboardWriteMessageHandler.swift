import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif
@preconcurrency import WebKit

/// WKWebView silently no-ops `navigator.clipboard.writeText` from ingress iframes, and on the Mac from
/// the frontend itself, so this bridge performs the actual pasteboard write and replies afterwards.
/// Deliberately scoped to those — the frontend on iOS and third-party frames keep WebKit's native
/// clipboard behavior.
final class ClipboardWriteMessageHandler: NSObject, WKScriptMessageHandlerWithReply {
    static let messageName = "clipboardWrite"
    static let ingressPathPrefix = "/api/hassio_ingress/"

    /// Where the message handler and `bridgeScript` live. A page could post to a handler in its own world
    /// directly, or fake `navigator.userActivation`; it can reach neither here.
    @MainActor static let contentWorld = WKContentWorld.world(name: messageName)
    private static let requestEventName = "haClipboardWriteRequest"
    private static let replyEventName = "haClipboardWriteReply"

    /// Patches `navigator.clipboard.writeText` in ingress documents, and in the main frame on the Mac,
    /// and falls back to WebKit's implementation when the native write is refused. In insecure contexts
    /// without a Clipboard API, installs a write-only `navigator.clipboard` so ingress pages can still
    /// request a write; the frontend has a fallback of its own there.
    static var userScript: WKUserScript {
        WKUserScript(
            source: """
            (function() {
                "use strict";
                const isIngress = window.location.pathname.startsWith("\(ingressPathPrefix)");
                const isPatchedMainFrame = \(Current.isCatalyst) && window === window.top;
                if (!isIngress && !isPatchedMainFrame) { return; }
                let lastID = 0;
                const nativeWrite = function(text) {
                    return new Promise(function(resolve, reject) {
                        const id = ++lastID;
                        const onReply = function(event) {
                            const reply = JSON.parse(event.detail);
                            if (reply.id !== id) { return; }
                            window.removeEventListener("\(replyEventName)", onReply);
                            if (reply.error) { reject(new Error(reply.error)); } else { resolve(); }
                        };
                        const request = new CustomEvent("\(requestEventName)", {
                            detail: JSON.stringify({ id: id, text: String(text) }),
                            cancelable: true,
                        });
                        window.addEventListener("\(replyEventName)", onReply);
                        // The bridge cancels the requests it takes on.
                        if (window.dispatchEvent(request)) {
                            window.removeEventListener("\(replyEventName)", onReply);
                            reject(new DOMException("User activation is required", "NotAllowedError"));
                        }
                    });
                };
                const clipboard = navigator.clipboard;
                if (clipboard) {
                    const original = typeof clipboard.writeText === "function"
                        ? clipboard.writeText.bind(clipboard) : null;
                    const patched = function(text) {
                        return nativeWrite(text).catch(function(error) {
                            return original ? original(text) : Promise.reject(error);
                        });
                    };
                    try {
                        Object.defineProperty(clipboard, "writeText", {
                            value: patched,
                            configurable: true,
                            writable: true,
                        });
                    } catch (error) { /* keep WebKit's implementation */ }
                } else if (isIngress) {
                    try {
                        Object.defineProperty(navigator, "clipboard", {
                            value: { writeText: nativeWrite },
                            configurable: true,
                        });
                    } catch (error) { /* leave the page without a Clipboard API */ }
                }
            })();
            """,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: false
        )
    }

    /// Passes the page's requests on to the message handler, but only while the user is interacting with
    /// the page.
    @MainActor static var bridgeScript: WKUserScript {
        WKUserScript(
            source: """
            (function() {
                "use strict";
                window.addEventListener("\(requestEventName)", function(event) {
                    if (!navigator.userActivation || !navigator.userActivation.isActive) { return; }
                    const request = JSON.parse(event.detail);
                    event.preventDefault();
                    const reply = function(error) {
                        window.dispatchEvent(new CustomEvent("\(replyEventName)", {
                            detail: JSON.stringify({ id: request.id, error: error }),
                        }));
                    };
                    window.webkit.messageHandlers.\(messageName).postMessage({ text: request.text }).then(
                        function() { reply(null); },
                        function(error) { reply(String(error)); }
                    );
                });
            })();
            """,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: false,
            in: contentWorld
        )
    }

    private let server: Server
    private let writeToPasteboard: (String) -> Void

    init(server: Server, writeToPasteboard: @escaping (String) -> Void = { UIPasteboard.general.string = $0 }) {
        self.server = server
        self.writeToPasteboard = writeToPasteboard
        super.init()
    }

    /// Adds the handler and the two scripts that lead to it.
    @MainActor func install(in userContentController: WKUserContentController) {
        userContentController.addScriptMessageHandler(self, contentWorld: Self.contentWorld, name: Self.messageName)
        userContentController.addUserScript(Self.bridgeScript)
        userContentController.addUserScript(Self.userScript)
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping (Any?, String?) -> Void
    ) {
        handleMessage(
            body: message.body,
            requestURL: message.frameInfo.request.url,
            isMainFrame: message.frameInfo.isMainFrame,
            scheme: message.frameInfo.securityOrigin.protocol,
            host: message.frameInfo.securityOrigin.host,
            port: message.frameInfo.securityOrigin.port,
            replyHandler: replyHandler
        )
    }

    func handleMessage(
        body: Any,
        requestURL: URL?,
        isMainFrame: Bool = false,
        scheme: String,
        host: String,
        port: Int,
        replyHandler: @escaping (Any?, String?) -> Void
    ) {
        guard Self.isIngressURL(requestURL) || (Current.isCatalyst && isMainFrame),
              shouldAllowMessage(scheme: scheme, host: host, port: port) else {
            replyHandler(nil, "Origin or path is not allowed to write to the clipboard")
            return
        }

        guard let body = body as? [String: Any] else {
            Current.Log.error("clipboardWrite message with unexpected body type: \(type(of: body))")
            replyHandler(nil, "Malformed clipboard message")
            return
        }

        guard let text = body["text"] as? String else {
            Current.Log.error("clipboardWrite message is missing a string text field")
            replyHandler(nil, "Malformed clipboard message")
            return
        }

        let writeAndReply = {
            self.writeToPasteboard(text)
            replyHandler(nil, nil)
        }
        if Thread.isMainThread {
            writeAndReply()
        } else {
            DispatchQueue.main.sync(execute: writeAndReply)
        }
    }

    static func isIngressURL(_ url: URL?) -> Bool {
        url?.path.hasPrefix(ingressPathPrefix) == true
    }

    func shouldAllowMessage(scheme: String, host: String, port: Int) -> Bool {
        ServerOriginValidator(server: server).isAllowedOrigin(scheme: scheme, host: host, port: port)
    }
}
