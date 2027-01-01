import Shared
import SwiftUI

#if !targetEnvironment(macCatalyst)
/// The spinner that says the server is being reached, as the first of the items at the end of the
/// bar and there only while it turns. The title or the view picker starts at the bar's edge
/// whether it is there or not, and the buttons after it stay where they are.
@available(iOS 27.0, *)
struct NativeHomeConnectingItem: ToolbarContent {
    private enum Constants {
        static let size: CGFloat = 24
    }

    @ObservedObject var viewModel: NativeHomeViewModel

    var body: some ToolbarContent {
        if let message = viewModel.connectingMessage {
            // It is about the page: it stays in the bar across the top where a phone gathers its
            // buttons at the side.
            if #available(iOS 27.1, *) {
                item(message: message)
                    .axisBehavior(.horizontalOnly)
            } else {
                item(message: message)
            }
        }
    }

    private func item(message: String) -> some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            ProgressView()
                // A style of its own here would let the tabs' tint through.
                .haSystemSpinners()
                .frame(width: Constants.size, height: Constants.size)
                .accessibilityLabel(message)
        }
        // It is no button, so it has no glass, and it is never what the bar puts away.
        .sharedBackgroundVisibility(.hidden)
        .visibilityPriority(.high)
    }
}

@available(iOS 27.0, *)
#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                NativeHomeConnectingItem(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
            }
    }
}
#endif
