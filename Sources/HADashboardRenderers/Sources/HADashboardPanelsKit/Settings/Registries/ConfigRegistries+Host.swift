import HADashboardUIKit
import SwiftUI

extension ConfigRegistries {
    /// Reads the registries from the server, all three at once. `nil` when one could not be read.
    ///
    /// They are thousands of rows on a large home, so they are taken apart away from the main actor:
    /// a page is read while it is being pushed.
    @MainActor
    static func load(from host: some DashboardPanelsHost) async -> ConfigRegistries? {
        async let devices = host.config(.devices)
        async let entities = host.config(.entities)
        async let entries = host.config(.configEntries(types: []))
        guard case let .success(devices) = await devices,
              case let .success(entities) = await entities,
              case let .success(entries) = await entries else {
            return nil
        }
        return await Task.detached(priority: .userInitiated) {
            ConfigRegistries(
                devices: ConfigDevice.list(from: devices),
                entities: ConfigEntity.list(from: entities),
                configEntries: ConfigEntry.list(from: entries)
            )
        }.value
    }
}
