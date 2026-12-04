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
    private(set) var requests: [Request] = []
    private(set) var destroyedSessions: [UISceneSession] = []

    func requestSceneSessionActivation(
        _ sceneSession: UISceneSession?,
        userActivity: NSUserActivity?,
        options: UIScene.ActivationRequestOptions?,
        errorHandler: ((any Error) -> Void)?
    ) {
        requests.append(Request(session: sceneSession, userActivity: userActivity, errorHandler: errorHandler))
    }

    func requestSceneSessionDestruction(
        _ sceneSession: UISceneSession,
        options: UISceneDestructionRequestOptions?,
        errorHandler: ((any Error) -> Void)?
    ) {
        destroyedSessions.append(sceneSession)
    }
}
