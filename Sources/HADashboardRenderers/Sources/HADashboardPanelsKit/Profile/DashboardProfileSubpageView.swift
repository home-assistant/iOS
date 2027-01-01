import HADashboardUIKit
import SwiftUI

/// One of the pages the profile's first page leads to, under the system's bar. It can be opened by
/// its address before the first page has read anything, so it reads what it shows itself.
struct DashboardProfileSubpageView<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var model: DashboardProfileModel<Host>
    let subpage: DashboardProfileSubpage

    var body: some View {
        Group {
            if let user = model.user, subpage == .security || model.hasLoadedPreferences {
                HAInsetList {
                    switch subpage {
                    case .appearance:
                        DashboardProfileAppearanceSection(model: model, user: user)
                    case .localization:
                        DashboardProfileLocalizationSection(model: model)
                    case .security:
                        DashboardProfileSecuritySections(model: model, user: user)
                    }
                }
                .refreshable {
                    await load()
                }
            } else if model.hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.errorLabel) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(subpage.title(strings))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // The first page reads the preferences whichever page is open.
            if subpage == .security {
                await model.loadTokens()
            }
        }
    }

    private func load() async {
        switch subpage {
        case .appearance, .localization:
            await model.loadPreferences()
        case .security:
            await model.loadUser()
            await model.loadTokens()
        }
    }
}

#Preview {
    let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
    NavigationStack {
        DashboardProfileSubpageView(model: model, subpage: .localization)
    }
    .task {
        await model.loadUser()
        await model.loadPreferences()
    }
}
