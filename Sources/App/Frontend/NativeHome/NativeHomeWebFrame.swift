import Shared
import SwiftUI

/// A page that is somebody else's and stays a web page, shown where the native home is asked for
/// it: a site framed in a dashboard's card or put in the sidebar, the interface of an add-on.
///
/// These can never be drawn natively, so they are the one thing the native home shows in a web
/// view. Nothing of the frontend is loaded: the server's own pages are native or said to be
/// missing.
struct NativeHomeWebFrame: View {
    @StateObject private var model: NativeHomeWebFrameModel

    init(server: Server, source: NativeHomeWebSource, onOpenExternal: @escaping (URL) -> Void) {
        _model = StateObject(wrappedValue: NativeHomeWebFrameModel(
            server: server,
            source: source,
            onOpenExternal: onOpenExternal
        ))
    }

    var body: some View {
        ZStack {
            NativeHomeWebView(webView: model.webView)
                .opacity(model.phase == .loaded ? 1 : 0)
            switch model.phase {
            case .loading:
                ProgressView()
            case .loaded:
                EmptyView()
            case let .failed(message, canRetry):
                HAWebFrameError(
                    title: L10n.NativeHome.Web.Error.title,
                    message: message,
                    retryTitle: canRetry ? FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain : nil
                ) {
                    Task {
                        await model.load()
                    }
                }
            }
        }
        .task {
            await model.load()
        }
        .onDisappear {
            model.stop()
        }
    }
}

#Preview {
    NativeHomeWebFrame(server: ServerFixture.standard, source: .address("https://www.home-assistant.io")) { _ in }
}
