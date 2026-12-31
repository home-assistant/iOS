#if os(tvOS)
import SwiftUI

/// The `iframe` card. tvOS has no web view, so the page cannot be shown: a code opens it on a phone.
struct TVIframeCardView: View {
    @Environment(\.tvDashboardStrings) private var strings

    let card: HADashboardIframeCard

    var body: some View {
        TVPanel {
            HStack(spacing: 30) {
                if let code {
                    Image(uiImage: code)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: 176, height: 176)
                        .padding(14)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityHidden(true)
                } else {
                    TVCardIcon(icon: .webOffIcon, size: 64)
                }
                VStack(alignment: .leading, spacing: 8) {
                    if let title = card.title, !title.isEmpty {
                        TVCardText(text: title)
                            .font(.system(size: 31, weight: .semibold))
                    }
                    TVCardText(text: code == nil ? strings.webPage : strings.webPageWithCode, isSecondary: true)
                        .font(.system(size: 27))
                }
            }
        }
    }

    /// The code of a page that has an address of its own. One given by its path on the server has none
    /// that the phone could be sent to from here.
    private var code: UIImage? {
        guard let url = URL(string: card.url), url.host != nil,
              ["http", "https"].contains(url.scheme?.lowercased()) else {
            return nil
        }
        return TVQRCode.image(of: url.absoluteString)
    }
}

#Preview {
    if let card = HADashboardIframeCard(value: ["url": "https://www.home-assistant.io", "title": "Home Assistant"]) {
        TVIframeCardView(card: card)
            .padding(80)
    }
}
#endif
