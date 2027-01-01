import HADashboardRuntimeKit
import HADashboardUIKit

/// The server's side of a dashboard being edited, through the pages' host.
@MainActor
final class DashboardEditorServerStore<Host: DashboardEditorHost>: DashboardEditStore {
    private let host: Host
    private let urlPath: String?

    init(host: Host, urlPath: String?) {
        self.host = host
        self.urlPath = urlPath
    }

    func read() async throws -> HADashboardValue {
        switch await host.rawDashboardConfiguration(urlPath: urlPath) {
        case let .success(answer):
            let configuration = HADashboardValue(preserving: answer)
            // An answer that is no dashboard is never edited, and so never written back.
            guard configuration.objectValue != nil else {
                throw DashboardEditStoreError.failed(nil)
            }
            return configuration
        case let .failure(error):
            throw DashboardTakeControl.isMissingConfig(error.message)
                ? DashboardEditStoreError.notStored
                : DashboardEditStoreError.failed(error.message)
        }
    }

    func save(_ configuration: HADashboardValue) async throws {
        let request = DashboardsServerRequest.saveDashboardConfig(urlPath: urlPath, config: configuration)
        if case let .failure(error) = await host.dashboards(request) {
            throw DashboardEditStoreError.failed(error.message)
        }
    }

    func delete() async throws {
        if case let .failure(error) = await host.dashboards(.deleteDashboardConfig(urlPath: urlPath)) {
            throw DashboardEditStoreError.failed(error.message)
        }
    }
}
