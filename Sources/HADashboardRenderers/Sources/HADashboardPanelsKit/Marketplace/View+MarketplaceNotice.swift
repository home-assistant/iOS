import SwiftUI

extension View {
    /// Tells a notice in the system's alert while it is set.
    func marketplaceNotice(_ notice: Binding<MarketplaceNotice?>) -> some View {
        modifier(MarketplaceNoticeModifier(notice: notice))
    }
}

private struct MarketplaceNoticeModifier: ViewModifier {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Binding var notice: MarketplaceNotice?

    func body(content: Content) -> some View {
        content.alert(
            notice?.title ?? "",
            isPresented: Binding(get: { notice != nil }, set: {
                if !$0 {
                    notice = nil
                }
            }),
            presenting: notice
        ) { _ in
            Button(strings.ok, role: .cancel) {}
        } message: { told in
            if let text = told.text {
                Text(text)
            }
        }
    }
}
