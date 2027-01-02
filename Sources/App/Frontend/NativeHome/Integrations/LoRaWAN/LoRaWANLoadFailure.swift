import HADashboardPanelsKit
import Shared
import SwiftUI

/// Says that the network could not be read, with a button that tries again: a section of the pages'
/// lists.
struct LoRaWANLoadFailure: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        Section {
            IntegrationNoticeRow(message, kind: .error)
            Button(FrontendStrings.uiCommonRetry, action: retry)
        }
    }
}

#Preview {
    HAInsetList {
        LoRaWANLoadFailure(message: "Could not load LoRaWAN connections.", retry: {})
    }
}
