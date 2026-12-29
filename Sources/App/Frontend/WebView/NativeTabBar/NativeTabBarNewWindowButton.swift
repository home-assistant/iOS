import SFSafeSymbols
import Shared
import SwiftUI

/// Opens a page of the More list in a window of its own, in the menu of the page's row.
struct NativeTabBarNewWindowButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(L10n.TabBar.More.openInNewWindow, systemSymbol: .macwindowBadgePlus)
        }
    }
}

#Preview {
    NativeTabBarNewWindowButton {}
}
