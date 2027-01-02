import HADashboardUIKit
import SwiftUI

/// A row of the repositories' or the registries' page: what it is called, what is known of it, and
/// the button that removes it.
struct AppRemovableRow: View {
    let headline: String
    /// Lines under the name; empty ones are left out.
    var details: [String] = []
    let removeLabel: String
    /// Why the row cannot be removed, said under it while the button is off.
    var reasonToKeep: String?
    let onRemove: () -> Void

    var body: some View {
        HAListItemBase {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                Text(headline)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                ForEach(details.filter { !$0.isEmpty }, id: \.self) { detail in
                    Text(detail)
                }
                if let reasonToKeep {
                    Text(reasonToKeep)
                        .italic()
                }
            }
            .haFont(.system(size: 12))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, DesignSystem.Spaces.one)
        } start: {
            EmptyView()
        } end: {
            Button(action: onRemove) {
                MaterialDesignIconsImage(icon: reasonToKeep == nil ? .deleteIcon : .deleteOffIcon, size: 24)
                    .haTextStyle(.tertiary, unless: reasonToKeep == nil ? Color.haErrorColor : nil)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.haBorderless)
            .disabled(reasonToKeep != nil)
            .accessibilityLabel("\(removeLabel) \(headline)")
        }
        .haThemedText()
        .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList {
        AppRemovableRow(
            headline: "Someone's apps",
            details: ["Someone", "https://example.com/apps"],
            removeLabel: "Remove"
        ) {}
        AppRemovableRow(headline: "ghcr.io", removeLabel: "Remove", reasonToKeep: "In use by installed apps") {}
    }
    .padding()
}
