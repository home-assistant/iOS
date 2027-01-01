import HADashboardUIKit
import SwiftUI

/// The profile's security page (`ha-profile-section-security`), as sections of the page's list: the
/// password, for a user who signs in with one Home Assistant keeps, the multi-factor authentication
/// modules, the sessions, and the long-lived access tokens.
struct DashboardProfileSecuritySections<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var model: DashboardProfileModel<Host>
    let user: ProfileUser
    @State private var isConfirmingDeleteAll = false
    @State private var isCreatingToken = false
    @State private var settingUpModule: ProfileMFAModule?

    var body: some View {
        let locale = model.locale
        let tokens = model.tokens ?? []
        let accessTokens = RefreshToken.accessTokens(tokens)

        if user.hasHomeAssistantCredentials {
            DashboardProfileChangePasswordSection(
                canLogOutEverywhere: model.tokens != nil,
                onChange: { await model.changePassword(current: $0, new: $1) },
                onLogOutEverywhere: {
                    await model.logOutEverywhere(failureTitle: strings.profileChangePasswordDeleteFailed)
                }
            )
        }

        Section {
            ForEach(user.mfaModules) { module in
                DashboardProfileMFARow(
                    module: module,
                    onEnable: {
                        // A host that answers the set-up's requests gets the native flow.
                        if DashboardProfileSheets.isAvailable(on: model.host) {
                            settingUpModule = module
                        } else {
                            model.host.presentUnavailable(module.name)
                        }
                    },
                    onDisable: { await model.disableMFAModule(module) }
                )
                // On the row and not on the section, where the first tap on "Enable" opened nothing.
                .sheet(isPresented: Binding(
                    get: { settingUpModule?.id == module.id },
                    set: { isPresented in
                        if !isPresented {
                            settingUpModule = nil
                        }
                    }
                )) {
                    DashboardProfileSheets.mfaSetup(on: model.host, moduleId: module.id) { isSetUp in
                        if isSetUp {
                            Task {
                                await model.loadUser()
                            }
                        }
                    }
                }
            }
        } header: {
            Text(strings.profileMFAHeader)
        }

        Section {
            Text(strings.profileSessionsDescription)
                .haFont(.footnote)
                .haTextStyle(.secondary)
            if model.tokens == nil {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
            ForEach(RefreshToken.sessions(tokens)) { token in
                DashboardProfileSessionRow(
                    token: token,
                    locale: locale,
                    onSetExpiry: { isEnabled in
                        await model.setExpiry(
                            of: token,
                            isEnabled: isEnabled,
                            failureTitle: isEnabled
                                ? strings.profileSessionsEnableExpirationFailed
                                : strings.profileSessionsDisableExpirationFailed
                        )
                    },
                    onDelete: { await model.delete(token, failureTitle: strings.profileSessionsDeleteFailed) }
                )
            }
            Button(strings.profileSessionsDeleteAll, role: .destructive) {
                isConfirmingDeleteAll = true
            }
            .confirmationDialog(
                strings.profileSessionsConfirmDeleteAllTitle,
                isPresented: $isConfirmingDeleteAll,
                titleVisibility: .visible
            ) {
                Button(strings.profileDeleteAll, role: .destructive) {
                    Task {
                        await model.deleteAllSessions(failureTitle: strings.profileSessionsDeleteFailed)
                    }
                }
                Button(strings.cancelLabel, role: .cancel) {}
            } message: {
                Text(strings.profileSessionsConfirmDeleteAll)
            }
        } header: {
            Text(strings.profileSessionsHeader)
        }

        Section {
            Text(strings.profileAccessTokensDescription)
                .haFont(.footnote)
                .haTextStyle(.secondary)
            Link(strings.profileAccessTokensLearnMore, destination: Self.authenticatedRequestsURL)
            if model.tokens != nil, accessTokens.isEmpty {
                Text(strings.profileAccessTokensEmpty)
                    .haTextStyle(.secondary)
            }
            ForEach(accessTokens) { token in
                DashboardProfileAccessTokenRow(
                    token: token,
                    locale: locale,
                    onDelete: { await model.delete(token, failureTitle: strings.profileAccessTokensDeleteFailed) }
                )
            }
            Button(strings.profileAccessTokensCreate) {
                isCreatingToken = true
            }
            .sheet(isPresented: $isCreatingToken) {
                DashboardProfileCreateTokenSheet(existingNames: accessTokens.compactMap(\.clientName)) { name in
                    await model.createAccessToken(name: name)
                }
                .modifier(model.host.surroundings())
            }
        } header: {
            Text(strings.profileAccessTokensHeader)
        }
    }

    private static var authenticatedRequestsURL: URL {
        URL(string: "https://developers.home-assistant.io/docs/auth_api/#making-authenticated-requests")!
    }
}

#Preview {
    let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
    NavigationStack {
        List {
            DashboardProfileSecuritySections(
                model: model,
                user: ProfileUser(id: "preview", name: "Alex Johnson", hasHomeAssistantCredentials: true)
            )
        }
        .listStyle(.insetGrouped)
        .task {
            await model.loadTokens()
        }
    }
}
