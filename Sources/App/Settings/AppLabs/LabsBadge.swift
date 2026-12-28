import Shared
import SwiftUI

/// Marks something as experimental, next to its name. "Labs" is a name, so it is never translated.
struct LabsBadge: View {
    var body: some View {
        Text(verbatim: "Labs")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.horizontal, DesignSystem.Spaces.one)
            .padding(.vertical, DesignSystem.Spaces.micro)
            .background(Color(uiColor: .tertiarySystemFill), in: Capsule())
            .fixedSize()
    }
}

#Preview {
    List {
        HStack {
            Text("Home")
            LabsBadge()
        }
    }
}
