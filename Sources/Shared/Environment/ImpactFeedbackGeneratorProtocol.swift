#if os(iOS) || os(macOS)
import Foundation
import HAUtilities
#if os(iOS)
import UIKit
#endif

public protocol ImpactFeedbackGeneratorProtocol {
    func impactOccurred()
    func impactOccurred(style: UIImpactFeedbackGenerator.FeedbackStyle)
    func notificationOccurred(_ type: UINotificationFeedbackGenerator.FeedbackType)
    /// A value moved a step or another option was picked: the tick of a picker wheel.
    func selectionChanged()
    /// Readies what a tap is felt with, when a touch goes down on what may answer it with a haptic.
    func prepare()
}

/// Plays the app's haptics with generators that are kept, and readied again after each haptic and
/// whenever a touch goes down (`prepare()`): one made for a single haptic and never readied starts
/// the Taptic Engine cold, and the haptic then comes a moment after the tap it answers.
final class ImpactFeedbackGenerator: ImpactFeedbackGeneratorProtocol {
    private var impacts: [UIImpactFeedbackGenerator.FeedbackStyle: UIImpactFeedbackGenerator] = [:]
    private lazy var notification = UINotificationFeedbackGenerator()
    private lazy var selection = UISelectionFeedbackGenerator()

    /// The generator of one strength of impact, made the first time it is asked for.
    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle) -> UIImpactFeedbackGenerator {
        if let generator = impacts[style] {
            return generator
        }
        let generator = UIImpactFeedbackGenerator(style: style)
        impacts[style] = generator
        return generator
    }

    func impactOccurred() {
        impactOccurred(style: .medium)
    }

    func impactOccurred(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = impact(style: style)
        generator.impactOccurred()
        // Ready for the next one.
        generator.prepare()
    }

    func notificationOccurred(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        notification.notificationOccurred(type)
        notification.prepare()
    }

    func selectionChanged() {
        selection.selectionChanged()
        selection.prepare()
    }

    /// What a tap on a control or a card is felt with: a light impact, or a notification when it
    /// warns or fails.
    func prepare() {
        impact(style: .light).prepare()
        notification.prepare()
    }
}
#endif
