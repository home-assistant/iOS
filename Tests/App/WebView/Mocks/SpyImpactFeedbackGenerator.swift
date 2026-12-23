import Shared
import UIKit

final class SpyImpactFeedbackGenerator: ImpactFeedbackGeneratorProtocol {
    enum Feedback: Equatable {
        case impact(UIImpactFeedbackGenerator.FeedbackStyle)
        case notification(UINotificationFeedbackGenerator.FeedbackType)
        case selection
    }

    private(set) var feedbacks: [Feedback] = []
    /// How many times the generators were readied.
    private(set) var preparations = 0

    func impactOccurred() {
        impactOccurred(style: .medium)
    }

    func impactOccurred(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        feedbacks.append(.impact(style))
    }

    func notificationOccurred(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        feedbacks.append(.notification(type))
    }

    func selectionChanged() {
        feedbacks.append(.selection)
    }

    func prepare() {
        preparations += 1
    }
}
