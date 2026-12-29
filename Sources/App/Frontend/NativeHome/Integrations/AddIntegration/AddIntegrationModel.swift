import Foundation
import HADashboardPanelsKit
import Shared

/// What "Add integration" lists, and what picking something in it does, by the rules of the
/// frontend's `dialog-add-integration` and `protocolIntegrationPicked`.
@MainActor
final class AddIntegrationModel: ObservableObject {
    @Published private(set) var descriptions: IntegrationDescriptions?
    /// The list before a search.
    @Published private(set) var offered: [IntegrationDescription] = []
    @Published private(set) var discovered: [DiscoveredDeviceRow] = []
    @Published private(set) var hasFailed = false
    private let host: any DashboardIntegrationsHost

    init(host: any DashboardIntegrationsHost) {
        self.host = host
    }

    private var components: Set<String> {
        host.context.hass.components
    }

    /// The protocols a device can be added through, in the frontend's order: those the server has.
    var protocols: [IntegrationProtocol] {
        IntegrationProtocol.offered.filter { components.contains($0.rawValue) }
    }

    func load() async {
        await loadDiscovered()
        guard case let .success(value) = await host.dataEntryFlow(.integrationDescriptions) else {
            hasFailed = descriptions == nil
            return
        }
        var translations: [String: String] = [:]
        let translated = IntegrationDescriptions.translatedDomains(value)
        if !translated.isEmpty, case let .success(words) = await host.dataEntryFlow(
            .translations(category: "title", integrations: translated)
        ) {
            translations = (words["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        }
        let read = IntegrationDescriptions(value, translations: translations)
        offered = read.offered
        descriptions = read
        hasFailed = false
    }

    func loadDiscovered() async {
        discovered = await host.discoveredDevices().rows
    }

    /// The discovered devices a brand's or an integration's page shows.
    func discovered(for integration: IntegrationDescription) -> [DiscoveredDeviceRow] {
        discovered.filter { $0.flow.belongs(to: integration.flowDomains) }
    }

    /// What an integration with discovered devices is called: most have no translated name, which
    /// is all their devices know.
    func integrationName(of row: DiscoveredDeviceRow) -> String {
        descriptions?.integration(row.flow.handler)?.name ?? row.integration
    }

    // MARK: Picking

    /// What the page opens on; `nil` for the list.
    func opening(_ start: DashboardAddIntegrationStart) async -> AddIntegrationOutcome? {
        switch start {
        case .all:
            return nil
        case .brand("_discovered"):
            return .open(.discovered)
        case let .brand(domain):
            return descriptions?.integration(domain).map { .open(.page($0)) }
        case let .device(domain):
            let integration = IntegrationProtocol(domain: domain)
            guard integration == .unknown else {
                return await addDevice(integration)
            }
            guard let description = descriptions?.integration(domain) else {
                return .open(.flow(.config(handler: domain)))
            }
            return description.hasConfigFlow ? setUp(description) : .ask(.yaml(description))
        case let .domain(domain):
            guard let integration = descriptions?.integration(domain),
                  integration.hasConfigFlow || integration.supportedBy != nil else {
                let isHelper = descriptions?.helpers.contains { $0.domain == domain } ?? false
                return isHelper ? .open(.address(Self.helperAddress(domain))) : .ask(.noSetUp)
            }
            if !integration.hasConfigFlow {
                return await pick(integration)
            }
            return await isAlreadySetUp(integration) ? .ask(.alreadySetUp(integration)) : .ask(.new(integration))
        }
    }

    /// Picked in the list.
    func pick(_ integration: IntegrationDescription) async -> AddIntegrationOutcome {
        if integration.type == .helper {
            return .open(.address(Self.helperAddress(integration.domain)))
        }
        let context = await IntegrationPickContext(
            components: components,
            configuredDomains: isAlreadySetUp(integration) ? [integration.domain] : [],
            discoveredDomains: isDiscovered(integration) ? [integration.domain] : []
        )
        return outcome(of: IntegrationPick(integration, in: context), for: integration)
    }

    /// Picked on a brand's page.
    func pickRow(_ integration: IntegrationDescription) -> AddIntegrationOutcome {
        outcome(of: IntegrationPick(row: integration, components: components), for: integration)
    }

    /// Adds a device through a protocol.
    ///
    /// - Parameter brand: whose device it is, for one picked on a brand's page.
    func addDevice(_ integration: IntegrationProtocol, brand: String? = nil) async -> AddIntegrationOutcome {
        let entries: [ConfigEntry]
        switch await host.integrations(.common(.configEntries(domain: integration.rawValue))) {
        case let .success(value): entries = ConfigEntry.list(from: value)
        case let .failure(error): return .failed(error.message)
        }
        let isLoaded = components.contains(integration.rawValue)
        return switch IntegrationAddDevice(protocol: integration, isLoaded: isLoaded, entries: entries) {
        case let .zwaveJS(entryId): .open(.zwaveJS(entryId: entryId))
        case .zha: .open(.zigbee)
        case .matter: .open(.matter)
        case .setUp, nil: .ask(.protocolMissing(integration, brand: brand))
        }
    }

    /// What going on with a question does.
    func goOn(with question: AddIntegrationQuestion) async -> AddIntegrationOutcome {
        switch question {
        case let .new(integration):
            return setUp(integration)
        case let .supportedBy(_, supporter):
            let integration = IntegrationProtocol(domain: supporter.domain)
            return integration == .unknown ? await pick(supporter) : await addDevice(integration)
        case let .alreadySetUp(integration):
            return .open(.address(RegistriesRoute.integration(domain: integration.domain).address))
        case let .yaml(integration):
            return .open(.documentation(Self.documentation(of: integration)))
        case .noSetUp:
            return .failed(nil)
        case let .protocolMissing(integration, _):
            return .open(.flow(.config(handler: integration.rawValue)))
        }
    }

    /// Whether picking an integration leads to a page of it, rather than to its set-up.
    func leadsToPage(_ integration: IntegrationDescription) -> Bool {
        let context = IntegrationPickContext(
            components: components,
            discoveredDomains: isDiscovered(integration) ? [integration.domain] : []
        )
        return IntegrationPick(integration, in: context) == .page
    }

    /// Whether devices of an integration were discovered, which the list says of it.
    func isDiscovered(_ integration: IntegrationDescription) -> Bool {
        integration.hasConfigFlow && discovered.contains { $0.flow.belongs(to: [integration.domain]) }
    }

    /// Its discovered devices when it has some, else its flow (`_createFlow`).
    private func setUp(_ integration: IntegrationDescription) -> AddIntegrationOutcome {
        .open(isDiscovered(integration) ? .page(integration) : .flow(.config(handler: integration.domain)))
    }

    /// Whether it allows one entry and has it. When the server cannot be asked its flow says so.
    private func isAlreadySetUp(_ integration: IntegrationDescription) async -> Bool {
        guard integration.isSingleConfigEntry,
              case let .success(value) = await host.integrations(
                  .common(.configEntries(domain: integration.domain))
              ) else {
            return false
        }
        return !ConfigEntry.list(from: value).isEmpty
    }

    private func outcome(
        of pick: IntegrationPick,
        for integration: IntegrationDescription
    ) -> AddIntegrationOutcome {
        switch pick {
        case let .supportedBy(domain):
            .ask(.supportedBy(
                integration,
                supporter: descriptions?.integration(domain) ?? IntegrationDescription(domain: domain, name: domain)
            ))
        case .page: .open(.page(integration))
        case .alreadySetUp: .ask(.alreadySetUp(integration))
        case .flow: .open(.flow(.config(handler: integration.domain)))
        case let .address(address): .open(.address(address))
        case .yaml: .ask(.yaml(integration))
        }
    }

    private static func helperAddress(_ domain: String) -> String {
        RegistriesRoute.addHelper(domain: domain).address
    }

    private static func documentation(of integration: IntegrationDescription) -> URL {
        AppConstants.WebURLs.homeAssistant.appendingPathComponent("integrations/\(integration.domain)")
    }
}
