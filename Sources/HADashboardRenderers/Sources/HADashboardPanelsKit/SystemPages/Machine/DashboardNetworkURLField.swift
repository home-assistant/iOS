import HADashboardUIKit
import SwiftUI
import UIKit

/// An address of the addresses form (`ha-input-copy`): typed when it is set by hand; otherwise
/// shown with what looks like a host name hidden until the eye is tapped, as the frontend hides
/// it. Either way it can be copied.
struct DashboardNetworkURLField: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    let label: String
    /// The address shown when it is not typed.
    let value: String
    /// The address as it is typed, when it is.
    let text: Binding<String>?
    let placeholder: String
    var isDisabled = false
    /// Whether what is typed is not an address: said under the field.
    var isInvalid = false
    @State private var isRevealed = false
    @State private var hasCopied = false

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let text {
                HAInput(
                    label: label,
                    text: text,
                    placeholder: placeholder,
                    type: .url,
                    isDisabled: isDisabled,
                    start: { EmptyView() },
                    end: { copyButton(text.wrappedValue) }
                )
                if isInvalid {
                    HAInputHelperText(strings.urlInvalid, isError: true)
                }
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .haFont(.caption)
                            .haTextStyle(.secondary)
                        Text(shown)
                            .haFont(.body)
                            .haTextStyle(value.isEmpty ? .tertiary : .primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Spacer(minLength: 8)
                    if !value.isEmpty {
                        Button {
                            isRevealed.toggle()
                        } label: {
                            MaterialDesignIconsImage(icon: isRevealed ? .eyeOffIcon : .eyeIcon, size: 24)
                        }
                        .buttonStyle(.haBorderless)
                        .accessibilityLabel(Text(isRevealed ? strings.urlHide : strings.urlShow))
                        copyButton(value)
                    }
                }
            }
        }
        .task(id: hasCopied) {
            guard hasCopied else {
                return
            }
            try? await Task.sleep(for: .seconds(2))
            hasCopied = false
        }
    }

    private var shown: String {
        if value.isEmpty {
            return placeholder
        }
        return isRevealed ? value : NetworkURLForm.obfuscated(value)
    }

    private func copyButton(_ address: String) -> some View {
        Button {
            UIPasteboard.general.string = address
            hasCopied = true
        } label: {
            MaterialDesignIconsImage(icon: hasCopied ? .checkIcon : .contentCopyIcon, size: 24)
        }
        .buttonStyle(.haBorderless)
        .disabled(address.isEmpty)
        .accessibilityLabel(Text(strings.copy))
    }
}

#Preview {
    List {
        DashboardNetworkURLField(
            label: "Internet",
            value: "https://home.example.com",
            text: nil,
            placeholder: "https://example.duckdns.org"
        )
        DashboardNetworkURLField(
            label: "Local network",
            value: "",
            text: .constant("http://192.0.2.10:8123"),
            placeholder: "http://192.168.1.100:8123"
        )
    }
}
