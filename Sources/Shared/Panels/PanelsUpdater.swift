import Foundation
import GRDB
import HAKit
import PromiseKit
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

public protocol PanelsUpdaterProtocol {
    func update()
}

final class PanelsUpdater: PanelsUpdaterProtocol {
    static var shared = PanelsUpdater()

    private var tokens: [(promise: Promise<HAPanels>, cancel: () -> Void)?] = []
    private var lastUpdate: Date?

    private var inForeground = true

    init() {
        #if canImport(UIKit)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(enterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        #endif
    }

    public func update() {
        guard !Current.isAppExtension else { return }
        if let lastUpdate, lastUpdate.timeIntervalSinceNow > -5 {
            Current.Log.verbose("Skipping panels update, last update was \(lastUpdate)")
            return
        } else {
            lastUpdate = Date()
        }
        tokens.forEach({ $0?.cancel() })
        tokens = []

        Current.Log.verbose("Updating panels, servers count \(Current.servers.all.count)")
        for server in Current.servers.all {
            let request = Current.api(for: server)?.connection.send(.panels())
            tokens.append(request)

            request?.promise.done({ [weak self] panels in
                self?.saveInDatabase(panels, server: server)
                self?.updateAreasDashboard(panels, server: server)
            }).cauterize()
        }
    }

    @objc private func enterBackground() {
        tokens.forEach({ $0?.cancel() })
        tokens = []
    }

    /// Keeps the dashboard an area's view lives on for this server in the app group, so a widget
    /// can deep link into it without a connection of its own. See
    /// `AppPanel.updateAreasDashboard(panels:serverId:on:)`.
    private func updateAreasDashboard(_ panels: HAPanels, server: Server) {
        guard let connection = Current.api(for: server)?.connection else { return }
        Task {
            await AppPanel.updateAreasDashboard(
                panels: panels,
                serverId: server.identifier.rawValue,
                on: connection
            )
        }
    }

    /// Not private so tests can drive the write without standing up a websocket connection.
    func saveInDatabase(_ panels: HAPanels, server: Server) {
        let appPanels = panels.allPanels.map { panel in
            AppPanel(
                serverId: server.identifier.rawValue,
                icon: panel.icon,
                title: panel.title,
                path: panel.path,
                component: panel.component,
                showInSidebar: panel.showInSidebar
            )
        }

        // The write used to run wherever the `.panels()` promise resolved — the main thread — with no
        // background task held, so backgrounding mid-commit froze the process while it still held the
        // app-group SQLite file lock (0xdead10cc, the app's second-largest crash).
        let serverId = server.identifier.rawValue
        AppDatabaseSuspension.performProtectedWork(named: .panelsSave) {
            do {
                try Current.database().write { db in
                    try AppPanel.filter(Column(DatabaseTables.AppPanel.serverId.rawValue) == serverId)
                        .deleteAll(db)
                    for panel in appPanels {
                        try panel.save(db)
                    }
                }
            } catch {
                Current.Log.error("Error saving panels in database: \(error)")
            }
        }
    }
}
