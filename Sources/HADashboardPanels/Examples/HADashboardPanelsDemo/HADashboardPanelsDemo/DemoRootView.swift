import HADashboardPanels
import SFSafeSymbols
import SwiftUI

/// Every page of the package, each opened over the whole screen as the app opens its tabs, on one
/// fixture host they share.
struct DemoRootView: View {
    @StateObject private var host = DashboardPanelsPreviewHost()
    @State private var openPage: DemoPage?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(DemoPage.allCases) { page in
                        Button {
                            openPage = page
                        } label: {
                            Label(page.title, systemSymbol: page.symbol)
                        }
                    }
                } footer: {
                    Text("Every page reads the fixture host: no server is needed.")
                }
            }
            .navigationTitle("HADashboardPanels")
        }
        .fullScreenCover(item: $openPage) { page in
            DemoPageView(page: page, host: host)
        }
    }
}

#Preview {
    DemoRootView()
}
