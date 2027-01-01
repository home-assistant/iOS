import Shared
import SwiftUI

/// Asks for a text with the system's input: the value of a text entity, or an alarm's code that
/// isn't only digits, which is hidden as it is typed.
struct WatchEntityTextPage: View {
    @State private var text: String
    private let isSecret: Bool
    private let onSubmit: (String) -> Void

    init(text: String, isSecret: Bool, onSubmit: @escaping (String) -> Void) {
        self._text = State(initialValue: text)
        self.isSecret = isSecret
        self.onSubmit = onSubmit
    }

    var body: some View {
        VStack {
            if isSecret {
                SecureField(FrontendStrings.uiCardAlarmControlPanelCode, text: $text)
            } else {
                TextField(L10n.editLabel, text: $text)
            }
            Button {
                onSubmit(text)
            } label: {
                Text(verbatim: L10n.doneLabel)
            }
        }
    }
}

#Preview {
    WatchEntityTextPage(text: "Back at six", isSecret: false, onSubmit: { _ in })
}
