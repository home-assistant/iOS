@testable import HomeAssistant
import PromiseKit
import Testing
import UIKit

/// How the scene manager asks for windows: activating any scene for an activity (an existing one when
/// there is one), and asking for a scene of a given kind, which waits until the new scene reports in.
/// Every request goes to a spy, so nothing opens in the test host.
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
        _ = sut.scene(for: SceneQuery<StubWindowSceneDelegate>(activity: .settings))

        #expect(spy.requests.count == 2)
        #expect(spy.requests.allSatisfy { $0.session == nil })
    }

    @Test func supportForMultipleScenesComesFromTheApplication() {
        let (sut, spy) = makeSUT()

        spy.supportsMultipleScenes = false
        #expect(!sut.supportsMultipleScenes)
        spy.supportsMultipleScenes = true
        #expect(sut.supportsMultipleScenes)
    }

    @Test func aRequestedSceneResolvesOnceItReportsInWithTheRequestToken() async throws {
        let (sut, spy) = makeSUT()
        spy.connectedScenes = []

        let promise = sut.scene(for: SceneQuery<StubWindowSceneDelegate>(activity: .settings))

        let request = try #require(spy.requests.first)
        let activity = try #require(request.userActivity)
        #expect(request.session == nil)
        #expect(activity.activityType == SceneActivity.settings.activityIdentifier)
        #expect(activity.userInfo?["resolver"] is String)
        #expect(!promise.isFulfilled)
        request.errorHandler?(TestError.failed)

        // A scene that reports in with another request's token resolves nothing.
        let unrelated = NSUserActivity(activityType: SceneActivity.settings.activityIdentifier)
        unrelated.userInfo = ["resolver": "someone-else"]
        let unrelatedResolver: (StubWindowSceneDelegate) -> Void = sut.pendingResolver(from: [unrelated])
        unrelatedResolver(StubWindowSceneDelegate())
        #expect(!promise.isFulfilled)

        let delegate = StubWindowSceneDelegate()
        let resolver: (StubWindowSceneDelegate) -> Void = sut.pendingResolver(from: [activity])
        resolver(delegate)

        let resolved = await promise.async()
        #expect(resolved === delegate)
    }

    @Test func withoutMultipleScenesTheNextSceneResolvesEveryPendingRequest() async {
        let (sut, spy) = makeSUT()
        spy.connectedScenes = []
        spy.supportsMultipleScenes = false

        let promise = sut.scene(for: SceneQuery<StubWindowSceneDelegate>(activity: .webView))
        #expect(spy.requests.isEmpty)

        let delegate = StubWindowSceneDelegate()
        let resolver: (StubWindowSceneDelegate) -> Void = sut.pendingResolver(from: [])
        resolver(delegate)

        let resolved = await promise.async()
        #expect(resolved === delegate)
    }

    @Test func aSceneOfAnotherKindDoesNotResolveTheRequest() async {
        let (sut, spy) = makeSUT()
        spy.connectedScenes = []
        spy.supportsMultipleScenes = false

        let promise = sut.scene(for: SceneQuery<StubWindowSceneDelegate>(activity: .webView))
        let resolver: (NSObject) -> Void = sut.pendingResolver(from: [])
        resolver(NSObject())
        // The resolvers run from the main queue; once it has drained, the mismatch has been seen.
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }

        #expect(!promise.isFulfilled)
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

    @Test func aSceneThatIsAlreadyActiveIsHandedOverAsItIs() async throws {
        let (sut, spy, hostScene) = try makeSUTWithAnOpenMainWindow()

        let delegate = await sut.scene(for: SceneQuery<any UIWindowSceneDelegate>(activity: .webView)).async()

        #expect(delegate === hostScene.delegate)
        #expect(spy.requests.isEmpty)
        #expect(spy.activatedSessions.isEmpty)
    }
}
