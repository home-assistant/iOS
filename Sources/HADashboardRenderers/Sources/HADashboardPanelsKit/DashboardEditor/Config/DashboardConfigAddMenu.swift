import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The last row of a list, which adds one more of the kinds there are.
struct DashboardConfigAddMenu: View {
    let title: String
    let options: [DashboardConfigAddOption]
    /// What is offered before the kinds: what was copied.
    var pasted: DashboardConfigAddOption?
    let onPick: (HADashboardValue) -> Void

    var body: some View {
        HAGroupedList {
            Menu {
                if let pasted {
                    Button(pasted.title) {
                        onPick(pasted.value)
                    }
                    Divider()
                }
                ForEach(options) { option in
                    Button(option.title) {
                        onPick(option.value)
                    }
                }
            } label: {
                DashboardConfigAddRow(title: title)
            }
        }
    }
}

#Preview {
    DashboardConfigAddMenu(
        title: "Add badge",
        options: [
            DashboardConfigAddOption(id: "entity", title: "Entity", value: ["type": "entity"]),
            DashboardConfigAddOption(id: "button", title: "Button", value: ["type": "button"]),
        ]
    ) { _ in }
        .padding()
}
