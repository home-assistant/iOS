import SFSafeSymbols
import Shared
import SwiftUI

/// The system's back button for a screen that takes the user back itself, as between the steps of a
/// sheet: the chevron, which says "Back" to VoiceOver.
struct NativeBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemSymbol: .chevronBackward)
        }
        .tint(.primary)
        .accessibilityLabel(FrontendStrings.uiCommonBack)
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "Step 2")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NativeBackButton {}
                }
            }
    }
}
