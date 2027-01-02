import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each step of a data entry flow, and the lists flows start from, as the snapshot tests draw them
/// on the fixture host, in a stack as a sheet shows them.
enum DashboardFlowSnapshotPage: String, CaseIterable {
    case form
    case menu
    case progress
    case external
    case createEntry
    /// The end of a set up that added devices, which are named and placed there.
    case addedDevices
    case abort
    /// The end of a repair, and of a change of options.
    case repaired
    case optionsSaved
    case failed
    case options
    case repair
    case createHelper
    /// A form on an iPad, whose button bar reaches both edges.
    case wideForm
    /// A flow opened from a list: the back button leaves it, with no close button beside it.
    case pushedForm
    /// The last step of a flow opened from a list, which only its own button leaves.
    case pushedCreateEntry

    /// Taller than a phone for the form, so the whole of it is drawn.
    var size: CGSize {
        switch self {
        case .form: CGSize(width: 402, height: 1300)
        case .wideForm: PanelSnapshotRenderer.tablet
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        NavigationStack {
            switch self {
            case .form, .wideForm:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "mqtt"))
            case .menu:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "zha"))
            case .progress:
                DashboardDataEntryFlowPage(
                    host: host,
                    start: .resume(type: .configFlow, flowId: "esphome", handler: "esphome")
                )
            case .external:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "spotify"))
            case .createEntry:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "sun"))
            case .abort:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "hue"))
            case .addedDevices:
                DashboardDataEntryFlowPage(
                    host: DashboardRegistriesPreviewHost(context: host.context),
                    model: done(.config(handler: "hue"), [
                        "title": "Philips Hue",
                        "result": ["entry_id": "hue", "domain": "hue"],
                    ])
                )
            case .repaired:
                DashboardDataEntryFlowPage(
                    host: host,
                    model: done(.repair(domain: "hue", issueId: "firmware", translationKey: nil, placeholders: [:]))
                )
            case .optionsSaved:
                DashboardDataEntryFlowPage(host: host, model: done(.options(entryId: "01JHUE", domain: "hue")))
            case .failed:
                DashboardDataEntryFlowPage(
                    host: host,
                    model: DashboardDataEntryFlowModel(start: .config(handler: "made_up")) { _ in
                        .failure(DashboardPanelError(message: "Invalid handler specified"))
                    }
                )
            case .options:
                DashboardDataEntryFlowPage(host: host, start: .options(entryId: "01JHUE", domain: "hue"))
            case .repair:
                DashboardDataEntryFlowPage(
                    host: host,
                    start: .repair(
                        domain: "homeassistant",
                        issueId: "deprecated_yaml_command_line",
                        translationKey: "deprecated_yaml",
                        placeholders: ["domain": "command_line"]
                    )
                )
            case .createHelper:
                DashboardCreateHelperPage(host: host)
            case .pushedForm:
                pushed(host: host, handler: "mqtt")
            case .pushedCreateEntry:
                pushed(host: host, handler: "sun")
            }
        }
        .environmentObject(host.context)
    }

    /// A flow that is over as soon as it starts.
    @MainActor
    private func done(_ start: DataEntryFlowStart, _ made: HADashboardValue = [:]) -> DashboardDataEntryFlowModel {
        DashboardDataEntryFlowModel(start: start) { request in
            guard case .create = request else {
                return DashboardFlowPreviewFixtures.answer(request)
            }
            return .success(made.merging(["type": "create_entry", "flow_id": "done", "handler": .string(start.domain)]))
        }
    }

    /// The flow on top of the list it was picked from.
    @MainActor
    private func pushed(host: DashboardPanelsPreviewHost, handler: String) -> some View {
        Color.clear
            .navigationTitle("Select brand")
            .navigationDestination(isPresented: .constant(true)) {
                DashboardDataEntryFlowPage(host: host, start: .config(handler: handler), isPushed: true)
            }
    }
}
