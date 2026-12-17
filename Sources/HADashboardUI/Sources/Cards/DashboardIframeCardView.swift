import SwiftUI

/// A web page among a dashboard's cards: the app's side of the frontend's `hui-iframe-card`.
///
/// The page is somebody else's and stays a web page: it is shown in the web view the dashboard's
/// host brings (``SwiftUI/EnvironmentValues/dashboardWebFrame``).
struct DashboardIframeCardView: View {
    @Environment(\.dashboardWebFrame) private var webFrame

    let card: HADashboardIframeCard

    var body: some View {
        if let webFrame {
            HAWebFrameCard(
                title: card.title,
                heightOverWidth: WebFrameAspectRatio.heightOverWidth(card.aspectRatio)
                    ?? WebFrameAspectRatio.defaultHeightOverWidth,
                showsBackground: card.hidesBackground != true
            ) {
                webFrame(card.url)
            }
        } else {
            DashboardUnsupportedCardView(type: "iframe")
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: iframe\nurl: https://www.home-assistant.io"))
        .padding()
        .environment(\.dashboardWebFrame) { url in AnyView(Text(url)) }
        .environmentObject(DashboardPreviewFixtures.context)
}
