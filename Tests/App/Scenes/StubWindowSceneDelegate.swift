import UIKit

/// A scene delegate with nothing behind it, for handing to the resolvers `SceneManager` keeps for scenes
/// it asked for.
final class StubWindowSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
}
