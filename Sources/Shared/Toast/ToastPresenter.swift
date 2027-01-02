import SFSafeSymbols
import SwiftUI

/// Holds the currently presented toast and drives auto-dismissal. Pure state — the toast is rendered
/// by the SwiftUI `toastOverlay()` modifier attached at the app root.
///
/// Example:
/// ```swift
/// if #available(iOS 18, macOS 15, *) {
///     ToastPresenter.shared.show(
///         id: "my-toast",
///         symbol: .checkmarkSealFill,
///         symbolForegroundStyle: (.white, .green),
///         title: "Success",
///         message: "Operation completed",
///         duration: 4
///     )
/// }
/// ```
@available(iOS 18, macOS 15, *)
@MainActor
public final class ToastPresenter: ObservableObject {
    public static let shared = ToastPresenter()

    @Published public private(set) var toast: Toast?

    /// Where the toast is drawn, in its window's coordinates, as `ToastView` last laid it out.
    var toastFrame: CGRect = .zero

    /// How far around a persistent toast still counts as the toast, so its close button, which sits on
    /// its corner, and a swipe that starts just off its edge reach it.
    static let persistentTouchMargin: CGFloat = 16

    private var autoDismissTask: Task<Void, Never>?
    /// The persistent toast a standard one is covering, shown again once that one goes.
    private var coveredPersistentToast: Toast?

    public init() {}

    public func show(
        id: String,
        symbol: SFSymbol,
        symbolFont: Font = .system(size: 35),
        symbolForegroundStyle: (Color, Color),
        title: String,
        message: String? = nil,
        duration: TimeInterval? = nil
    ) {
        show(
            toast: Toast(
                id: id,
                symbol: symbol,
                symbolFont: symbolFont,
                symbolForegroundStyle: symbolForegroundStyle,
                title: title,
                message: message ?? ""
            ),
            duration: duration
        )
    }

    /// Shows `toast`, dismissing it after `duration` unless it is persistent.
    public func show(toast: Toast, duration: TimeInterval? = nil) {
        autoDismissTask?.cancel()
        autoDismissTask = nil
        if let current = self.toast, current.style == .persistent, toast.style == .standard {
            coveredPersistentToast = current
        } else if toast.style == .persistent {
            coveredPersistentToast = nil
        }
        self.toast = toast

        guard let duration, toast.style == .standard else { return }
        autoDismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            self?.hide(id: toast.id)
        }
    }

    public func hide(id: String) {
        guard toast?.id == id else { return }
        hideCurrent()
    }

    /// Whether a touch at `point` belongs to the toast: only a toast with an action, or a persistent one
    /// the user has to dismiss, takes touches, and only on itself.
    func acceptsTouch(at point: CGPoint) -> Bool {
        guard let toast else { return false }
        switch toast.style {
        case .persistent:
            return toastFrame.insetBy(dx: -Self.persistentTouchMargin, dy: -Self.persistentTouchMargin)
                .contains(point)
        case .standard:
            return toast.action != nil && toastFrame.contains(point)
        }
    }

    /// Runs the tapped toast's action and dismisses it.
    public func performAction() {
        guard let action = toast?.action else { return }
        hideCurrent()
        action()
    }

    /// Hides the toast on screen. A persistent toast a standard one was covering comes back.
    public func hideCurrent() {
        autoDismissTask?.cancel()
        autoDismissTask = nil
        toast = coveredPersistentToast
        coveredPersistentToast = nil
    }
}
