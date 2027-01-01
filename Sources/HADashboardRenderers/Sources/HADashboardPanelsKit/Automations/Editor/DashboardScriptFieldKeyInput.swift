import HADashboardUIKit
import SwiftUI

/// The key of a script's field, typed whole before it replaces the old one: the fields are kept
/// by key, so a key changed letter by letter would move its field about while it is typed.
struct DashboardScriptFieldKeyInput: View {
    let label: String
    let isDisabled: Bool
    let onCommit: (String) -> Void
    @State private var text: String

    init(label: String, key: String, isDisabled: Bool, onCommit: @escaping (String) -> Void) {
        self.label = label
        self.isDisabled = isDisabled
        self.onCommit = onCommit
        _text = State(initialValue: key)
    }

    var body: some View {
        HAInput(label: label, text: $text, isRequired: true, keepsCase: true, isDisabled: isDisabled)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .submitLabel(.done)
            .onSubmit {
                onCommit(text)
            }
    }
}

#Preview {
    DashboardScriptFieldKeyInput(label: "Field key", key: "message", isDisabled: false) { _ in }
        .padding()
}
