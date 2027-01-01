import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import HAEntityDisplayKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// The profile on the fixture host: what it reads, what it saves and sends, and the values its
/// rows offer.
@MainActor
struct DashboardProfileTests {
    private let strings = DashboardPanelStrings()

    // MARK: - Reading

    @Test func theUserAndTheirPreferencesAreRead() async throws {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())

        await model.loadUser()
        await model.loadPreferences()

        let user = try #require(model.user)
        #expect(user.name == "Alex Johnson")
        #expect(user.isOwner && user.isAdmin && user.hasHomeAssistantCredentials)
        #expect(user.mfaModules.map(\.id) == ["totp", "notify"])
        #expect(model.hasLoadedPreferences)
        #expect(model.userData[.language] == ["language": "en", "time_zone": "server"])
        #expect(model.userData[.core] == ["default_panel": "home"])
        #expect(model.themes.themes.keys.sorted() == ["Midnight", "ocean"])
        #expect(model.locale.timeZone == .server)
    }

    @Test func sessionsAndAccessTokensAreRead() async throws {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())

        await model.loadTokens()

        let tokens = try #require(model.tokens)
        #expect(RefreshToken.sessions(tokens).map(\.id) == ["phone", "web", "tablet"])
        #expect(RefreshToken.accessTokens(tokens).map(\.id) == ["backup", "node-red"])
    }

    // MARK: - Saving

    @Test func aFormatIsSavedWithTheRestOfTheLocale() async {
        let host = DashboardPanelsPreviewHost()
        let model = DashboardProfileModel(host: host)
        await model.loadPreferences()

        model.save(.locale(.timeFormat, "24"), failureTitle: "")
        await model.settle()

        let saved: HADashboardValue = [
            "language": "en",
            "number_format": "language",
            "time_format": "24",
            "date_format": "language",
            "time_zone": "server",
            "first_weekday": "language",
        ]
        #expect(host.profileServer.userData[.language] == saved)
        #expect(model.userData[.language] == saved)
        #expect(model.locale.timeFormat == .twentyFour)
    }

    @Test func aNewNameIsReadAgainOnceItIsSaved() async {
        let host = DashboardPanelsPreviewHost()
        let model = DashboardProfileModel(host: host)
        await model.loadUser()

        _ = await host.profile(.updateOwnProfile(name: "Alexandra", picture: .unchanged))
        await model.loadUser()

        #expect(model.user?.name == "Alexandra")
    }

    @Test func aProfileIsEditedWhereTheServerHasPeople() {
        let people = DashboardRegistriesPreviewHost()
        #expect(DashboardProfileModel(host: people).canEditProfile)
        #expect(DashboardProfileSheets.editsProfile(on: people))

        let none = DashboardPanelsPreviewHost()
        #expect(!DashboardProfileModel(host: none).canEditProfile)
        #expect(!DashboardProfileSheets.editsProfile(on: none))
    }

    @Test func aRefusedChangeIsSaidAndUndone() async throws {
        let host = DashboardPanelsPreviewHost()
        host.profileServer.refusal = DashboardPanelError(message: "Not allowed")
        let model = DashboardProfileModel(host: host)
        await model.loadPreferences()

        model.save(.theme("ocean"), failureTitle: "Theme failed")
        await model.settle()

        let failure = try #require(model.failure)
        #expect(failure.title == "Theme failed")
        #expect(failure.message == "Not allowed")
        #expect(model.userData[.theme] == ["theme": "default", "dark": false])
    }

    @Test func theDefaultDashboardIsSavedUnderCore() async {
        let host = DashboardPanelsPreviewHost()
        let model = DashboardProfileModel(host: host)
        await model.loadPreferences()

        model.save(.defaultPanel(nil), failureTitle: "")
        await model.settle()

        #expect(host.profileServer.userData[.core] == [:])
    }

    // MARK: - Security

    @Test func aWrongPasswordIsTurnedDown() async {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())

        let refused = await model.changePassword(current: DashboardProfilePreviewServer.wrongPassword, new: "new")
        let changed = await model.changePassword(current: "old", new: "new")

        #expect(refused == DashboardPanelError(message: "Invalid current password"))
        #expect(changed == nil)
    }

    @Test func loggingOutEverywhereKeepsThisSessionAndAsksTheHost() async throws {
        let host = DashboardPanelsPreviewHost()
        let model = DashboardProfileModel(host: host)

        await model.logOutEverywhere(failureTitle: "")

        #expect(try #require(model.tokens).map(\.id) == ["phone"])
        #expect(host.logOutRequests == 1)
    }

    @Test func deletingAllSessionsKeepsThisOneAndTheAccessTokens() async throws {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())

        await model.deleteAllSessions(failureTitle: "")

        #expect(try #require(model.tokens).map(\.id) == ["phone", "node-red", "backup"])
    }

    @Test func aSessionIsDeletedOrMadeToExpire() async throws {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
        await model.loadTokens()
        let tokens = try #require(model.tokens)
        let web = try #require(tokens.first { $0.id == "web" })
        let phone = try #require(tokens.first { $0.id == "phone" })

        await model.delete(web, failureTitle: "")
        await model.setExpiry(of: phone, isEnabled: true, failureTitle: "")

        let after = try #require(model.tokens)
        #expect(!after.contains { $0.id == "web" })
        #expect(after.first { $0.id == "phone" }?.expiresAt != nil)
    }

    @Test func anAccessTokenIsMadeAndListed() async throws {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())

        let token = try await model.createAccessToken(name: "Grafana").get()

        let tokens = try #require(model.tokens)
        #expect(!token.isEmpty)
        #expect(RefreshToken.accessTokens(tokens).first?.clientName == "Grafana")
    }

    @Test func aDisabledModuleIsReadAgain() async throws {
        let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
        await model.loadUser()
        let notify = try #require(model.user?.mfaModules.first { $0.id == "notify" })

        await model.disableMFAModule(notify)

        #expect(model.user?.mfaModules.first { $0.id == "notify" }?.isEnabled == false)
    }

    // MARK: - Options

    private func options(_ locale: FrontendLocale = FrontendLocale(language: "en")) -> DashboardProfileFormatOptions {
        DashboardProfileFormatOptions(
            strings: strings,
            locale: locale,
            configuration: ServerConfiguration(timeZone: "America/New_York"),
            // 1 June 2026, 13:05 UTC.
            now: Date(timeIntervalSince1970: 1_780_319_100)
        )
    }

    @Test func numberFormatsShowANumberWhereTheirNameDoesNot() {
        let formats = options().numberFormats()

        #expect(formats.map(\.id) == [
            "language", "system", "comma_decimal", "decimal_comma", "quote_decimal", "space_comma", "none",
        ])
        #expect(formats[0] == DashboardProfileOption(
            id: "language",
            title: "Auto (use language setting)",
            detail: "1,234,567.89"
        ))
        #expect(formats[2] == DashboardProfileOption(id: "comma_decimal", title: "1,234,567.89"))
        #expect(formats[6].title == "None")
        #expect(formats[6].detail == "1234567.89")
    }

    @Test func timeZonesAreNamedAfterTheZoneTheyResolveTo() {
        let zones = options().timeZones()

        #expect(zones.map(\.id) == ["local", "server"])
        #expect(zones[1].title == "Use server time zone (America/New York)")
        #expect(zones[0].title.hasPrefix("Use your local time zone ("))
    }

    @Test func timeAndDateFormatsAreShownAtWork() {
        let server = FrontendLocale(language: "en", timeZone: .server)

        #expect(options(server).timeFormats().map(\.title) == [
            "Auto (use language setting)", "Use system locale", "12 hours (AM/PM)", "24 hours",
        ])
        #expect(options(server).timeFormats()[3].detail == "09:05")
        #expect(options(server).dateFormats().map(\.id) == ["language", "system", "DMY", "MDY", "YMD"])
        #expect(options(server).dateFormats()[4].title == "Year-Month-Day")
    }

    @Test func theLanguagesOwnFirstDayIsNamedBesideIt() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en")
        let days = options(FrontendLocale(language: "en-GB"))
            .firstWeekdays(weekdayNames: calendar.standaloneWeekdaySymbols)

        #expect(days == [
            DashboardProfileOption(id: "language", title: "Auto (use language setting)", detail: "Monday"),
            DashboardProfileOption(id: "monday", title: "Monday"),
            DashboardProfileOption(id: "saturday", title: "Saturday"),
            DashboardProfileOption(id: "sunday", title: "Sunday"),
        ])
    }

    @Test func languagesAreListedByTheirOwnNames() throws {
        let languages = options().languages()

        #expect(languages.count == FrontendLanguage.all.count)
        let dutch = try #require(languages.first { $0.id == "nl" })
        #expect(dutch.title == "Nederlands")
        #expect(dutch.detail == "Dutch")
        #expect(languages.first { $0.id == "en" }?.detail == nil)
    }

    @Test func aSessionIsNamedAfterItsApp() {
        #expect(DashboardProfileSessionRow.name(
            of: RefreshToken(id: "1", clientId: RefreshTokenClient.iOS.rawValue),
            strings: strings
        ) == "iOS app")
        #expect(DashboardProfileSessionRow.name(
            of: RefreshToken(id: "2", clientId: RefreshTokenClient.android.rawValue),
            strings: strings
        ) == "Android app")
        #expect(DashboardProfileSessionRow.name(
            of: RefreshToken(id: "3", clientId: "https://example.com/", clientName: "Example"),
            strings: strings
        ) == "Example")
        #expect(DashboardProfileSessionRow.name(
            of: RefreshToken(id: "4", clientId: "https://example.com/"),
            strings: strings
        ) == "https://example.com/")
    }
}
