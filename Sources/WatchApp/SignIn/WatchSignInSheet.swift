import Shared
import SwiftUI

/// The sign-in over the home screen: the question first when nobody asked for it, the code at once
/// otherwise.
struct WatchSignInSheet: View {
    enum Start: Identifiable {
        case prompt
        case code

        var id: Self { self }
    }

    let start: Start

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var status = WatchSignInStatus.shared
    @State private var isShowingCode = false

    var body: some View {
        NavigationStack {
            switch start {
            case .prompt:
                WatchSignInPromptView(
                    endedServerName: status.ended.first?.info.name,
                    onShowCode: { isShowingCode = true },
                    onNotNow: { dismiss() }
                )
                // "Not Now" is the way out, and the bar's own would be a second one.
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(isPresented: $isShowingCode) {
                    WatchSignInView { dismiss() }
                        .toolbar(.visible, for: .navigationBar)
                }
            case .code:
                WatchSignInView { dismiss() }
            }
        }
        // What is behind would show through, the blue row above all.
        .background(Color.black.ignoresSafeArea())
    }
}

#Preview {
    WatchSignInSheet(start: .prompt)
}
