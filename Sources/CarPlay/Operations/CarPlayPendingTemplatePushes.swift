#if !os(macOS)
import CarPlay
import Foundation

private var pendingTemplatePushesKey: UInt8 = 0

/// Templates handed to `pushTemplate` whose completion hasn't run yet, kept per interface controller.
///
/// `templates` can lag a push that hasn't settled, so two quick taps both saw room for one more
/// template and CarPlay raised `clientExceededHierarchyDepthLimit` on the second.
final class CarPlayPendingTemplatePushes {
    private(set) var templates: [CPTemplate] = []
    /// The most templates there can be on a stack, root included: every push so far may be on the same
    /// one. Each tab has its own, so what CarPlay tells of one doesn't lower this for the others.
    private(set) var maximumDepth = 1
    private let pushed = NSHashTable<CPTemplate>.weakObjects()

    static func of(_ navigator: AnyObject) -> CarPlayPendingTemplatePushes {
        let existing = objc_getAssociatedObject(navigator, &pendingTemplatePushesKey)
        if let existing = existing as? CarPlayPendingTemplatePushes {
            return existing
        }
        let pushes = CarPlayPendingTemplatePushes()
        objc_setAssociatedObject(
            navigator,
            &pendingTemplatePushesKey,
            pushes,
            .OBJC_ASSOCIATION_RETAIN_NONATOMIC
        )
        return pushes
    }

    func add(_ template: CPTemplate) {
        templates.append(template)
        pushed.add(template)
        maximumDepth += 1
    }

    func wasPushed(_ template: CPTemplate) -> Bool {
        pushed.contains(template)
    }

    func remove(_ template: CPTemplate) {
        if let index = templates.firstIndex(where: { $0 === template }) {
            templates.remove(at: index)
        }
    }
}
#endif
