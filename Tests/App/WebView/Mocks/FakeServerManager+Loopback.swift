import Foundation
@testable import Shared

/// Servers on a closed loopback port. Registering servers lets the app connect to them, so tests that
/// swap `Current.servers` use these rather than the default fake address, which could reach a real
/// instance on the local network.
extension FakeServerManager {
    static func loopback(_ count: Int) -> FakeServerManager {
        let manager = FakeServerManager()
        for _ in 0 ..< count {
            manager.addLoopback()
        }
        return manager
    }

    @discardableResult
    func addLoopback() -> Server {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        _ = info.connection.evaluateActiveURL()
        return add(identifier: .init(rawValue: UUID().uuidString), serverInfo: info)
    }
}

extension Server {
    /// A fake server on a closed loopback port; see `FakeServerManager.loopback(_:)`.
    static func loopback() -> Server {
        .fake { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
            _ = info.connection.evaluateActiveURL()
        }
    }
}
