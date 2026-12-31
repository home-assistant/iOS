import Shared
import SwiftUI

/// Changes the text of a text entity with the system's input.
struct WatchEntityTextPage: View {
    @State private var text: String
    private let onSubmit: (String) -> Void

    init(text: String, onSubmit: @escaping (String) -> Void) {
        self._text = State(initialValue: text)
        self.onSubmit = onSubmit
    }

    var body: some View {
        VStack {
            TextField(L10n.editLabel, text: $text)
            Button {
                onSubmit(text)
            } label: {
                Text(verbatim: L10n.doneLabel)
            }
        }
    }
}

#Preview {
    WatchEntityTextPage(text: "Back at six", onSubmit: { _ in })
}
