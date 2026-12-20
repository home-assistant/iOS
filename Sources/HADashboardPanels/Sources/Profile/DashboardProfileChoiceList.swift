import HADashboardUI
import SwiftUI

/// The values a profile row offers, on a screen of their own as the system's settings list them:
/// the chosen one ticked, each with its line beneath. Picking one goes back.
struct DashboardProfileChoiceList: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let options: [DashboardProfileOption]
    let selection: String?
    let onSelect: (String) -> Void

    var body: some View {
        List {
            ForEach(options) { option in
                Button {
                    if option.id != selection {
                        onSelect(option.id)
                    }
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                            Text(option.title)
                                .foregroundStyle(Color(uiColor: .label))
                            if let detail = option.detail {
                                Text(detail)
                                    .font(.footnote)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                        }
                        Spacer(minLength: DesignSystem.Spaces.one)
                        if option.id == selection {
                            Image(systemSymbol: .checkmark)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color.haPrimary)
                                .accessibilityHidden(true)
                        }
                    }
                }
                .accessibilityAddTraits(option.id == selection ? .isSelected : [])
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DashboardProfileChoiceList(
            title: "Time format",
            options: [
                DashboardProfileOption(id: "language", title: "Auto (use language setting)", detail: "9:15 PM"),
                DashboardProfileOption(id: "12", title: "12 hours (AM/PM)", detail: "9:15 PM"),
                DashboardProfileOption(id: "24", title: "24 hours", detail: "21:15"),
            ],
            selection: "24",
            onSelect: { _ in }
        )
    }
}
