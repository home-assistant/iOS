import HAIconic
import SwiftUI
import UIKit

/// One icon: drawn large and at the sizes the app uses, with its names and code point to copy.
struct IconDetailView: View {
    let icon: MaterialDesignIcons
    let style: IconStyle

    private static let sampleSides: [CGFloat] = [16, 24, 32, 48]

    private var codePoint: String {
        icon.unicode.unicodeScalars.map { String(format: "U+%04X", $0.value) }.joined(separator: " ")
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    Image(uiImage: icon.image(ofSize: CGSize(width: 128, height: 128), color: style.uiColor))
                        .accessibilityLabel(icon.name)
                    HStack(alignment: .bottom, spacing: 20) {
                        ForEach(Self.sampleSides, id: \.self) { side in
                            VStack(spacing: 4) {
                                Image(uiImage: icon.image(
                                    ofSize: CGSize(width: side, height: side),
                                    color: style.uiColor
                                ))
                                .accessibilityHidden(true)
                                Text("\(Int(side))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }
            Section {
                LabeledContent("Name") {
                    Text(icon.name)
                        .font(.callout.monospaced())
                        .textSelection(.enabled)
                }
                LabeledContent("Frontend") {
                    Text(IconSearch.frontendName(of: icon.name))
                        .font(.callout.monospaced())
                        .textSelection(.enabled)
                }
                LabeledContent("Code point", value: codePoint)
            }
            Section {
                Button("Copy name") {
                    UIPasteboard.general.string = icon.name
                }
                Button("Copy \(IconSearch.frontendName(of: icon.name))") {
                    UIPasteboard.general.string = IconSearch.frontendName(of: icon.name)
                }
            }
        }
        .navigationTitle(icon.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    MaterialDesignIcons.register()
    return NavigationStack {
        IconDetailView(icon: .homeAssistantIcon, style: IconStyle())
    }
}
