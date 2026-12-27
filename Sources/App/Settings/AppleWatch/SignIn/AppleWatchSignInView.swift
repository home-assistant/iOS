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
    private let onDone: () -> Void

    init(
        offer: WatchPairingOffer,
        servers: [Server] = Current.servers.all,
        onDone: @escaping () -> Void = {}
    ) {
        self.init(model: AppleWatchSignInModel(offer: offer), servers: servers, store: .shared, onDone: onDone)
    }

    init(
        model: @autoclosure @escaping () -> AppleWatchSignInModel,
        servers: [Server],
        store: AppleWatchSignInStore,
        onDone: @escaping () -> Void = {}
    ) {
        self._model = StateObject(wrappedValue: model())
        self.servers = servers
        self.store = store
        self.onDone = onDone
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        MaterialDesignIconsImage(icon: isComplete ? .checkCircleIcon : .watchVariantIcon, size: 64)
                            .foregroundStyle(isComplete ? Color.green : .haPrimary)
                            .accessibilityHidden(true)
                        Text(isComplete ? Strings.Complete.title : Strings.title)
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
                                if model.current == server {
                                    ProgressView()
                                } else if store.state(of: server) == .own {
                                    AppleWatchSignInStateLabel(state: .own)
                                } else {
                                    Button(Strings.button) {
                                        Task { await model.signIn(to: server) }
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
                            ) { _ in
                                Button(L10n.Watch.Sync.retry) {
                                    Task { await model.signIn(to: server) }
                                }
                                Button(L10n.cancelLabel, role: .cancel) {}
                            } message: { failure in
                                Text(failure.error.localizedDescription)
                            }
                        }
                    } header: {
                        Text(Strings.servers)
                    } footer: {
                        if !isComplete {
                            Text(isReplacingPhoneSession ? Strings.skipSharing : Strings.skipNew)
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if servers.isEmpty {
                    Button(Strings.NoServer.add, action: close)
                        .buttonStyle(.primaryButton)
                        .padding()
                } else if servers.contains(where: { store.state(of: $0) == .own }) {
                    Button(L10n.doneLabel, action: close)
                        .buttonStyle(.primaryButton)
                        .disabled(model.current != nil)
                        .padding()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    CloseButton { close() }
                }
            }
        }
        .interactiveDismissDisabled(model.current != nil)
        .sheet(item: $model.login) { login in
            OnboardingAuthLoginView(viewModel: login, style: .modal)
        }
    }

    private typealias Strings = L10n.Settings.AppleWatch.SignIn

    private var isComplete: Bool {
        !servers.isEmpty && servers.allSatisfy { store.state(of: $0) == .own }
    }

    private var isReplacingPhoneSession: Bool {
        servers.contains { store.state(of: $0) == .iPhone }
    }

    private var message: String {
        if servers.isEmpty {
            return Strings.NoServer.message
        }
        return isComplete ? Strings.Complete.message : Strings.description
    }

    private func isFailurePresented(for server: Server) -> Binding<Bool> {
        Binding(
            get: { model.failure?.server == server },
            set: { if !$0 { model.failure = nil } }
        )
    }

    private func close() {
        dismiss()
        onDone()
    }
}

#Preview {
    AppleWatchSignInView(
        offer: WatchPairingReceiver().offer,
        servers: [ServerFixture.standard]
    )
}
