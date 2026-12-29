import Shared
import SwiftUI

/// "Add to Home Assistant" in the bar: a menu of what can be added.
struct NativeHomeAddMenu: View {
    private enum Constants {
        static let iconSize: CGFloat = 24
    }

    let viewModel: NativeHomeViewModel

    var body: some View {
        Menu {
            ForEach(NativeHomeAddition.allCases) { addition in
                Button {
                    viewModel.add(addition)
                } label: {
                    Label {
                        Text(addition.title)
                    } icon: {
                        MaterialDesignIconsImage.templateImage(icon: addition.icon, size: Constants.iconSize)
                    }
                }
            }
        } label: {
            Label {
                Text(FrontendStrings.uiPanelLovelaceMenuAdd)
            } icon: {
                NativeHomeBarAction.add.icon
            }
        }
        // A bar button is the colour of the bar's other glyphs, not the accent's.
        .tint(.primary)
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeAddMenu(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
                }
            }
    }
}
