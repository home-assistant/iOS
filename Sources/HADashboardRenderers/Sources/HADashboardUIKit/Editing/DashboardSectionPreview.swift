import SwiftUI

/// A section as a dashboard draws it, for the dashboard's editor: an automatic one as its strategy
/// writes it, and how one looks while its settings are edited (`hui-section` with `preview`).
///
/// Its cards still answer to a tap; what edits it covers that.
public struct DashboardSectionPreview: View {
    private let section: HADashboardSection
    private let columnSpan: Int

    /// - Parameter columnSpan: how many columns of the view it is drawn over.
    public init(section: HADashboardSection, columnSpan: Int = 1) {
        self.section = section
        self.columnSpan = columnSpan
    }

    public var body: some View {
        DashboardSectionView(section: section, columnSpan: max(1, columnSpan))
    }
}

#Preview {
    DashboardSectionPreview(section: HADashboardParser.view(from: [
        "type": "sections",
        "sections": [["cards": [["type": "heading", "heading": "Living room"]], "background": true]],
    ]).sections[0])
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
