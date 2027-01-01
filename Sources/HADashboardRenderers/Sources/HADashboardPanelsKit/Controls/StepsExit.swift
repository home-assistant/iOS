import SwiftUI
import UIKit

/// The way out of a flow whose steps are pages (``PushedSteps``), from any of its steps.
///
/// A sheet is dismissed. A flow that was pushed on a stack cannot dismiss itself once its steps cover its
/// first page, nor is that page told that it should: the stack goes back to the page the flow was opened
/// from at once, as it does when that page is picked from the back button's menu.
@MainActor
public final class StepsExit: ObservableObject {
    /// Stands on the flow's first page.
    fileprivate weak var marker: UIViewController?

    public init() {}

    /// Leaves the flow.
    ///
    /// - Parameters:
    ///   - isPushed: Whether the flow was pushed on a stack, rather than shown in a sheet.
    ///   - dismiss: The dismissal of what the flow is shown in.
    public func leave(isPushed: Bool, or dismiss: DismissAction) {
        if !isPushed || !goBack() {
            dismiss()
        }
    }

    /// Goes back to the page before the flow's first. Whether there is one.
    private func goBack() -> Bool {
        guard let marker, let stack = marker.navigationController,
              let first = stack.viewControllers.firstIndex(where: { marker.isInside($0) }), first > 0 else {
            return false
        }
        stack.popToViewController(stack.viewControllers[first - 1], animated: true)
        return true
    }
}

public extension View {
    /// Marks the first page of a flow, which `exit` leaves.
    func stepsExit(_ exit: StepsExit) -> some View {
        background(StepsExitMarker(exit: exit).accessibilityHidden(true))
    }
}

private struct StepsExitMarker: UIViewControllerRepresentable {
    let exit: StepsExit

    func makeUIViewController(context: Context) -> UIViewController {
        let marker = UIViewController()
        marker.view.isUserInteractionEnabled = false
        marker.view.backgroundColor = .clear
        exit.marker = marker
        return marker
    }

    func updateUIViewController(_ marker: UIViewController, context: Context) {}
}

private extension UIViewController {
    func isInside(_ page: UIViewController) -> Bool {
        self === page || parent?.isInside(page) == true
    }
}

private struct StepsExitPreview: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var exit = StepsExit()

    var body: some View {
        Button("Leave") { exit.leave(isPushed: true, or: dismiss) }
            .stepsExit(exit)
    }
}

#Preview {
    NavigationStack {
        NavigationLink("Open") { StepsExitPreview() }
    }
}
