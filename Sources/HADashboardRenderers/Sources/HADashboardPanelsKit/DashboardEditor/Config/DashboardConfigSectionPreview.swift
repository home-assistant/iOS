import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A section while its settings are edited, as the view will draw it: the cards its strategy writes
/// when it is automatic. One that spans several columns is looked at over one, as on a phone, or over
/// all of them (`hui-dialog-edit-section`).
struct DashboardConfigSectionPreview: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @State private var isWide = false

    let section: HADashboardValue
    /// How many columns the view it is in has at most.
    let viewColumns: Int

    /// What is drawn over several columns has at least this much room for each of them.
    private static let columnWidth: CGFloat = 240

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HStack {
                Text(editing.strings.preview)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
                Spacer()
                if span > 1 {
                    widths
                }
            }
            if let drawn {
                if isWide, span > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        preview(drawn, columnSpan: span)
                            .frame(width: Self.columnWidth * CGFloat(span))
                    }
                } else {
                    preview(drawn, columnSpan: 1)
                }
            } else {
                HAAlertView(editing.strings.automaticSection, icon: .autoFixIcon)
            }
        }
    }

    private var span: Int {
        min(max(section["column_span"]?.intValue ?? 1, 1), max(viewColumns, 1))
    }

    private var drawn: HADashboardSection? {
        DashboardSectionGenerator(context: context).drawn(section)
    }

    private func preview(_ section: HADashboardSection, columnSpan: Int) -> some View {
        DashboardSectionPreview(section: section, columnSpan: columnSpan)
            .allowsHitTesting(false)
    }

    private var widths: some View {
        let words = context.strings.form.words
        return Picker(editing.strings.preview, selection: $isWide) {
            Image(systemSymbol: .iphone)
                .accessibilityLabel(words.text("edit_section.preview_mobile"))
                .tag(false)
            Image(systemSymbol: .desktopcomputer)
                .accessibilityLabel(words.text("edit_section.preview_desktop"))
                .tag(true)
        }
        .pickerStyle(.segmented)
        .fixedSize()
    }
}

#Preview {
    DashboardConfigSectionPreview(
        section: DashboardEditorDemoFixtures.sectionsView["sections"]?.arrayValue?.first ?? .null,
        viewColumns: 4
    )
    .padding()
    .dashboardConfigPreview([:])
}
