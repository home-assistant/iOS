import SwiftUI
import WebKit

/// The web view of a web frame, as a SwiftUI view. The frame's model owns it.
struct NativeHomeWebView: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView {
        webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

#Preview {
    NativeHomeWebView(webView: WKWebView())
}
