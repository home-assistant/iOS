import HADesignSystemKit
import SFSafeSymbols
import Shared
import SwiftUI

/// The frontend's own automation editor, for who prefers it over the native one. It is drawn edge to
/// edge, as the frontend keeps clear of the safe areas itself, or below the status bar where the
/// frontend's own screen is. A handle at the leading edge goes back to the native editor.
struct NativeHomeWebAutomationEditor: View {
    private let server: Server
    private let address: String
    private let onMove: (String) -> Void

    @StateObject private var model: NativeHomeWebAutomationEditorModel
    @StateObject private var overlayState: WebFrontendOverlayState
    @State private var reconnectManager = WebViewReconnectManager()

    /// - Parameters:
    ///   - address: the editor's page: `/config/automation/edit/<id>`.
    ///   - onMove: told each page the web view goes to.
    ///   - model: goes back to the native editor.
    init(
        server: Server,
        address: String,
        onMove: @escaping (String) -> Void,
        model: @autoclosure @escaping () -> NativeHomeWebAutomationEditorModel,
        overlayState: WebFrontendOverlayState? = nil
    ) {
        self.server = server
        self.address = address
        self.onMove = onMove
        _model = StateObject(wrappedValue: model())
        _overlayState = StateObject(wrappedValue: overlayState ?? WebFrontendOverlayState())
    }

    var body: some View {
        ZStack {
            ThemedStatusBarView(color: overlayState.statusBarColor)
            FrontendView(
                server: server,
                onWebViewController: prepare,
                reconnectManager: reconnectManager,
                overlayState: overlayState
            )
            .ignoresSafeArea(edges: overlayState.ignoredSafeAreaEdges)
            if let emptyState = overlayState.emptyState {
                HomeAssistantStandByView(server: server, emptyState: emptyState)
            }
            if overlayState.showsNoActiveURL {
                ConnectionSecurityLevelBlockView(server: server)
            }
        }
        .overlay(alignment: .leading) {
            HAEdgeHandle(
                L10n.NativeHome.Automations.Editor.useNativeEditor,
                icon: Image(systemSymbol: .rectangle2Swap),
                action: model.useNativeEditor
            )
            .confirmationDialog(
                L10n.NativeHome.Automations.Editor.webUnsavedTitle,
                isPresented: $model.asksToDiscard,
                titleVisibility: .visible
            ) {
                Button(
                    L10n.NativeHome.Automations.Editor.discard,
                    role: .destructive,
                    action: model.discardChanges
                )
                Button(FrontendStrings.uiPanelConfigCloudLoginCancel, role: .cancel) {}
            } message: {
                Text(L10n.NativeHome.Automations.Editor.webUnsavedText)
            }
        }
    }

    /// Points the web view at the editor's page before it loads anything.
    private func prepare(_ controller: WebViewController) {
        controller.presentedPath = address
        controller.onPresentedPathChange = onMove
        model.controller = controller
    }
}

#Preview {
    NativeHomeWebAutomationEditor(
        server: ServerFixture.standard,
        address: "/config/automation/edit/new",
        onMove: { _ in },
        model: NativeHomeWebAutomationEditorModel(onUseNativeEditor: {})
    )
}
