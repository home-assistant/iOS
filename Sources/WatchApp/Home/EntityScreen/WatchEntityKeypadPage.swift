import Shared
import SwiftUI

/// Asks for an alarm's code on a keypad.
struct WatchEntityKeypadPage: View {
    let onSubmit: (String) -> Void
    @State private var entry = WatchEntityCodeEntry()

    var body: some View {
        WatchEntityKeypadView(entry: entry) { key in
            if let code = entry.press(key) {
                onSubmit(code)
            }
        }
    }
}

#Preview {
    WatchEntityKeypadPage(onSubmit: { _ in })
}
