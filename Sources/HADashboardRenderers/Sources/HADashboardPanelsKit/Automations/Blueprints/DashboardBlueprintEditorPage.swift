import HADashboardUIKit
import SwiftUI

/// A blueprint's own page, at `/config/blueprint/edit/<path>`. The frontend's router names an
/// editor for that address that it does not ship at the revision this was ported from, so the
/// page shows the blueprint as the server lists it (its name, where it comes from, what it says of
/// itself and the inputs it asks) and starts a new automation or script from it.
public struct DashboardBlueprintEditorPage<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditor) private var openEditor
    @ObservedObject private var host: Host
    private let path: String
    @State private var blueprint: Blueprint?
    @State private var hasLoaded = false
    @State private var showsEditor = false

    /// - Parameter path: the blueprint's path, as the address has it.
    public init(host: Host, path: String) {
        self.host = host
        self.path = path
    }

    public var body: some View {
        let words = strings.blueprints
        Group {
            if let blueprint {
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        HAGroupedList {
                            HAListItemValue(label: words.fileNameHeader) {
                                Text(blueprint.path)
                            }
                            if let author = blueprint.author {
                                HAListItemValue(label: words.sourceAuthor("")) {
                                    Text(author)
                                }
                            }
                        }
                        HASectionTitle(words.inputs)
                        DashboardBlueprintInputsForm(blueprint: blueprint, input: .constant([:]), isDisabled: true)
                        Button(blueprint.domain == .script ? words.createScript : words.createAutomation) {
                            if let openEditor {
                                openEditor(blueprint.newItemRoute, initialConfig: blueprint.newItemConfig)
                            } else {
                                showsEditor = true
                            }
                        }
                        .buttonStyle(.primaryButton)
                        .disabled(blueprint.error != nil)
                    }
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .haFormGround()
            } else if hasLoaded {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: words.notFound) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(blueprint?.name ?? words.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showsEditor) {
            if let blueprint {
                AutomationsRouteView(
                    route: blueprint.newItemRoute,
                    host: host,
                    initialConfig: blueprint.newItemConfig
                )
            }
        }
        .task {
            for domain in [AutomationsItemDomain.automation, .script] where blueprint == nil {
                blueprint = await host.automations(.blueprints(domain: domain)) { value in
                    Blueprint.list(from: value, domain: domain).first { $0.path == path }
                }
            }
            hasLoaded = true
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBlueprintEditorPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            path: "homeassistant/motion_light.yaml"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
