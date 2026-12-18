import Foundation
import HADashboardStrategies
import HAKit

/// What the updates page shows (`ha-config-section-updates`): the updates that can be installed,
/// in cards (Home Assistant first, then each integration's by its name, then the apps), the
/// skipped ones when asked for, and the ones that cannot be installed from here.
public struct UpdatesPage: Equatable, Sendable {
    public let groups: [UpdateGroup]
    /// Only when skipped updates are shown.
    public let skipped: [UpdateRow]
    public let notInstallable: [UpdateRow]

    /// Nothing to show: "No updates available".
    public var isEmpty: Bool {
        groups.isEmpty && skipped.isEmpty && notInstallable.isEmpty
    }

    public init(groups: [UpdateGroup], skipped: [UpdateRow] = [], notInstallable: [UpdateRow] = []) {
        self.groups = groups
        self.skipped = skipped
        self.notInstallable = notInstallable
    }

    /// - Parameter showsSkipped: the page's "Show skipped updates".
    public init(entities: some Sequence<HAEntity>, presenter: DashboardEntityPresenter, showsSkipped: Bool) {
        let hass = presenter.hass
        let updates = UpdateRules.sorted(
            entities.filter { Domain(entityId: $0.entityId) == .update },
            presenter: presenter
        )
        func row(_ entity: HAEntity) -> UpdateRow {
            UpdateRules.row(entity, presenter: presenter)
        }

        let installable = updates.filter { UpdateRules.canInstall($0, showsSkipped: false) }
        var system: [UpdateRow] = []
        var apps: [UpdateRow] = []
        var byDomain: [(domain: String, rows: [UpdateRow])] = []
        for entity in installable {
            if UpdateRules.isSystem(entity) {
                system.append(row(entity))
                continue
            }
            let domain = hass.entities[entity.entityId]?.platform ?? "unknown"
            if domain == UpdateRules.appsDomain {
                apps.append(row(entity))
            } else if let index = byDomain.firstIndex(where: { $0.domain == domain }) {
                byDomain[index].rows.append(row(entity))
            } else {
                byDomain.append((domain, [row(entity)]))
            }
        }
        let integrations = byDomain
            .map { domain, rows in
                UpdateGroup(kind: .integration(domain: domain), title: presenter.integrationName(domain), rows: rows)
            }
            .sorted { ($0.title ?? "").localizedCaseInsensitiveCompare($1.title ?? "") == .orderedAscending }
        self.groups = (system.isEmpty ? [] : [UpdateGroup(kind: .system, rows: system)])
            + integrations
            + (apps.isEmpty ? [] : [UpdateGroup(kind: .apps, rows: apps)])
        self.skipped = showsSkipped ? updates.filter {
            UpdateRules.latestVersionIsSkipped($0) && UpdateRules.supports(.install, $0)
        }.map(row) : []
        self.notInstallable = updates.filter { UpdateRules.canNotInstall($0, showsSkipped: showsSkipped) }.map(row)
    }
}
