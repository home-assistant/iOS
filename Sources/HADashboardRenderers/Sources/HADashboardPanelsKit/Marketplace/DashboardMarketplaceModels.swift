import Foundation

/// The Marketplace models in use, one for a host: a repository's page reads the same list as the
/// page it is pushed over.
@MainActor
enum DashboardMarketplaceModels {
    private final class Box {
        weak var model: AnyObject?

        init(_ model: AnyObject) {
            self.model = model
        }
    }

    private static var boxes: [ObjectIdentifier: Box] = [:]

    /// The host's model while a page holds one, else a new one. A model holds its host, so that an
    /// identifier never means another host while its model is in use.
    static func model<Model: AnyObject>(for host: AnyObject, make: () -> Model) -> Model {
        let id = ObjectIdentifier(host)
        if let model = boxes[id]?.model as? Model {
            return model
        }
        boxes = boxes.filter { $0.value.model != nil }
        let model = make()
        boxes[id] = Box(model)
        return model
    }
}
