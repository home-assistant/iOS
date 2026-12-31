#if os(watchOS)
import SFSafeSymbols
import SwiftUI

/// Marks a state that may no longer be how things are: the server hasn't been heard in a while.
struct WatchStaleBadge: View {
    /// What the badge means, for VoiceOver.
    let label: String
    var size: CGFloat = 12

    var body: some View {
        Image(systemSymbol: .exclamationmarkCircleFill)
            .symbolRenderingMode(.palette)
            .foregroundStyle(.black, .orange)
            .font(.system(size: size))
            .accessibilityLabel(label)
    }
}

#Preview {
    WatchStaleBadge(label: "This value may be out of date.")
}
#endif
