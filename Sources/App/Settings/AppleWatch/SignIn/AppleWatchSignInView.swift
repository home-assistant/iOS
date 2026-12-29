import HADevicePairing
import SFSafeSymbols
import Shared
import SwiftUI

/// Signs in the Apple Watch whose code was scanned: lists the app's servers, shows the login page of the one
/// picked and says how it went.
struct AppleWatchSignInView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model: AppleWatchSignInModel
    @ObservedObject private var store: AppleWatchSignInStore

    private let servers: [Server]

    init(
        offer: WatchPairingOffer,
        renewing server: Server? = nil,
        servers: [Server] = Current.servers.all
    ) {
        self.init(model: AppleWatchSignInModel(offer: offer, renewing: server), servers: servers, store: .shared)
    }

    init(
        model: @autoclosure @escaping () -> AppleWatchSignInModel,
        servers: [Server],
        store: AppleWatchSignInStore
    ) {
        self._model = StateObject(wrappedValue: model())
        self.servers = servers
        self.store = store
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        MaterialDesignIconsImage(icon: isComplete ? .checkCircleIcon : .watchVariantIcon, size: 64)
                            .foregroundStyle(isComplete ? Color.green : .haPrimary)
                            .accessibilityHidden(true)
                        Text(title)
                            .font(.title2.bold())
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
                if !servers.isEmpty {
                    Section {
                        ForEach(servers, id: \.identifier) { server in
                            HStack(spacing: DesignSystem.Spaces.one) {
                                Text(server.info.name)
                                Spacer()
                                if model.current == server || (model.isChecking && state(of: server) == .unknown) {
                                    ProgressView()
                                } else if state(of: server) == .own {
                                    AppleWatchSignInStateLabel(state: .own)
                                } else {
                                    Button(Strings.button) {
                                        model.start(server)
                                    }
                                    .buttonStyle(.bordered)
                                    .buttonBorderShape(.capsule)
                                    .disabled(model.current != nil)
                                    .accessibilityLabel("\(Strings.button), \(server.info.name)")
                                }
                            }
                            .alert(
                                Strings.Error.title,
                                isPresented: isFailurePresented(for: server),
                                presenting: model.failure
                            ) { failure in
                                Button(L10n.Watch.Sync.retry) {
                                    model.start(server, with: failure.authorization)
                                }
                                Button(L10n.cancelLabel, role: .cancel) {}
                            } message: { failure in
                                Text(failure.error.localizedDescription)
                            }
                        }
                    } header: {
                        Text(Strings.servers)
                    } footer: {
                        // Who came for one server is not skipping the others.
                        if !isComplete, model.renewing == nil {
                            Text(isReplacingPhoneSession ? Strings.skipSharing : Strings.skipNew)
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if servers.isEmpty {
                    Button(Strings.NoServer.add) { dismiss() }
                        .buttonStyle(.primaryButton)
                        .padding()
                } else if servers.contains(where: { state(of: $0) == .own }) {
                    Button(L10n.doneLabel) { dismiss() }
                        .buttonStyle(.primaryButton)
                        .disabled(model.current != nil)
                        .padding()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    CloseButton {
                        model.stop()
                        dismiss()
                    }
                    .disabled(model.current != nil && !model.isSending)
                }
            }
        }
        .interactiveDismissDisabled(model.current != nil)
        .task { await model.checkWatch() }
        .sheet(item: $model.login) { login in
            OnboardingAuthLoginView(viewModel: login, style: .modal)
        }
    }

    private typealias Strings = L10n.Settings.AppleWatch.SignIn

    private func state(of server: Server) -> WatchSignInState {
        model.state(of: server, lastKnown: store.state(of: server))
    }

    private var isComplete: Bool {
        !servers.isEmpty && servers.allSatisfy { state(of: $0) == .own }
    }

    private var isReplacingPhoneSession: Bool {
        servers.contains { store.state(of: $0) == .iPhone }
    }

    private var title: String {
        if model.isSending {
            return Strings.Sending.title
        }
        return isComplete ? Strings.Complete.title : Strings.title
    }

    private var message: String {
        if servers.isEmpty {
            return Strings.NoServer.message
        }
        if model.isSending {
            return Strings.Sending.message
        }
        return isComplete ? Strings.Complete.message : Strings.description
    }

    private func isFailurePresented(for server: Server) -> Binding<Bool> {
        Binding(
            get: { model.failure?.server == server },
            set: { if !$0 { model.failure = nil } }
        )
    }
}

#Preview {
    AppleWatchSignInView(
        offer: WatchPairingReceiver().offer,
        servers: [ServerFixture.standard]
    )
}
