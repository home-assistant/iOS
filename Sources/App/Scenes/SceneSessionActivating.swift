import UIKit

/// The scene requests the app makes of the application, behind a protocol so tests can watch them instead
/// of opening or closing real windows.
protocol SceneSessionActivating: AnyObject {
    var connectedScenes: Set<UIScene> { get }
    var supportsMultipleScenes: Bool { get }
    var applicationState: UIApplication.State { get }

    func requestSceneSessionActivation(
        _ sceneSession: UISceneSession?,
        userActivity: NSUserActivity?,
        options: UIScene.ActivationRequestOptions?,
        errorHandler: ((any Error) -> Void)?
    )

    @available(iOS 17.0, *)
    func activateSceneSession(for request: UISceneSessionActivationRequest, errorHandler: ((any Error) -> Void)?)

    func requestSceneSessionDestruction(
        _ sceneSession: UISceneSession,
        options: UISceneDestructionRequestOptions?,
        errorHandler: ((any Error) -> Void)?
    )
}

extension UIApplication: SceneSessionActivating {}
