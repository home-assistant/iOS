import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The app's own pages stand where the web frontend would for the app coordinator: links,
/// notifications and shortcuts go to the page the app draws, or are said to have no native version.
///
/// `.sharedState`: installs a server in `Current`, swaps `URLOpener.shared` and presents in a
/// window of its own.
@Suite(.sharedState)
@MainActor
struct NativeHomeFrontendTests {
    @Test func aLinkToAPageGoesThereOnceThePagesAreKnown() async throws {
        try await withFrontend { _, viewModel, frontend, _ in
            await viewModel.start()

            try frontend.open(
                inline: #require(URL(string: "http://homeassistant.invalid:8123/hacs?tab=1")),
                avoidUnnecessaryReload: false
            )
            let said = await waitUntil { viewModel.router.unsupportedAction != nil }
            #expect(said)
            #expect(viewModel.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/hacs"))
            viewModel.router.unsupportedAction = nil

            try frontend.openPanel(#require(URL(string: "http://homeassistant.invalid:8123/hacs/repository/1")))
            let saidAgain = await waitUntil { viewModel.router.unsupportedAction != nil }
            #expect(saidAgain)
        }
    }

    @Test func aLinkToAFileOrTheAPIOpensOutsideTheApp() async throws {
        try await withFrontend { _, viewModel, frontend, _ in
            try await RecordingURLOpener.with { opener in
                let url = try #require(URL(string: "http://homeassistant.invalid:8123/local/plan.pdf"))
                frontend.open(inline: url, avoidUnnecessaryReload: true)
                #expect(opener.openedURLs.map(\.url) == [url])
                #expect(viewModel.router.unsupportedAction == nil)
            }
        }
    }

    @Test func theServersOwnAddressIsThePageTheAppOpensOn() async throws {
        try await withFrontend { stub, viewModel, frontend, roots in
            await viewModel.start()
            stub.sendStates()
            _ = await waitUntil { viewModel.context.states.all.count == 3 }
            viewModel.router.assist = NativeHomeAssistRequest()

            frontend.open(address: "/")
            #expect(roots() == 1)
            #expect(viewModel.router.assist == nil)

            // With an entity to show over it.
            frontend.open(address: "/?more-info-entity-id=light.kitchen")
            #expect(roots() == 2)
            let details = await waitUntil { viewModel.router.moreInfo?.entityId == "light.kitchen" }
            #expect(details)

            frontend.navigateToRoot()
            #expect(roots() == 3)
        }
    }

    /// Before the server's pages are known, the page the app was closed on waits for them. A link to
    /// the page the app opens on takes its place.
    @Test func aLinkToTheFirstPageLeavesOutThePageTheAppWasClosedOn() async throws {
        try await withFrontend { _, viewModel, frontend, roots in
            var moves: [String] = []
            viewModel.router.onMove = { moves.append($0) }
            frontend.restore(address: "/home/areas-kitchen")
            frontend.open(address: "/")

            await viewModel.start()
            let known = await waitUntil { viewModel.dashboard != nil }
            #expect(known)
            try await Task.sleep(for: .milliseconds(100))
            #expect(roots() == 1)
            #expect(moves.isEmpty)
        }
    }

    @Test func thePageTheAppWasClosedOnIsShownAgainWithoutAWord() async throws {
        try await withFrontend { _, viewModel, frontend, _ in
            await viewModel.start()
            var moves: [String] = []
            viewModel.router.onMove = { moves.append($0) }

            frontend.restore(address: "")
            frontend.restore(address: "/hacs")
            frontend.restore(address: "/home/areas-kitchen")
            let moved = await waitUntil { moves == ["/home/areas-kitchen"] }
            #expect(moved)
            #expect(viewModel.router.unsupportedAction == nil)
        }
    }

    @Test func assistIsShownTalkingToTheServerTheLinkNames() async throws {
        try await withFrontend { stub, viewModel, frontend, _ in
            frontend.showAssist(server: stub.server, pipelineId: "p1", startsListening: true)
            let assist = try #require(viewModel.router.assist)
            #expect(assist.pipelineId == "p1")
            #expect(assist.startsListening)
            #expect(assist.server(shown: stub.server) === stub.server)
        }
    }

    @Test func refreshingReadsTheHomeAgain() async throws {
        try await withFrontend { stub, viewModel, frontend, _ in
            frontend.refresh()
            let read = await waitUntil { viewModel.dashboard != nil }
            #expect(read)
            #expect(stub.connection.sentCommands.contains("config/area_registry/list"))
        }
    }

    @Test func whatTheFrontendPresentsGoesOnItsOwn() async throws {
        try await withFrontend { _, viewModel, frontend, _ in
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            let root = UIViewController()
            window.rootViewController = root
            window.isHidden = false
            defer {
                root.dismiss(animated: false)
                window.isHidden = true
                window.rootViewController = nil
            }
            frontend.window = window
            #expect(frontend.presentationWindow === window)
            // What the app's own screens are presented over, an entity's "add to" among them.
            viewModel.overlayPresenter = frontend
            #expect(viewModel.overlayPresenter === frontend)

            // Nothing presented: nothing to take down.
            var completed = 0
            frontend.dismissOverlayController(animated: false) { completed += 1 }
            #expect(completed == 1)

            // Something presented over the pages that the frontend did not present goes too.
            let details = UIViewController()
            root.present(details, animated: false)
            let presented = await waitUntil { root.presentedViewController === details }
            try #require(presented)
            #expect(frontend.overlayedController == nil)

            let overlay = UIViewController()
            frontend.presentOverlayController(controller: overlay, animated: false)
            let shown = await waitUntil { details.presentedViewController === overlay }
            #expect(shown)
            #expect(frontend.overlayedController === overlay)

            frontend.dismissOverlayController(animated: false) { completed += 1 }
            let overlayGone = await waitUntil { completed == 2 }
            #expect(overlayGone)
            #expect(root.presentedViewController === details)

            frontend.dismissOverlayController(animated: false) { completed += 1 }
            let allGone = await waitUntil { completed == 3 && root.presentedViewController == nil }
            #expect(allGone)
        }
    }

    @Test func anAddressNamesAPageOrTheRoot() throws {
        #expect(NativeHomeFrontend.isRoot(""))
        #expect(NativeHomeFrontend.isRoot("/"))
        #expect(NativeHomeFrontend.isRoot("/?more-info-entity-id=light.a"))
        #expect(NativeHomeFrontend.isRoot("#top"))
        #expect(!NativeHomeFrontend.isRoot("/home"))
        let withQuery = try #require(URL(string: "http://h/lovelace/0?edit=1"))
        let emptyQuery = try #require(URL(string: "http://h/lovelace/0?"))
        let noQuery = try #require(URL(string: "http://h/energy"))
        #expect(NativeHomeFrontend.address(of: withQuery) == "/lovelace/0?edit=1")
        #expect(NativeHomeFrontend.address(of: emptyQuery) == "/lovelace/0")
        #expect(NativeHomeFrontend.address(of: noQuery) == "/energy")
    }

    // MARK: - Helpers

    private func withFrontend(
        _ body: (NativeHomeServerStub, NativeHomeViewModel, NativeHomeFrontend, () -> Int) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub()
        let viewModel = NativeHomeViewModel(server: stub.server)
        var roots = 0
        let frontend = NativeHomeFrontend(viewModel: viewModel) { roots += 1 }
        #expect(frontend.server === stub.server)
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        try await body(stub, viewModel, frontend, { roots })
    }

    private func waitUntil(timeout: TimeInterval = 10, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                return false
            }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }
}
