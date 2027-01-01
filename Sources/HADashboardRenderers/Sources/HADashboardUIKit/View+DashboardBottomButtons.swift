import SwiftUI

public extension View {
    /// Keeps the button or buttons that answer a page at its foot, in a bar as wide as the page:
    /// the system's soft one, or its material from edge to edge before iOS 26.
    ///
    /// The buttons bring no padding or background of their own. A bar without any takes no room.
    func dashboardBottomButtons(@ViewBuilder _ buttons: @escaping () -> some View) -> some View {
        modifier(DashboardBottomBar {
            if #available(iOS 26.0, *) {
                buttons()
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity)
            } else {
                buttons()
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity)
                    // The buttons stop growing at a width of their own; what they stand on does not.
                    .background(.bar)
            }
        })
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            Color.blue.opacity(0.3).frame(height: 2000)
        }
        .dashboardBottomButtons {
            Button("Submit") {}
                .buttonStyle(.primaryButton)
        }
    }
}
