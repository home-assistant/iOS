import HADashboardUIKit
import SwiftUI

extension View {
    /// What every `Form` of the editors' platform style has: fields drawn as its rows, in the
    /// system's text and colors whatever the theme.
    func dashboardAutomationForm() -> some View {
        haComponentStyle(.platformRow)
            .haSystemText()
            .scrollDismissesKeyboard(.interactively)
    }
}
