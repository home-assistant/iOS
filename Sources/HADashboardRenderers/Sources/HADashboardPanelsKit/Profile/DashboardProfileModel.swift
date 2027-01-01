import Foundation
import HADashboardUIKit
import HAEntityDisplayKit

/// What the profile reads from the server through its host, and what it changes there: the
/// signed-in user, what the frontend keeps for them, the themes and dashboards to pick from, and
/// their sessions and access tokens. Each change is sent as the frontend sends it, and the page
/// reads again what it changed.
@MainActor
final class DashboardProfileModel<Host: DashboardPanelsHost>: ObservableObject {
    let host: Host

    @Published private(set) var user: ProfileUser?
    @Published private(set) var hasFailed = false
    /// What the frontend keeps for the user, by key, as the server last answered or as it was just
    /// changed here.
    @Published private(set) var userData: [FrontendUserDataKey: HADashboardValue] = [:]
    @Published private(set) var themes = DashboardThemes()
    @Published private(set) var panels: HADashboardValue?
    @Published private(set) var dashboards: HADashboardValue?
    @Published private(set) var hasLoadedPreferences = false
    /// The sessions and access tokens; `nil` until the server answered.
    @Published private(set) var tokens: [RefreshToken]?
    /// What to say about something the server turned down.
    @Published var failure: DashboardProfileFailure?

    /// What the server last said it holds, for a change it refuses.
    private var confirmed: [FrontendUserDataKey: HADashboardValue] = [:]
    /// The save in flight for each key; a newer change to the same key replaces it.
    private var saves: [FrontendUserDataKey: Task<Void, Never>] = [:]

    init(host: Host) {
        self.host = host
    }

    private var wording: DashboardWording {
        host.context.presenter.wording
    }

    /// The language saved with the user's formats when they never chose one: the app's, as the
    /// frontend saves the browser's.
    var fallbackLanguage: String {
        FrontendLanguage.matching(wording.fallbackLanguage)?.code ?? wording.fallbackLanguage
    }

    /// The user's language and formats, as saved.
    var locale: FrontendLocale {
        FrontendLocale(
            userData: userData[.language]?.objectValue?.compactMapValues(\.stringValue),
            fallbackLanguage: fallbackLanguage
        )
    }

    var serverConfiguration: ServerConfiguration {
        ServerConfiguration(timeZone: wording.timeZone ?? TimeZone.current.identifier)
    }

    /// Whether the user can change their own name and picture: the server's people do that.
    var canEditProfile: Bool {
        host.context.hass.components.contains("person")
    }

    // MARK: - Reading

    func loadUser() async {
        switch await host.profile(.currentUser) {
        case let .success(value):
            user = ProfileUser(value: value) ?? user
            hasFailed = user == nil
        case .failure:
            hasFailed = user == nil
        }
    }

    /// What every page but security shows: the user's data, the themes and the dashboards.
    func loadPreferences() async {
        async let language = host.profile(.userData(.language))
        async let theme = host.profile(.userData(.theme))
        async let core = host.profile(.userData(.core))
        async let themesValue = host.profile(.themes)
        async let panelsValue = host.profile(.panels)
        async let dashboardsValue = host.profile(.dashboards)
        for (key, reply) in await [(FrontendUserDataKey.language, language), (.theme, theme), (.core, core)] {
            // What was read before stays when the server does not answer.
            if case let .success(answer) = reply {
                userData[key] = answer["value"]
                confirmed[key] = answer["value"]
            }
        }
        themes = await (try? themesValue.get()).map(DashboardThemes.init(value:)) ?? themes
        panels = await (try? panelsValue.get()) ?? panels
        dashboards = await (try? dashboardsValue.get()) ?? dashboards
        hasLoadedPreferences = true
    }

    func loadTokens() async {
        if case let .success(value) = await host.profile(.refreshTokens) {
            tokens = RefreshToken.list(from: value)
        } else {
            tokens = tokens ?? []
        }
    }

    // MARK: - Preferences

    /// Saves a change, at once or once it has stood still for a moment (a colour being dragged),
    /// and puts back what the server holds when it turns it down.
    ///
    /// - Parameter failureTitle: what to say when it is turned down.
    func save(_ change: ProfileUserDataChange, after delay: Duration? = nil, failureTitle: String) {
        let key = change.key
        let value = change.applied(to: userData[key], fallbackLanguage: fallbackLanguage)
        userData[key] = value
        saves[key]?.cancel()
        saves[key] = Task {
            if let delay {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else {
                    return
                }
            }
            // A later change took this one's place: what the server says of it is not news.
            let result = await host.profile(.saveUserData(key, value))
            guard !Task.isCancelled else {
                return
            }
            guard case let .failure(error) = result else {
                confirmed[key] = value
                return
            }
            failure = DashboardProfileFailure(title: failureTitle, message: error.message)
            let held = await host.profile(.userData(key))
            guard !Task.isCancelled else {
                return
            }
            if case let .success(answer) = held {
                confirmed[key] = answer["value"]
            }
            userData[key] = confirmed[key]
        }
    }

    /// Waits for the saves in flight, for a test to read what they left.
    func settle() async {
        for save in saves.values {
            await save.value
        }
    }

    // MARK: - Security

    /// Changes the password. The error to say when it failed.
    func changePassword(current: String, new: String) async -> DashboardPanelError? {
        if case let .failure(error) = await host.profile(.changePassword(current: current, new: new)) {
            return error
        }
        return nil
    }

    /// Logs every other device out after the password changed, then asks the host to log this one
    /// out, which the frontend does by deleting its own token with the others.
    func logOutEverywhere(failureTitle: String) async {
        if case let .failure(error) = await host.profile(.deleteAllRefreshTokens(type: nil, includingCurrent: false)) {
            failure = DashboardProfileFailure(title: failureTitle, message: error.message)
            return
        }
        await loadTokens()
        host.logOut()
    }

    func disableMFAModule(_ module: ProfileMFAModule) async {
        _ = await host.profile(.disableMFAModule(id: module.id))
        await loadUser()
    }

    func delete(_ token: RefreshToken, failureTitle: String) async {
        await perform(.deleteRefreshToken(id: token.id), failureTitle: failureTitle)
    }

    func setExpiry(of token: RefreshToken, isEnabled: Bool, failureTitle: String) async {
        await perform(.setRefreshTokenExpiry(id: token.id, isEnabled: isEnabled), failureTitle: failureTitle)
    }

    /// Deletes every session but this one, and no access token.
    func deleteAllSessions(failureTitle: String) async {
        await perform(.deleteAllRefreshTokens(type: .normal, includingCurrent: false), failureTitle: failureTitle)
    }

    /// Makes a long-lived access token: the token, shown once, or why it was not made.
    func createAccessToken(name: String) async -> Result<String, DashboardPanelError> {
        let result = await host.profile(.createLongLivedAccessToken(name: name))
        await loadTokens()
        return result.flatMap { value in
            value.stringValue.map(Result.success) ?? .failure(DashboardPanelError(message: nil))
        }
    }

    private func perform(_ request: ProfileServerRequest, failureTitle: String) async {
        if case let .failure(error) = await host.profile(request) {
            failure = DashboardProfileFailure(title: failureTitle, message: error.message)
        }
        await loadTokens()
    }
}
