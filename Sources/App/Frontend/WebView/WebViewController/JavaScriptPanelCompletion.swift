import Foundation

/// Wraps the completion handler WebKit gives a JavaScript `alert`/`confirm`/`prompt` panel.
///
/// WebKit raises an exception, taking the app down, when that handler is released without being
/// called, which is what happened when the panel's alert was deallocated without any of its buttons
/// being tapped. This calls the handler at most once, and with `fallback` when it is released unused.
final class JavaScriptPanelCompletion<Value> {
    private var handler: ((Value) -> Void)?
    private let fallback: Value

    init(fallback: Value, handler: @escaping (Value) -> Void) {
        self.fallback = fallback
        self.handler = handler
    }

    func callAsFunction(_ value: Value) {
        guard let handler else { return }
        self.handler = nil
        handler(value)
    }

    func callWithFallback() {
        callAsFunction(fallback)
    }

    deinit {
        handler?(fallback)
    }
}
