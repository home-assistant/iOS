import Foundation
@testable import Shared

extension ServerInfo {
    /// A fake server's info whose only address is a loopback port nothing listens on, so nothing a
    /// test starts can reach a real Home Assistant on the network.
    static func loopback(name: String = "Fake Server") -> ServerInfo {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        info.connection.set(address: nil, for: .internal)
        info.connection.set(address: nil, for: .remoteUI)
        _ = info.connection.evaluateActiveURL()
        info.remoteName = name
        return info
    }
}
