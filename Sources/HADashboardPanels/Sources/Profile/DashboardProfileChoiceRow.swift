import HADashboardUI
import SwiftUI

/// A setting of the profile's (`ha-settings-row` with its select): its name, what it is for, and
/// the value chosen, leading to the values it offers.
struct DashboardProfileChoiceRow: View {
    let title: String
    let description: String?
    let options: [DashboardProfileOption]
    /// The value saved; one the row does not offer is shown as it is.
    let selection: String?
    /// What the row shows when nothing is chosen.
    var placeholder: String?
    var isDisabled = false
    let onSelect: (String) -> Void

    var body: some View {
        NavigationLink {
            DashboardProfileChoiceList(title: title, options: options, selection: selection, onSelect: onSelect)
        } label: {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    Text(title)
                    if let description {
                        Text(description)
                            .font(.footnote)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                }
                Spacer(minLength: DesignSystem.Spaces.one)
                Text(options.first { $0.id == selection }?.title ?? selection ?? placeholder ?? "")
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
            }
        }
        .disabled(isDisabled)
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardProfileChoiceRow(
                title: "Time format",
                description: "Choose how times are formatted.",
                options: [
                    DashboardProfileOption(id: "language", title: "Auto (use language setting)", detail: "9:15 PM"),
                    DashboardProfileOption(id: "24", title: "24 hours", detail: "21:15"),
                ],
                selection: "24",
                onSelect: { _ in }
            )
        }
    }
}
