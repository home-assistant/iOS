#if os(tvOS)
import SwiftUI

/// Where the remote goes from one of several things scattered over a picture.
///
/// The system only looks straight ahead of what has focus, which is right for a grid and leaves the
/// remote stuck on a floor plan, where hardly anything is in line with anything else.
enum TVFocusMove {
    /// The nearest of the others in a direction, one straight ahead before one to the side. `nil` when
    /// there is none, and focus leaves the picture.
    static func next<ID: Hashable>(
        from current: ID,
        towards direction: MoveCommandDirection,
        among frames: [ID: CGRect]
    ) -> ID? {
        guard let start = frames[current] else {
            return nil
        }
        return frames
            .filter { $0.key != current }
            .compactMap { id, frame in
                distance(from: start, to: frame, towards: direction).map { (id: id, distance: $0) }
            }
            .min { $0.distance < $1.distance }?
            .id
    }

    private static func distance(
        from start: CGRect,
        to frame: CGRect,
        towards direction: MoveCommandDirection
    ) -> CGFloat? {
        let x = frame.midX - start.midX
        let y = frame.midY - start.midY
        let (ahead, aside): (CGFloat, CGFloat) = switch direction {
        case .up: (-y, abs(x))
        case .down: (y, abs(x))
        case .left: (-x, abs(y))
        case .right: (x, abs(y))
        @unknown default: (0, 0)
        }
        // Something almost level with where the remote is, is to the side and not ahead.
        guard ahead > 0, ahead >= aside * minimumSlope else {
            return nil
        }
        return ahead + aside * sidewaysCost
    }

    private static let minimumSlope: CGFloat = 0.25
    private static let sidewaysCost: CGFloat = 2
}
#endif
