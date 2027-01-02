import HADashboardUIKit
import SwiftUI

/// A text field that keeps what is typed and hands each change on, for a value the model writes
/// in another shape than it is typed (an address the model keeps as `address/prefix`, shown as an
/// address and a netmask): the text does not jump while it is typed. An empty text is not handed
/// on, as the frontend's fields ignore it.
///
/// Give it an `id` that changes when the model's value is replaced from outside.
struct DashboardMachineDraftInput: View {
    private let label: String
    private let type: HAInputType
    private let isDisabled: Bool
    private let onChange: (String) -> Void
    @State private var text: String

    init(
        label: String,
        value: String,
        type: HAInputType = .text,
        isDisabled: Bool = false,
        onChange: @escaping (String) -> Void
    ) {
        self.label = label
        self.type = type
        self.isDisabled = isDisabled
        self.onChange = onChange
        _text = State(initialValue: value)
    }

    var body: some View {
        HAInput(label: label, text: $text, keepsCase: true, type: type, isDisabled: isDisabled)
            .onChange(of: text) { newValue in
                if !newValue.isEmpty {
                    onChange(newValue)
                }
            }
    }
}

#Preview {
    List {
        DashboardMachineDraftInput(label: "IP address", value: "192.0.2.10", onChange: { _ in })
    }
}
