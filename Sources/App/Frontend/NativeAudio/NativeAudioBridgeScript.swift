import WebKit

enum NativeAudioBridgeScript {
    static var userScript: WKUserScript {
        WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: false)
    }

    static let source = """
    (() => {
      "use strict";
      const handler = window.webkit?.messageHandlers?.nativeAudio;
      if (!handler || window.companionAudio) return;
      const bytes = crypto.getRandomValues(new Uint8Array(16));
      bytes[6] = (bytes[6] & 0x0f) | 0x40;
      bytes[8] = (bytes[8] & 0x3f) | 0x80;
      const hex = Array.from(bytes, b => b.toString(16).padStart(2, "0")).join("");
      const documentID = [
        hex.slice(0, 8), hex.slice(8, 12), hex.slice(12, 16), hex.slice(16, 20), hex.slice(20)
      ].join("-");
      const listeners = new Set();
      const request = async (type, payload = {}) => {
        const reply = await handler.postMessage({ version: 1, type, payload, document_id: documentID });
        if (!reply.success) {
          throw Object.assign(new Error(reply.error.message), { code: reply.error.code });
        }
        return reply.result;
      };
      Object.defineProperty(window, "companionAudio", {
        value: Object.freeze({
          documentID,
          request,
          subscribe(listener) {
            listeners.add(listener);
            return () => listeners.delete(listener);
          }
        })
      });
      window.addEventListener("companion-native-audio-state", event => {
        if (event.detail.document_id !== documentID) return;
        for (const listener of listeners) {
          try { listener(event.detail.state); }
          catch (error) { window.reportError(error); }
        }
      });
      document.addEventListener("visibilitychange", () => {
        if (!document.hidden && listeners.size) {
          request("state").then(state => {
            for (const listener of listeners) listener(state);
          }).catch(error => window.reportError(error));
        }
      });
    })();
    """
}
