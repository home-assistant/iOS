import HADashboardUIKit
import SwiftUI

/// What an action answered in the actions tool, as YAML, with a way to copy it as a template that
/// sets a variable to it.
struct DashboardActionResponseSection: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    let response: HADashboardValue
    /// The template that is copied.
    let template: String
    @State private var hasCopied = false

    var body: some View {
        let strings = panelStrings.system
        Section(strings.actionsResponse) {
            Text(response.displayText)
                .haFont(.footnote.monospaced())
                .textSelection(.enabled)
            Button {
                UIPasteboard.general.string = template
                hasCopied = true
            } label: {
                if hasCopied {
                    Label(strings.copied, systemSymbol: .checkmark)
                } else {
                    Text(strings.actionsCopyTemplate)
                }
            }
        }
        .task(id: hasCopied) {
            guard hasCopied else {
                return
            }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            hasCopied = false
        }
    }
}

#Preview {
    HAInsetList {
        DashboardActionResponseSection(
            response: ["weather.home": ["forecast": [["condition": "sunny", "temperature": 21]]]],
            template: "{% set action_response = {} %}"
        )
    }
}
