import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Words between the fields of a form.
struct DashboardConfigInfoField: View {
    let request: DashboardSelectorRequest
    let options: HADashboardValue

    var body: some View {
        let text = options["text"]?.stringValue ?? request.label
        if options["alert"] != nil {
            HAAlertView(text, alertType: .warning)
        } else {
            HAInputHelperText(text)
        }
    }
}

#Preview {
    DashboardConfigInfoField(
        request: DashboardSelectorRequest(
            selector: .unknown(type: "dashboard_info", options: [:]),
            value: .constant(nil),
            label: "No compatible controls available for this area"
        ),
        options: [:]
    )
    .padding()
}
