#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the repositories', the registries' and the information pages ask of the server.
@MainActor
struct DashboardAppRepositoriesModelTests {
    private let locale = Locale(identifier: "en")
    private let address = "https://example.com/new"

    @Test func aRepositoryIsAddedAndTheListReadAgain() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = DashboardAppRepositoriesModel(host: host)
        await model.load(locale: locale)
        #expect(model.repositories.value?.map(\.slug) == ["empty"])
        let failure = await model.add(url: address, locale: locale)
        #expect(failure == nil)
        #expect(model.repositories.value?.map(\.slug) == ["empty", "added"])
        #expect(host.appsServer.requests.filter(\.changesServer) == [.addRepository(url: address)])
    }

    @Test func aRefusedRepositoryIsToldToTheSheet() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.addRepository(url: address), "Not a valid repository")
        let model = DashboardAppRepositoriesModel(host: host)
        let failure = await model.add(url: address, locale: locale)
        #expect(failure == "Not a valid repository")
        #expect(host.appsServer.requests == [.addRepository(url: address)])
    }

    @Test func aRepositoryIsRemovedUnlessAnAppComesFromIt() async throws {
        let host = DashboardAppsPreviewFixtures.host()
        let model = DashboardAppRepositoriesModel(host: host)
        await model.load(locale: locale)
        let repository = try #require(model.repositories.value?.first)
        await model.remove(repository, locale: locale)
        #expect(model.repositories.value?.isEmpty == true)
        #expect(host.appsServer.requests.filter(\.changesServer) == [.removeRepository(slug: "empty")])

        host.appsServer.repositories = DashboardAppsPreviewServer.repositories
        host.appsServer.apps["empty_tool"] = ["slug": "empty_tool", "name": "Tool", "repository": "empty"]
        await model.load(locale: locale)
        #expect(model.isUsed(repository))
        await model.remove(repository, locale: locale)
        #expect(host.appsServer.requests.filter(\.changesServer) == [.removeRepository(slug: "empty")])
    }

    @Test func aFailedRemovalIsSaidAndTheListStays() async throws {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.removeRepository(slug: "empty"), "Busy")
        let model = DashboardAppRepositoriesModel(host: host)
        await model.load(locale: locale)
        try await model.remove(#require(model.repositories.value?.first), locale: locale)
        #expect(model.error == "Busy")
        #expect(model.repositories.value?.count == 1)
    }

    @Test func aRegistryIsAddedAndRemoved() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = DashboardAppRegistriesModel(host: host)
        await model.load()
        #expect(model.registries.value?.map(\.host) == ["ghcr.io", "registry.example.com:5000"])
        let login = ContainerRegistryLogin(host: "docker.io", username: "me", password: "secret")
        let failure = await model.add(login)
        #expect(failure == nil)
        #expect(model.registries.value?.first == ContainerRegistry(host: "docker.io", username: "me"))
        await model.remove(ContainerRegistry(host: "ghcr.io", username: "someone"))
        #expect(model.registries.value?.map(\.host) == ["docker.io", "registry.example.com:5000"])
        #expect(
            host.appsServer.requests.filter(\.changesServer)
                == [.addRegistry(login), .removeRegistry(host: "ghcr.io")]
        )
    }

    @Test func aRefusedOrIncompleteLoginIsNotAdded() async {
        let host = DashboardAppsPreviewFixtures.host()
        let login = ContainerRegistryLogin(host: "docker.io", username: "me", password: "secret")
        host.appsServer.failure = (.addRegistry(login), "Could not log in")
        let model = DashboardAppRegistriesModel(host: host)
        let refused = await model.add(login)
        #expect(refused == "Could not log in")
        let incomplete = await model.add(ContainerRegistryLogin(host: "docker.io"))
        #expect(incomplete != nil)
        #expect(host.appsServer.requests == [.addRegistry(login)])
    }

    // MARK: The repository an app's address names

    @Test func anUnknownAppsRepositoryIsAddedOnceAskedThenTheAppRead() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.appOfAddedRepository = ("added_tool", ["slug": "added_tool", "name": "Tool"])
        let model = DashboardAppModel(host: host, slug: "added_tool", repositoryURL: address)
        await model.load()
        #expect(model.missingRepository == address)
        #expect(host.appsServer.requests.filter(\.changesServer).isEmpty)
        await model.addMissingRepository(address)
        #expect(model.missingRepository == nil)
        #expect(model.app.value?.name == "Tool")
        #expect(host.appsServer.requests.filter(\.changesServer) == [.addRepository(url: address)])
    }

    @Test func aDeclinedRepositorySendsNothing() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = DashboardAppModel(host: host, slug: "added_tool", repositoryURL: address)
        await model.load()
        model.declineMissingRepository(strings: DashboardAppsStrings())
        #expect(failure(of: model) == "The repository for this app was not found")
        #expect(host.appsServer.requests.filter(\.changesServer).isEmpty)
    }

    @Test func aRepositoryTheStoreHasIsNotAskedAbout() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = DashboardAppModel(host: host, slug: "added_tool", repositoryURL: "https://example.com/r")
        await model.load()
        #expect(model.missingRepository == nil)
        #expect(failure(of: model) == "Error loading app: App added_tool does not exist")
    }

    private func failure(of model: DashboardAppModel<DashboardPanelsPreviewHost>) -> String? {
        if case let .failed(message) = model.app {
            return message
        }
        return nil
    }

    // MARK: The note on a server without the Supervisor

    @Test func theNoteIsDismissedWithTheRestOfTheUsersDataKept() async {
        let host = DashboardAppsPreviewFixtures.host()
        let before = await AppsInfoDismissal.isDismissed(host: host)
        #expect(before == false)
        _ = await AppsInfoDismissal.save(host: host)
        #expect(host.profileServer.userData[.core] == ["default_panel": "home", "apps_info_dismissed": true])
        let after = await AppsInfoDismissal.isDismissed(host: host)
        #expect(after == true)
    }
}
#endif
