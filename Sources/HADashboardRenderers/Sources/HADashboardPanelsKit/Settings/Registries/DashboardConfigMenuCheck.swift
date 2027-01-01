import SwiftUI

/// An option of a bar's menu that is on or off, drawn with a tick: a toggle in a bar's menu does
/// not take a tap.
struct DashboardConfigMenuCheck: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            if isOn {
                Label(title, systemSymbol: .checkmark)
            } else {
                Text(title)
            }
        }
    }
}

#Preview {
    Menu("Filters") {
        DashboardConfigMenuCheck(title: "Disabled", isOn: .constant(true))
    }
}
