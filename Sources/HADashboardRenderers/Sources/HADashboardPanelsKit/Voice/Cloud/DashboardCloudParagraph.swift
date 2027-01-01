import HADashboardUIKit
import SwiftUI

/// A paragraph of a Cloud card: what the frontend writes in its secondary colour under a card's
/// title, over as many lines as it needs.
struct DashboardCloudParagraph: View {
    private let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(DesignSystem.Font.body)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    DashboardCloudParagraph("Makes camera feeds and Music Assistant streaming faster and more reliable.")
        .padding()
}
