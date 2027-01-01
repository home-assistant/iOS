import HADashboardUIKit
import SwiftUI
import UIKit

/// An address to copy: what it is, the address itself, hidden until asked when it has a hidden
/// form, and a button that copies it. The frontend's `ha-input-copy`.
struct DashboardCloudCopyField: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    let label: String
    let value: String
    /// What is shown in place of the value until the user asks to see it; `nil` to show it.
    var maskedValue: String?
    @State private var isRevealed = false
    @State private var hasCopied = false

    var body: some View {
        let cloud = strings.cloud
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAInput(
                label: label,
                text: .constant(maskedValue.map { isRevealed ? value : $0 } ?? value),
                keepsCase: true
            ) {
                HStack(spacing: DesignSystem.Spaces.one) {
                    if maskedValue != nil {
                        Button {
                            isRevealed.toggle()
                        } label: {
                            MaterialDesignIconsImage(icon: isRevealed ? .eyeOffIcon : .eyeIcon, size: 24)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isRevealed ? cloud.hideAddress : cloud.showAddress)
                    }
                    Button {
                        UIPasteboard.general.string = value
                        hasCopied = true
                    } label: {
                        MaterialDesignIconsImage(icon: hasCopied ? .checkIcon : .contentCopyIcon, size: 24)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(cloud.copyLink)
                }
            }
            if hasCopied {
                HAInputHelperText(cloud.copied)
            }
        }
    }
}

#Preview {
    DashboardCloudCopyField(
        label: "Copy link",
        value: "https://abcdefghijklmnop.ui.nabu.casa",
        maskedValue: "https://•••••••••••••••••.ui.nabu.casa"
    )
    .padding()
}
