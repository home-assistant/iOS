import SFSafeSymbols
import Shared
import SwiftUI

/// The two buttons of a page that only applies what was picked when it is confirmed: cancel at the
/// bottom left, confirm at the bottom right. Before watchOS 10 there is no bottom bar, so confirm
/// goes to the top and the back button cancels.
struct WatchEntityConfirmBar: ViewModifier {
    let onCancel: () -> Void
    let onConfirm: () -> Void

    func body(content: Content) -> some View {
        if #available(watchOS 10.0, *) {
            content.toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button(action: onCancel) {
                        Image(systemSymbol: .xmark)
                    }
                    .accessibilityLabel(Text(verbatim: L10n.cancelLabel))
                    Spacer()
                    Button(action: onConfirm) {
                        Image(systemSymbol: .checkmark)
                    }
                    .accessibilityLabel(Text(verbatim: L10n.doneLabel))
                }
            }
        } else {
            content.toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: onConfirm) {
                        Image(systemSymbol: .checkmark)
                    }
                    .accessibilityLabel(Text(verbatim: L10n.doneLabel))
                }
            }
        }
    }
}
