import Shared
import SwiftUI

/// A page of a server's home dashboard, with what its taps lead to.
struct WatchHomeDashboardPage<Header: View, Footer: View>: View {
    @Environment(\.watchNavigate) private var navigate
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var model: WatchHomeDashboardModel
    @State private var hasAppeared = false
    @State private var isOnScreen = false
    @State private var details: Details?
    @State private var confirmation: DashboardConfirmationRequest?
    @State private var message: String?

    /// The entity whose details are shown.
    private struct Details: Identifiable {
        let id: String
    }

    private let viewPath: String
    private let header: Header
    private let footer: Footer

    init(
        model: WatchHomeDashboardModel,
        viewPath: String,
        @ViewBuilder header: () -> Header = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        self.model = model
        self.viewPath = viewPath
        self.header = header()
        self.footer = footer()
    }

    var body: some View {
        Group {
            if let view = model.view(atPath: viewPath), view.hasContentOnWatch {
                WatchDashboardView(view: view, header: { header }, footer: { footer })
                    .environment(\.watchDashboardIsWaiting, model.isShowingSavedStates)
            } else {
                ScrollView {
                    header
                    if model.isUnreachable {
                        WatchHomeDashboardOfflineView(onRetry: model.retry)
                    } else if model.isReady {
                        Text(verbatim: L10n.Watch.Home.Dashboard.empty)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding()
                    } else {
                        WatchDashboardSkeletonView(label: FrontendStrings.uiCommonLoading)
                    }
                    footer
                }
            }
        }
        .environmentObject(model.context)
        .environment(\.watchDashboardNavigation, WatchDashboardNavigation { model.canOpen($0) })
        .environment(\.watchDashboardEntityUpdates, WatchDashboardEntityUpdates(
            start: model.entityPollers.start,
            stop: model.entityPollers.stop
        ))
        .environment(\.watchDashboardSummaryUpdates, WatchDashboardSummaryUpdates(
            start: { model.summaryDidAppear($0) },
            stop: { model.summaryDidDisappear($0) }
        ))
        .sheet(item: $details) { details in
            WatchEntityScreenHost(
                entityId: details.id,
                serverId: model.serverId,
                name: model.context.entityName(details.id)
            )
        }
        .confirmationDialog(
            confirmation.map(model.context.confirmationText) ?? "",
            isPresented: Binding(get: { confirmation != nil }, set: { if !$0 { confirmation = nil } }),
            titleVisibility: .visible,
            presenting: confirmation
        ) { request in
            Button(L10n.yesLabel) {
                model.context.confirm(request)
            }
            Button(L10n.noLabel, role: .cancel) {}
        }
        .alert(
            Text(verbatim: message ?? ""),
            isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })
        ) {
            Button(role: .cancel) {} label: { Text(verbatim: L10n.okLabel) }
        }
        .task {
            await model.load()
        }
        .onAppear {
            model.open = open
            hasAppeared = true
            setOnScreen(scenePhase == .active && details == nil)
        }
        .onDisappear {
            hasAppeared = false
            setOnScreen(false)
        }
        .onChange(of: scenePhase) { phase in
            setOnScreen(hasAppeared && phase == .active && details == nil)
        }
        .onChange(of: details?.id) { detailsId in
            setOnScreen(hasAppeared && scenePhase == .active && detailsId == nil)
        }
        .onReceive(NotificationCenter.default.publisher(for: WatchHomeDashboardStore.didChangeNotification)) { _ in
            Task { await model.load() }
        }
    }

    private func setOnScreen(_ newValue: Bool) {
        guard newValue != isOnScreen else { return }
        isOnScreen = newValue
        if newValue {
            model.pageDidAppear()
        } else {
            model.pageDidDisappear()
        }
    }

    private func open(_ request: WatchHomeDashboardModel.Request) {
        switch request {
        case let .page(viewPath):
            navigate(.homeDashboard(serverId: model.serverId, viewPath: viewPath))
        case let .details(entityId):
            details = Details(id: entityId)
        case .assist:
            // The home screen opens it as the user set it up, as it does for the complication.
            NotificationCenter.default.post(name: AssistDefaultComplication.launchNotification, object: nil)
        case let .confirmation(request):
            confirmation = request
        case let .message(text):
            message = text
        }
    }
}

#Preview {
    // Nothing was sent for this server, so it stays on its way.
    WatchHomeDashboardPage(model: .init(serverId: "1"), viewPath: NativeHomePath.overview)
}
