import HADashboardUIKit
import SwiftUI

extension View {
    /// Asks for a link to add a repository from, or says why the Marketplace cannot take one
    /// (`add-from-link.ts`).
    func marketplaceAddFromLink(
        isPresented: Binding<Bool>,
        model: DashboardMarketplaceModel<some DashboardMarketplaceHost>
    ) -> some View {
        modifier(MarketplaceAddFromLinkModifier(isPresented: isPresented, model: model))
    }
}

private struct MarketplaceAddFromLinkModifier<Host: DashboardMarketplaceHost>: ViewModifier {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Binding var isPresented: Bool
    @ObservedObject var model: DashboardMarketplaceModel<Host>
    @State private var isAsking = false
    @State private var notice: MarketplaceNotice?

    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented) { isPresented in
                guard isPresented else {
                    return
                }
                self.isPresented = false
                if let reason = model.info?.disabledReason {
                    notice = MarketplaceNotice(title: strings.dialogDisabledTitle, text: strings.text(of: reason))
                } else {
                    isAsking = true
                }
            }
            .sheet(isPresented: $isAsking) {
                MarketplaceAddFromLinkSheet(model: model)
                    .modifier(model.host.surroundings())
            }
            .marketplaceNotice($notice)
    }
}
