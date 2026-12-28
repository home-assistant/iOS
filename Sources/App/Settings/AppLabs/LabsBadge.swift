import Shared
import SwiftUI

/// Marks something as experimental, next to its name.
struct LabsBadge: View {
    var body: some View {
        Text(FrontendStrings.uiPanelConfigLabsCaption)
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
