import SwiftUI

public extension View {
    /// The margins of a list's row that holds something the frontend draws a box around, an alert or a
    /// field: none, for the box to fill the row. The system's look has no box, and keeps the margins
    /// every row has.
    func dashboardBoxedRow() -> some View {
        modifier(DashboardBoxedRowModifier())
    }
}

private struct DashboardBoxedRowModifier: ViewModifier {
    @Environment(\.haComponentStyle) private var style

    func body(content: Content) -> some View {
        content
            .listRowInsets(style.isPlatform ? nil : EdgeInsets())
    }
}

#Preview {
    HAInsetList {
        HAAlertView("The device did not answer.", alertType: .warning)
            .dashboardBoxedRow()
        HAInput(label: "Name", text: .constant("Kitchen"))
            .dashboardBoxedRow()
    }
}
