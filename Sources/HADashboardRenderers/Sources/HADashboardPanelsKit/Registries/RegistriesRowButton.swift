import HADashboardUIKit
import SwiftUI

/// A row of a registry's list that opens its editor: the row as the read-only pages draw it, with
/// the pencil the frontend's rows end with.
struct RegistriesRowButton<Icon: View>: View {
    let title: String
    var lines: [String] = []
    var isDimmed = false
    let action: () -> Void
    @ViewBuilder var icon: Icon

    var body: some View {
        Button(action: action) {
            DashboardConfigRow(title: title, lines: lines, isDimmed: isDimmed) {
                icon
            } trailing: {
                MaterialDesignIconsImage(icon: .pencilIcon, size: 18)
                    .haTextStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    List {
        RegistriesRowButton(title: "Lighting", lines: ["Everything that shines"], action: {}, icon: {
            DashboardConfigIcon(icon: .labelIcon)
        })
    }
}
