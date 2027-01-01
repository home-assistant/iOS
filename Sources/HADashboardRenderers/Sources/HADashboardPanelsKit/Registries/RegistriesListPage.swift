import HADashboardUIKit
import SwiftUI

/// A page of the settings that lists what one of the registries holds and lets it be changed: a
/// spinner while it is read, what failed when it could not be, and the list, read again when
/// pulled down and each time `reloadToken` changes, as it does once an editor saved.
struct RegistriesListPage<Item, Content: View>: View {
    @Environment(\.registriesStrings) private var strings
    let title: String
    let reloadToken: Int
    let load: () async -> Item?
    @ViewBuilder let content: (Item) -> Content
    @State private var item: Item?
    @State private var hasFailed = false

    var body: some View {
        Group {
            if let item {
                HAInsetList {
                    content(item)
                }
                .refreshable {
                    await read()
                }
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .task(id: reloadToken) {
            await read()
        }
    }

    private func read() async {
        let loaded = await load()
        hasFailed = loaded == nil
        item = loaded ?? item
    }
}

#Preview {
    NavigationStack {
        RegistriesListPage(title: "Labels", reloadToken: 0, load: { ["Lighting", "Security"] }, content: { names in
            ForEach(names, id: \.self) { name in
                Text(name)
            }
        })
    }
}
