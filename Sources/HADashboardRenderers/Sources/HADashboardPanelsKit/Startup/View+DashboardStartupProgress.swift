import HADashboardUIKit
import SwiftUI

public extension View {
    /// Shows the details of the server's startup in a sheet, in a navigation stack of its own,
    /// while `isPresented` is set: half the screen's height to begin with, as the frontend's
    /// dialog is, and on the theme's page colour all over, as the frontend's dialog is on its
    /// surface: not on the sheet's glass, which lets the page behind show through.
    func dashboardStartupProgress(host: some DashboardPanelsHost, isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            NavigationStack {
                DashboardStartupProgressPage(host: host)
            }
            .modifier(host.surroundings())
            .presentationDetents([.medium, .large])
            .presentationBackground(FrontendColors.primaryBackgroundColor.color)
        }
    }
}
