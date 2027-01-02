import HADashboardUIKit
import SwiftUI

/// A list of points of a Cloud card, each behind its bullet: the frontend's `ul` in a card.
struct DashboardCloudBullets: View {
    private let points: [String]

    init(_ points: [String]) {
        self.points = points
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            ForEach(Array(points.enumerated()), id: \.offset) { point in
                HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
                    Text(verbatim: "•")
                    Text(point.element)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(DesignSystem.Font.body)
                .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    DashboardCloudBullets(["Up-to-date sensors and location.", "Presence automations keep running."])
        .padding()
}
