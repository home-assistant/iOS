import SFSafeSymbols
import Shared
import SwiftUI

/// The watch home screen's buttons in the navigation bar: reload and Assist, or Done while editing.
@available(watchOS 10.0, *)
struct WatchHomeToolbar: ToolbarContent {
    @ObservedObject var viewModel: WatchHomeViewModel
    let isEditing: Bool
    let onDone: () -> Void
    let onAssist: () -> Void
    let onAdd: () -> Void

    /// The bar fills its buttons with the tint, and the app's own is for Assist and Done.
    private static let defaultTint: Color? = nil

    var body: some ToolbarContent {
        if isEditing {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: onDone) {
                    Image(systemSymbol: .checkmark)
                        .foregroundStyle(.white)
                }
                .tint(.haPrimary)
                .accessibilityLabel(Text(verbatim: L10n.doneLabel))
            }
        } else {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    viewModel.requestConfig(userInitiated: true)
                } label: {
                    Image(systemSymbol: .arrowCounterclockwise)
                        .foregroundStyle(.white)
                }
                .tint(Self.defaultTint)
                .accessibilityLabel(Text(verbatim: L10n.Watch.Config.Assist.reload))
            }
            ToolbarItem(placement: .topBarTrailing) {
                // The add button is only up here when Assist isn't configured.
                if viewModel.showAssist {
                    assistButton
                } else {
                    Button(action: onAdd) {
                        Image(systemSymbol: .plus)
                            .foregroundStyle(.white)
                    }
                    .tint(Self.defaultTint)
                    .accessibilityLabel(Text(verbatim: L10n.Watch.Config.Add.title))
                }
            }
        }
    }

    private var assistButton: some View {
        Button(action: onAssist) {
            Image(uiImage: MaterialDesignIcons.messageProcessingOutlineIcon.image(
                ofSize: .init(width: 24, height: 24),
                color: .white
            ))
        }
        .tint(.haPrimary)
        .accessibilityLabel(Text(verbatim: L10n.Watch.Config.Assist.title))
        .modify { view in
            if #available(watchOS 11, *) {
                view.handGestureShortcut(.primaryAction)
            } else {
                view
            }
        }
    }
}

#if DEBUG
@available(watchOS 10.0, *)
#Preview {
    NavigationStack {
        List {}
            .toolbar {
                WatchHomeToolbar(viewModel: .init(), isEditing: false, onDone: {}, onAssist: {}, onAdd: {})
            }
    }
}
#endif
