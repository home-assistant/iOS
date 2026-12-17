import Combine

/// Remembers where a cover was asked to go until it gets there, stops, or gives up: the
/// frontend's `CoverRequestController`.
///
/// It is what lets the details show "Requested 70%" and keep the handle at 70 while the cover is
/// still at 40.
@MainActor
public final class CoverRequestTracker: ObservableObject {
    @Published public private(set) var request: CoverRequest?
    private var startValue: Double?
    private var hasMoved = false

    public init() {}

    public func clear() {
        set(nil)
    }

    /// A value was sent to the cover.
    public func didSend(value: Double, mode: CoverControlMode, cover: CoverRules) {
        let start = cover.currentValue(mode)?.rounded()
        set(start == value ? nil : CoverRequest(mode: mode, value: value))
        startValue = start
    }

    /// One of the cover's buttons was pressed.
    public func didSend(_ action: CoverAction, mode: CoverControlMode, cover: CoverRules) {
        guard let value = cover.endValue(of: action, mode: mode) else {
            // A stop ends whatever was asked of the same part of the cover.
            if request?.mode == mode {
                set(nil)
            }
            return
        }
        didSend(value: value, mode: mode, cover: cover)
    }

    /// The cover's state changed: the request is over once the cover is where it was asked to
    /// be, or has moved and stopped somewhere else.
    public func stateDidChange(_ cover: CoverRules) {
        guard let request else {
            return
        }
        let value = cover.currentValue(request.mode)?.rounded()
        if value == request.value {
            set(nil)
            return
        }
        if cover.isMoving {
            hasMoved = true
            return
        }
        if hasMoved || (value != nil && value != startValue) {
            set(nil)
        }
    }

    private func set(_ newRequest: CoverRequest?) {
        if request != newRequest {
            request = newRequest
        }
        hasMoved = false
    }
}
