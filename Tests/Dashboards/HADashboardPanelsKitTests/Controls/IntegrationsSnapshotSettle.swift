#if os(iOS)
import SwiftUI

/// Keeps the renderer waiting for a moment: it draws once no spinner turns, so a spinner too faint
/// to see turns over the page until the time is up.
struct IntegrationsSnapshotSettle<Content: View>: View {
    let seconds: TimeInterval
    @ViewBuilder let content: Content
    @State private var isSettled = false

    var body: some View {
        content
            .overlay {
                if !isSettled, seconds > 0 {
                    ProgressView()
                        .opacity(0.02)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(seconds))
                isSettled = true
            }
    }
}

#Preview {
    IntegrationsSnapshotSettle(seconds: 1) {
        Text(verbatim: "A page")
    }
}
#endif
