import HADashboardUIKit
import SwiftUI

/// The application credentials page of Home Assistant's settings
/// (`ha-config-application-credentials`), drawn the way the app's settings are: each OAuth
/// application's credentials with their name, client id and integration, a button that adds one,
/// and deleting one after asking, as the frontend asks.
public struct RegistriesApplicationCredentialsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var credentials: [RegistriesApplicationCredential]?
    @State private var hasFailed = false
    @State private var isAdding = false
    @State private var deleting: RegistriesApplicationCredential?
    @State private var error: String?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let credentials {
                list(credentials)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.entries.credentialsLoadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.entries.credentialsCaption)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAdding = true
                } label: {
                    Label(strings.entries.credentialsAdd, systemSymbol: .plus)
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            NavigationStack {
                RegistriesApplicationCredentialAddPage(host: host) {
                    Task { await load() }
                }
            }
            .modifier(host.surroundings())
        }
        .alert(
            strings.entries.credentialRemoveTitle,
            isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
            presenting: deleting
        ) { credential in
            Button(strings.delete, role: .destructive) {
                Task { await delete(credential) }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: { _ in
            Text(strings.entries.credentialRemoveText)
        }
        .alert(
            strings.entries.credentialRemoveError,
            isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } }),
            presenting: error
        ) { _ in
            Button(strings.ok, role: .cancel) {}
        } message: { error in
            Text(error.isEmpty ? strings.unknownError : error)
        }
        .task {
            await load()
        }
    }

    private func list(_ credentials: [RegistriesApplicationCredential]) -> some View {
        HAInsetList {
            Section {
                if credentials.isEmpty {
                    DashboardConfigEmptyRow(text: strings.entries.credentialsNone)
                }
                ForEach(credentials) { credential in
                    DashboardConfigRow(
                        title: credential.name ?? credential.clientId,
                        lines: [credential.clientId, context.presenter.integrationName(credential.domain)]
                    ) {
                        DashboardIntegrationIcon(domain: credential.domain)
                    } trailing: {
                        Menu {
                            Button(role: .destructive) {
                                deleting = credential
                            } label: {
                                Label(strings.delete, systemSymbol: .trash)
                            }
                        } label: {
                            Image(systemSymbol: .ellipsis)
                                .frame(width: 32, height: 32)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel(strings.entries.menu)
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            deleting = credential
                        } label: {
                            Label(strings.delete, systemSymbol: .trash)
                        }
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func load() async {
        switch await host.registries(.applicationCredentials) {
        case let .success(value):
            credentials = RegistriesApplicationCredential.sorted(RegistriesApplicationCredential.list(from: value))
            hasFailed = false
        case .failure:
            hasFailed = credentials == nil
        }
    }

    private func delete(_ credential: RegistriesApplicationCredential) async {
        if let failure = await host.registriesError(.deleteApplicationCredential(id: credential.id)) {
            error = failure
            return
        }
        await load()
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesApplicationCredentialsPage(host: host)
    }
    .environmentObject(host.context)
}
