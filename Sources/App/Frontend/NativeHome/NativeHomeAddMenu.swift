import Shared
import SwiftUI

/// "Add to Home Assistant" in the bar: a menu of what can be added.
struct NativeHomeAddMenu: View {
    private enum Constants {
        static let iconSize = CGSize(width: 24, height: 24)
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
                        Image(uiImage: addition.icon.image(ofSize: Constants.iconSize, color: .label))
                            .renderingMode(.template)
                    }
                }
            }
        } label: {
            Label {
                Text(L10n.NativeHome.Menu.add)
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
