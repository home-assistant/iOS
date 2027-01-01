import SwiftUI

/// The way out of a sheet that makes something or changes it, first in its bar. Something new was
/// not there before, so leaving is closing: the system's close button. Leaving what exists gives up
/// a change to it, which "Cancel" says in words.
public struct DashboardDismissButton: View {
    @Environment(\.dismiss) private var dismiss
    private let isNew: Bool
    private let cancelTitle: String
    private let onCancel: () -> Void

    /// - Parameters:
    ///   - isNew: Whether the sheet makes something, rather than changing what exists.
    ///   - cancelTitle: "Cancel" in the user's language.
    ///   - onCancel: Called when a change is given up, before the sheet leaves.
    public init(isNew: Bool, cancelTitle: String, onCancel: @escaping () -> Void = {}) {
        self.isNew = isNew
        self.cancelTitle = cancelTitle
        self.onCancel = onCancel
    }

    public var body: some View {
        if isNew {
            CloseButton()
        } else {
            Button(cancelTitle) {
                onCancel()
                dismiss()
            }
        }
    }
}

#Preview("New") {
    NavigationStack {
        Color.clear.toolbar {
            ToolbarItem(placement: .cancellationAction) {
                DashboardDismissButton(isNew: true, cancelTitle: "Cancel")
            }
        }
    }
}

#Preview("Existing") {
    NavigationStack {
        Color.clear.toolbar {
            ToolbarItem(placement: .cancellationAction) {
                DashboardDismissButton(isNew: false, cancelTitle: "Cancel")
            }
        }
    }
}
