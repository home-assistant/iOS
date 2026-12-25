import HADevicePairing
import SFSafeSymbols
import Shared
import SwiftUI

/// Signs in the Apple TV whose code was scanned: names it, asks for a server of the app's or an address,
/// shows the server's login page and says how it went.
struct AppleTVSignInView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model: AppleTVSignInModel
    @State private var isEnteringAddress = false
    /// On the Mac an address is entered on a page of its own, as when a server is added.
    @State private var isEnteringAddressOnPage = false
    /// What was entered, held until its sheet or page is gone: the login's cannot come up over it.
    @State private var enteredAddress: URL?

    private let servers: [Server]

    init(offer: PairingOffer, servers: [Server] = Current.servers.all) {
        self.init(model: AppleTVSignInModel(offer: offer), servers: servers)
    }

    init(model: AppleTVSignInModel, servers: [Server]) {
        self._model = StateObject(wrappedValue: model)
        self.servers = servers
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        MaterialDesignIconsImage(
                            icon: model.state == .signedIn ? .checkCircleIcon : .televisionIcon,
                            size: 64
                        )
                        .foregroundStyle(Color.haPrimary)
                        .accessibilityHidden(true)
                        Text(
                            model.state == .signedIn
                                ? L10n.Settings.AppleTv.success(model.offer.displayName)
                                : L10n.Settings.AppleTv.signIn(model.offer.displayName)
                        )
                        .font(.title2.bold())
                        if model.state != .signedIn {
                            Text(L10n.Settings.AppleTv.signInDescription)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
                switch model.state {
                case .ready, .loggingIn:
                    Section(L10n.Settings.AppleTv.chooseServer) {
                        ForEach(servers, id: \.identifier) { server in
                            Button {
                                Task { await model.signIn(to: server) }
                            } label: {
                                Text(server.info.name)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .disabled(model.state != .ready)
                        }
                        Button(L10n.Settings.AppleTv.enterAddress) {
                            if Current.isCatalyst {
                                isEnteringAddressOnPage = true
                            } else {
                                isEnteringAddress = true
                            }
                        }
                        .disabled(model.state != .ready)
                    }
                case .checking:
                    progress(L10n.Settings.AppleTv.checking)
                        .alert(
                            L10n.Settings.AppleTv.Certificate.title,
                            isPresented: asksAboutCertificate,
                            presenting: model.certificateQuestion
                        ) { _ in
                            Button(L10n.Settings.AppleTv.Certificate.copy) {
                                model.answerCertificateQuestion(copies: true)
                            }
                            Button(L10n.Settings.AppleTv.Certificate.doNotCopy, role: .cancel) {
                                model.answerCertificateQuestion(copies: false)
                            }
                        } message: { question in
                            Text(L10n.Settings.AppleTv.Certificate.message(
                                question.serverName,
                                model.offer.displayName
                            ))
                        }
                case .sending:
                    progress(L10n.Settings.AppleTv.sending)
                case .signedIn:
                    EmptyView()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CloseButton { dismiss() }
                }
            }
            .navigationDestination(isPresented: $isEnteringAddressOnPage) {
                ManualURLEntryView { enteredAddress = $0 }
                    .onDisappear(perform: signInAtEnteredAddress)
            }
        }
        .onAppear { model.isShown = true }
        .onDisappear { model.isShown = false }
        .interactiveDismissDisabled(model.state == .sending)
        .sheet(isPresented: $isEnteringAddress, onDismiss: signInAtEnteredAddress) {
            ManualURLEntryView { enteredAddress = $0 }
        }
        .sheet(item: $model.login) { login in
            OnboardingAuthLoginView(viewModel: login, style: .modal)
        }
        .alert(
            L10n.Settings.AppleTv.Error.title,
            isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } }),
            presenting: model.error
        ) { _ in
            Button(L10n.okLabel, role: .cancel) {}
        } message: { error in
            Text(error.localizedDescription)
        }
    }

    private var asksAboutCertificate: Binding<Bool> {
        Binding(
            get: { model.certificateQuestion != nil },
            set: {
                if !$0 {
                    model.answerCertificateQuestion(copies: false)
                }
            }
        )
    }

    private func signInAtEnteredAddress() {
        guard let address = enteredAddress else {
            return
        }
        enteredAddress = nil
        Task { await model.signIn(toAddress: address) }
    }

    private func progress(_ text: String) -> some View {
        Section {
            HStack(spacing: DesignSystem.Spaces.two) {
                ProgressView()
                Text(text)
            }
        }
    }
}

#Preview {
    AppleTVSignInView(
        offer: PairingOffer(
            deviceName: "Living Room",
            hosts: ["192.168.1.20"],
            port: 1,
            publicKey: Data(),
            sessionID: Data()
        ),
        servers: [ServerFixture.standard]
    )
}
