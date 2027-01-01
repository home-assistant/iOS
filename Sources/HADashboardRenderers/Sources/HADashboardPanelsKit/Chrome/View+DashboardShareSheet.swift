import SwiftUI

public extension View {
    /// Presents the system share sheet for `item` and clears it once the sheet goes away.
    func dashboardShareSheet(item: Binding<DashboardShareItem?>) -> some View {
        background(DashboardShareSheetPresenter(item: item, onDismiss: nil))
    }
}
