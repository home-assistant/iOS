import Shared
import SwiftUI

/// A line over the bottom of the screen, which takes no focus: it is only to be read.
struct TVNoticeView: View {
    enum Style {
        /// Something is going on, and will be over by itself.
        case progress
        /// Something the remote can do.
        case hint
    }

    let text: String
    let style: Style

    var body: some View {
        HStack(spacing: 20) {
            switch style {
            case .progress:
                ProgressView()
            case .hint:
                MaterialIcon(icon: .gestureTapHoldIcon, size: 36)
            }
            Text(text)
                .font(.system(size: 27, weight: .medium))
        }
        .padding(.horizontal, 36)
        .padding(.vertical, 20)
        .background(.regularMaterial, in: Capsule())
        .padding(.bottom, 40)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        TVNoticeView(text: "Not connected to Home. Reconnecting…", style: .progress)
        TVNoticeView(text: "Hold Select for details", style: .hint)
    }
}
