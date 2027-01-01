import HADashboardUIKit
import SwiftUI

public extension View {
    /// Shows a data entry flow in a sheet, in a navigation stack of its own, while `start` is set.
    ///
    /// - Parameter onFinish: Told how the flow ended once the sheet is gone: the step it ended on,
    ///   or `nil` when it was left before it was done.
    func dashboardDataEntryFlow(
        host: some DashboardPanelsHost,
        start: Binding<DataEntryFlowStart?>,
        onFinish: @escaping (DataEntryFlowStep?) -> Void = { _ in }
    ) -> some View {
        sheet(isPresented: Binding(get: { start.wrappedValue != nil }, set: { if !$0 { start.wrappedValue = nil } })) {
            if let flow = start.wrappedValue {
                NavigationStack {
                    DashboardDataEntryFlowPage(host: host, start: flow, onFinish: onFinish)
                }
                .modifier(host.surroundings())
            }
        }
    }
}
