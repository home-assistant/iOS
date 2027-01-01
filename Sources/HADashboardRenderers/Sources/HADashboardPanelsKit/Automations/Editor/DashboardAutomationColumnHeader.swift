import HADashboardUIKit
import SwiftUI

/// The bar of a block's editor in the inspector's column, which has no navigation bar of its own:
/// the way out or back, what the block is, and its menu.
struct DashboardAutomationColumnHeader<MenuContent: View>: View {
    @Environment(\.dashboardsStrings) private var strings
    let title: String
    /// Closes the inspector; `nil` for a block inside another, which goes back to that one.
    let onClose: (() -> Void)?
    let onBack: () -> Void
    @ViewBuilder let menu: () -> MenuContent

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Group {
                if let onClose {
                    CloseButton(size: .medium, alternativeAction: onClose)
                        .labelStyle(.iconOnly)
                } else {
                    Button(action: onBack) {
                        Image(systemSymbol: .chevronBackward)
                            .font(.body.weight(.semibold))
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(strings.common.back)
                }
            }
            .frame(minWidth: 44, minHeight: 44)
            Text(title)
                .font(.headline)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            Menu {
                menu()
            } label: {
                Image(systemSymbol: .ellipsisCircle)
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(strings.common.menu)
        }
        .padding(.horizontal, DesignSystem.Spaces.one)
        .padding(.vertical, DesignSystem.Spaces.half)
    }
}

#Preview {
    VStack {
        DashboardAutomationColumnHeader(title: "State", onClose: {}, onBack: {}) {
            Button("Delete", role: .destructive) {}
        }
        DashboardAutomationColumnHeader(title: "Call a service", onClose: nil, onBack: {}) {
            Button("Delete", role: .destructive) {}
        }
    }
}
