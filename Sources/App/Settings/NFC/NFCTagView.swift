import Shared
import SwiftUI
import UIKit

struct NFCTagView: View {
    let identifier: String

    @State private var shareWrapper: ShareWrapper?

    var body: some View {
        List {
            identifierSection
            actionsSection
            exampleTriggerSection
        }
        .navigationTitle(L10n.Nfc.Detail.title)
        .navigationBarTitleDisplayMode(.inline)
        .shareSheet(item: $shareWrapper)
    }

    private var identifierSection: some View {
        Section(L10n.Nfc.Detail.tagValue) {
            Text(identifier)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                UIPasteboard.general.string = identifier
            } label: {
                Label {
                    Text(L10n.Nfc.Detail.copy)
                        .foregroundColor(.primary)
                } icon: {
                    Image(uiImage: MaterialDesignIcons.contentCopyIcon.image(
                        ofSize: CGSize(width: 24, height: 24),
                        color: .label
                    ))
                    .renderingMode(.template)
                }
            }

            Button {
                shareWrapper = ShareWrapper(items: [identifier])
            } label: {
                Label {
                    Text(L10n.Nfc.Detail.share)
                        .foregroundColor(.primary)
                } icon: {
                    Image(uiImage: MaterialDesignIcons.exportIcon.image(
                        ofSize: CGSize(width: 24, height: 24),
                        color: .label
                    ))
                    .renderingMode(.template)
                    .rotationEffect(.degrees(-90))
                }
            }
        }
    }

    private var actionsSection: some View {
        Section {
            Button {
                Current.Log.info("duplicating \(identifier)")
                Current.tags.writeNFC(value: identifier).cauterize()
            } label: {
                Label {
                    Text(L10n.Nfc.Detail.duplicate)
                        .foregroundColor(.primary)
                } icon: {
                    Image(uiImage: MaterialDesignIcons.nfcTapIcon.image(
                        ofSize: CGSize(width: 24, height: 24),
                        color: .label
                    ))
                    .renderingMode(.template)
                }
            }

            Button {
                Current.tags.fireEvent(tag: identifier).cauterize()
            } label: {
                Label {
                    Text(L10n.Nfc.Detail.fire)
                        .foregroundColor(.primary)
                } icon: {
                    Image(uiImage: MaterialDesignIcons.bellRingOutlineIcon.image(
                        ofSize: CGSize(width: 24, height: 24),
                        color: .label
                    ))
                    .renderingMode(.template)
                }
            }
        }
    }

    private var exampleTriggerSection: some View {
        Section(L10n.Nfc.Detail.exampleTrigger) {
            // A row with a chevron pushes what it leads to.
            NavigationLink {
                YamlCodePreviewView(yaml: yamlExample)
            } label: {
                Text(yamlExample)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var yamlExample: String {
        """
        - platform: tag
          tag_id: \(identifier)
        """
    }
}

#Preview {
    NavigationView {
        NFCTagView(identifier: "abc123-def456-ghi789")
    }
}
