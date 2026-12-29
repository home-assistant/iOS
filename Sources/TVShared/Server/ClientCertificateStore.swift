import HAAuthKit

/// Keeps the client certificate the TV was given for a server.
public protocol ClientCertificateStore {
    func read() -> HAClientCertificate?
    func save(_ certificate: HAClientCertificate)
    func remove()
}

extension HAKeychainClientCertificateStore: ClientCertificateStore {}
