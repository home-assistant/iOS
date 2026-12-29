@testable import HomeAssistant
import Testing
import UIKit

/// How the scene manager asks for windows: activating any scene for an activity (an existing one when
/// there is one). Every request goes to a spy, so nothing opens in the test host.
@MainActor
struct SceneManagerActivationTests {
    private enum TestError: Error {
        case failed
    }

    private func makeSUT() -> (SceneManager, SpySceneSessionActivator) {
        let spy = SpySceneSessionActivator()
        let sut = SceneManager()
        sut.application = { spy }
        return (sut, spy)
    }

    @Test func activatingASceneWithoutOneOpenAsksForANewOne() throws {
        let (sut, spy) = makeSUT()
        spy.connectedScenes = []

        sut.activateAnyScene(for: .settings)

        let request = try #require(spy.requests.first)
        #expect(spy.requests.count == 1)
        #expect(request.session == nil)
        #expect(request.userActivity?.activityType == SceneActivity.settings.activityIdentifier)
        #expect(request.userActivity?.targetContentIdentifier == SceneActivity.settings.activityIdentifier)
        // UIKit reports errors even for requests that worked; they are only logged.
        request.errorHandler?(TestError.failed)
    }

    @Test func activatingASceneCarriesTheUserInfo() throws {
        let (sut, spy) = makeSUT()
        spy.connectedScenes = []

        sut.activateAnyScene(for: .assist, with: ["server": "abc"])

        let request = try #require(spy.requests.first)
        #expect(request.session == nil)
        #expect(request.userActivity?.activityType == SceneActivity.assist.activityIdentifier)
        #expect(request.userActivity?.userInfo?["server"] as? String == "abc")
        request.errorHandler?(TestError.failed)
    }

    /// The host's own scenes are looked through, and none of them is a Settings window.
    @Test func activatingAKindOfSceneThatIsNotOpenAsksForANewOneAmongTheOpenScenes() throws {
        let (sut, spy) = makeSUT()

        sut.activateAnyScene(for: .settings)

        #expect(spy.requests.count == 1)
        #expect(spy.requests.allSatisfy { $0.session == nil })
    }

    @Test func supportForMultipleScenesComesFromTheApplication() {
        let (sut, spy) = makeSUT()

        spy.supportsMultipleScenes = false
        #expect(!sut.supportsMultipleScenes)
        spy.supportsMultipleScenes = true
        #expect(sut.supportsMultipleScenes)
    }

    /// The test host's own window stands in for an open main window.
    private func makeSUTWithAnOpenMainWindow() throws -> (SceneManager, SpySceneSessionActivator, UIWindowScene) {
        let (sut, spy) = makeSUT()
        let hostScene = try #require(spy.connectedScenes.compactMap { $0 as? UIWindowScene }.first {
            $0.activationState == .foregroundActive
        })
        spy.connectedScenes = [hostScene]
        sut.activityOfScene = { $0 === hostScene ? .webView : nil }
        return (sut, spy, hostScene)
    }

    @Test func activatingAKindOfSceneThatIsOpenBringsThatSceneForward() throws {
        let (sut, spy, hostScene) = try makeSUTWithAnOpenMainWindow()

        sut.activateAnyScene(for: .webView)
        sut.activateAnyScene(for: .settings)

        #expect(spy.requests.map(\.session) == [hostScene.session, nil])
    }

    @Test func aNewWindowIsAskedForAlsoWhenOneIsOpen() throws {
        let (sut, spy, _) = try makeSUTWithAnOpenMainWindow()
        let page = NewWindowPage(serverId: "abc", path: "/energy")

        sut.openNewWindow(showing: page)

        let request = try #require(spy.requests.first)
        #expect(spy.requests.count == 1)
        #expect(request.session == nil)
        #expect(request.userActivity.flatMap { NewWindowPage(activity: $0) } == page)
        request.errorHandler?(TestError.failed)
    }
}
