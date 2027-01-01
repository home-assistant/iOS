import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// One page of Home Assistant Cloud, on the status it reads: the page asked for, or the one the
/// frontend's guard shows in its place. The pages it leads to within Cloud are pushed on it and
/// share its session; one of them that no longer fits who is signed in leaves.
struct DashboardCloudContent<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    @ObservedObject var session: DashboardCloudSession
    let page: CloudPage
    /// Whether another page of Cloud pushed this one, which then leaves when it no longer fits.
    let isPushed: Bool
    @State private var state = DashboardSystemLoadState<CloudStatus>.loading
    /// The page shown in place of the one asked for, once a form led there for good.
    @State private var replacement: CloudPage?
    @State private var pushed: CloudPage?
    @State private var isConfirmingReset = false
    @State private var resetFailure: String?

    private var requested: CloudPage {
        replacement ?? page
    }

    /// The page drawn for a status (`beforeRender`).
    private func shown(for status: CloudStatus) -> CloudPage {
        requested.guarded(
            isLoggedIn: status.isLoggedIn,
            isWaitingForAutoLogin: status.autoLogin != nil && !session.isAutoLoginCancelled
        )
    }

    var body: some View {
        let cloud = strings.cloud
        Group {
            switch state {
            case let .loaded(status):
                content(status)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let status = state.value, offersReset(shown(for: status)) {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isConfirmingReset = true
                    } label: {
                        Label(cloud.resetData, systemSymbol: .trash)
                    }
                }
            }
        }
        .navigationDestination(isPresented: Binding(
            get: { pushed != nil },
            set: { isPresented in
                if !isPresented {
                    pushed = nil
                }
            }
        )) {
            DashboardCloudContent(host: host, session: session, page: pushed ?? .start, isPushed: true)
                .modifier(host.surroundings())
        }
        .alert(cloud.resetDataConfirmTitle, isPresented: $isConfirmingReset) {
            Button(cloud.reset, role: .destructive) {
                Task { await resetData() }
            }
            Button(cloud.cancel, role: .cancel) {}
        } message: {
            Text(cloud.resetDataConfirmText)
        }
        .dashboardCloudErrorAlert($resetFailure, title: cloud.resetDataFailed, ok: cloud.ok)
        .onAppear {
            Task { await load() }
        }
        .onChange(of: session.revision) { _ in
            Task { await load() }
        }
        .task {
            // Signing in and out as the server says it happened, here or elsewhere.
            for await _ in host.voiceEvents(.cloudEvents) {
                await load()
            }
        }
    }

    private var title: String {
        let cloud = strings.cloud
        guard let status = state.value else {
            return cloud.title
        }
        switch shown(for: status) {
        case .start, .account, .unknown: return cloud.title
        case .login: return cloud.signIn
        case .register: return cloud.registerHeadline
        case .forgotPassword: return cloud.forgotTitle
        case .remote: return cloud.remoteTitle
        case .backup: return cloud.backupTitle
        case .voiceAssistants: return cloud.ttsTitle
        case .companion: return cloud.companionTitle
        case .webrtc: return cloud.iceServersTitle
        case .webhooks: return cloud.webhooksTitle
        }
    }

    /// The pages whose bar has the button that resets Cloud's data, the one entry of the frontend's
    /// menu there (`cloud-signed-out-menu`, and the account's own).
    private func offersReset(_ page: CloudPage) -> Bool {
        page == .start || page == .register || page == .account
    }

    // One arm a page: the switch from a page to its view.
    @ViewBuilder
    private func content(_ status: CloudStatus) -> some View {
        let refresh = { session.statusChanged() }
        switch shown(for: status) {
        case .start, .unknown:
            DashboardCloudStartView(onRegister: { pushed = .register }, onSignIn: { pushed = .login })
        case .login:
            DashboardCloudLoginView(host: host, session: session, onForgotPassword: { pushed = .forgotPassword })
        case .register:
            DashboardCloudRegisterView(
                host: host,
                session: session,
                autoLogin: session.isAutoLoginCancelled ? nil : status.autoLogin,
                onSignIn: { pushed = .login }
            )
        case .forgotPassword:
            DashboardCloudForgotPasswordView(host: host, session: session, onDone: showLogin)
        case .account:
            DashboardCloudAccountView(host: host, status: status, onChange: refresh)
        case .remote:
            DashboardCloudRemoteView(host: host, status: status, onChange: refresh)
        case .backup:
            DashboardCloudBackupView(host: host)
        case .voiceAssistants:
            DashboardCloudTextToSpeechView(host: host, status: status, onChange: refresh)
        case .companion:
            DashboardCloudCompanionView()
        case .webrtc:
            DashboardCloudIceServersView(host: host, status: status, onChange: refresh)
        case .webhooks:
            DashboardCloudWebhooksView(host: host, status: status, onChange: refresh)
        }
    }

    /// Leads to the sign-in page for good (`cloud-done`): back to it when it pushed this page,
    /// in this page's place otherwise.
    private func showLogin() {
        if isPushed {
            dismiss()
        } else {
            replacement = .login
        }
    }

    private func load() async {
        switch await host.voice(.cloudStatus) {
        case let .success(value):
            let status = CloudStatus(value: value)
            state = .loaded(status)
            // A page another one pushed, which is no longer the page of who is signed in, leaves:
            // the page under it shows what is.
            if isPushed, shown(for: status) != requested {
                dismiss()
            }
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// Deletes what Cloud keeps of this server (`confirmDeleteCloudData`), signing out first when
    /// someone is signed in.
    private func resetData() async {
        if state.value?.isLoggedIn == true, case let .failure(error) = await host.voice(.cloudLogout) {
            resetFailure = error.message ?? strings.cloud.unknownError
            session.statusChanged()
            return
        }
        if case let .failure(error) = await host.voice(.removeCloudData) {
            resetFailure = error.message ?? strings.cloud.unknownError
        }
        session.statusChanged()
    }
}

#Preview {
    NavigationStack {
        DashboardCloudContent(
            host: DashboardVoicePreviewHost(),
            session: DashboardCloudSession(),
            page: .login,
            isPushed: false
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
