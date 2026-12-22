import Shared
import SwiftUI
import UIKit

/// A reusable SwiftUI section that renders a YAML preview with a share button.
///
/// Replaces the Eureka `YamlSection` used across settings forms. The YAML value
/// is passed in via `yaml`; callers are responsible for rebuilding the string
/// in response to form changes (typically via a derived computed property).
struct YamlPreviewSection: View {
    let header: String
    let shareTitle: String
    let yaml: String

    @State private var shareWrapper: ShareWrapper?

    init(
        header: String,
        shareTitle: String = L10n.YamlPreview.share,
        yaml: String
    ) {
        self.header = header
        self.shareTitle = shareTitle
        self.yaml = yaml
    }

    var body: some View {
        Section(header: Text(header)) {
            // A row with a chevron pushes what it leads to.
            NavigationLink {
                YamlCodePreviewView(yaml: yaml)
            } label: {
                Text(yaml)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                shareWrapper = ShareWrapper(items: [yaml])
            } label: {
                Label {
                    Text(shareTitle)
                        .foregroundColor(.primary)
                } icon: {
                    Image(systemSymbol: .squareAndArrowUp)
                }
            }
        }
        .shareSheet(item: $shareWrapper)
    }
}

/// Readable YAML, pushed from the row that previews it (`YamlPreviewSection`, an NFC tag's
/// example trigger), with a button that copies it.
struct YamlCodePreviewView: View {
    let yaml: String

    var body: some View {
        ScrollView {
            Text(yaml)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(UIColor.secondarySystemBackground))
        .navigationTitle("YAML")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    UIPasteboard.general.string = yaml
                } label: {
                    Label(L10n.Nfc.Detail.copy, systemSymbol: .docOnDoc)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            YamlPreviewSection(header: "YAML", yaml: "- platform: tag\n  tag_id: abc")
        }
    }
}
