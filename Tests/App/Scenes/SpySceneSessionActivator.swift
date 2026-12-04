@testable import HomeAssistant
import UIKit

/// Records the scene requests the app makes instead of passing them to the application, which would open
/// or close real windows in the test host. Reports the host's real scenes unless told otherwise.
final class SpySceneSessionActivator: SceneSessionActivating {
    struct Request {
        let session: UISceneSession?
        let userActivity: NSUserActivity?
        let errorHandler: ((any Error) -> Void)?
    }

    var connectedScenes: Set<UIScene> = UIApplication.shared.connectedScenes
    var supportsMultipleScenes = true
    var applicationState: UIApplication.State = .active
    private(set) var requests: [Request] = []
    private(set) var activatedSessions: [UISceneSession?] = []
    private(set) var destroyedSessions: [UISceneSession] = []

    func requestSceneSessionActivation(
        _ sceneSession: UISceneSession?,
        userActivity: NSUserActivity?,
        options: UIScene.ActivationRequestOptions?,
        errorHandler: ((any Error) -> Void)?
    ) {
        requests.append(Request(session: sceneSession, userActivity: userActivity, errorHandler: errorHandler))
    }

    @available(iOS 17.0, *)
    func activateSceneSession(for request: UISceneSessionActivationRequest, errorHandler: ((any Error) -> Void)?) {
        activatedSessions.append(request.session)
    }

    func requestSceneSessionDestruction(
        _ sceneSession: UISceneSession,
        options: UISceneDestructionRequestOptions?,
        errorHandler: ((any Error) -> Void)?
    ) {
        destroyedSessions.append(sceneSession)
    }
}
