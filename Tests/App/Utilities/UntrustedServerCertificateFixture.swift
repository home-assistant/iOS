import Foundation
import Security

/// A self-signed certificate no device trusts, and the failure a request to a server presenting it ends with,
/// carrying the turned-down trust the way CFNetwork and WebKit hand it over.
enum UntrustedServerCertificateFixture {
    static let host = "untrusted.example.com"
    static let url = URL(string: "https://untrusted.example.com:8123/")!

    private static let certificateBase64 = """
    MIIBdTCCARygAwIBAgIUYihUTVPgI8hrGzotYt5KTuMYkL0wCgYIKoZIzj0EAwIwIDEeMBwGA1UEAwwVdW50cnVzdGVkLmV4YW1w
    bGUuY29tMCAXDTI2MTIwNDEwNTcxOVoYDzIxMjYxMTEwMTA1NzE5WjAgMR4wHAYDVQQDDBV1bnRydXN0ZWQuZXhhbXBsZS5jb20w
    WTATBgcqhkjOPQIBBggqhkjOPQMBBwNCAARDbOxopwju78b4o67xqVNsvVS+JiPLOvqCjkdfa47WcmOG0206pH+ePfM0accCmDol
    hsb81iSjGvWNj7wPFsJMozIwMDAdBgNVHQ4EFgQUlMu1ooPnucXaDUDIhDkcbfIc1xMwDwYDVR0TAQH/BAUwAwEB/zAKBggqhkjO
    PQQDAgNHADBEAiAE8rZcTehXTuE2tECbbeufVruo+EvTKopYh986etAVOQIgZ+aL2VdB+FpxOAxxPmuoOkfS0/uFwSSuFN+coZPw
    z+Y=
    """

    /// A trust for the certificate that has been evaluated and failed, as it is once a request turned it down.
    static func makeTrust() -> SecTrust {
        let data = Data(base64Encoded: certificateBase64, options: .ignoreUnknownCharacters)!
        let certificate = SecCertificateCreateWithData(nil, data as CFData)!
        var trust: SecTrust?
        SecTrustCreateWithCertificates(certificate, SecPolicyCreateSSL(true, host as CFString), &trust)
        _ = SecTrustEvaluateWithError(trust!, nil)
        return trust!
    }

    static func makeError(trust: SecTrust = makeTrust()) -> NSError {
        NSError(domain: NSURLErrorDomain, code: URLError.Code.serverCertificateUntrusted.rawValue, userInfo: [
            NSURLErrorFailingURLPeerTrustErrorKey: trust,
            NSURLErrorFailingURLErrorKey: url,
            NSURLErrorFailingURLStringErrorKey: url.absoluteString,
        ])
    }
}
