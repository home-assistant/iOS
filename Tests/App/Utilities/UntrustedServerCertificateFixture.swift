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

    /// The same host's certificate as a server sends it with its chain: issued by a private CA, followed by
    /// that CA's certificate.
    private static let chainedCertificateBase64 = """
    MIIBeDCCAR2gAwIBAgIUGEBlfDupWUUvhI1OApOBW3mbhtEwCgYIKoZIzj0EAwIwGjEYMBYGA1UEAwwPRXhhbXBsZSBUZXN0IENB
    MCAXDTI2MTIwNDEzMTIxN1oYDzIxMjYxMTEwMTMxMjE3WjAgMR4wHAYDVQQDDBV1bnRydXN0ZWQuZXhhbXBsZS5jb20wWTATBgcq
    hkjOPQIBBggqhkjOPQMBBwNCAAQTbGCMUJdVYVEEof4MOkWamBeVTw/Ci+QbJ8Usrw6ifk8t/0rxpAjKyeXgHUlBcnD+uccq7nfL
    0ndGGPbQc722ozkwNzAgBgNVHREEGTAXghV1bnRydXN0ZWQuZXhhbXBsZS5jb20wEwYDVR0lBAwwCgYIKwYBBQUHAwEwCgYIKoZI
    zj0EAwIDSQAwRgIhAPe+xy6xWGjK+YB9rJcGwFmtHoguN+9kP/eV9E9BBRggAiEA60ujSPGBLjqdzGmmiXM1Lhfj4roVsl4a4yQY
    1LB/2p8=
    """
    private static let issuerCertificateBase64 = """
    MIIBejCCASCgAwIBAgIULvw3tipQptJfpl+3IpMMmXyXvg8wCgYIKoZIzj0EAwIwGjEYMBYGA1UEAwwPRXhhbXBsZSBUZXN0IENB
    MCAXDTI2MTIwNDEzMTIxN1oYDzIxMjYxMTEwMTMxMjE3WjAaMRgwFgYDVQQDDA9FeGFtcGxlIFRlc3QgQ0EwWTATBgcqhkjOPQIB
    BggqhkjOPQMBBwNCAAQrSxw3mTRbf+qKdoIAMgJEn6nHAtVM/EZTOTl0sb/TO3x3puoj5CNUKyWS1KlEpVRdqikEEqtpIPJpLd7C
    8b6Fo0IwQDAdBgNVHQ4EFgQUQrG3kWkWi8ukH8cZfVYKDkc9QU8wDwYDVR0TAQH/BAUwAwEB/zAOBgNVHQ8BAf8EBAMCAgQwCgYI
    KoZIzj0EAwIDSAAwRQIhANOrh08dJqiux7gYhI/UXtrxDG0z25/R7/lrHJDna/9mAiBNLhOlcmoWur80wYt6sbhOlDzyw5w2FMER
    Rr+vrz1DAA==
    """
    static let issuer = "Example Test CA"

    /// A trust for the certificate that has been evaluated and failed, as it is once a request turned it down.
    static func makeTrust() -> SecTrust {
        makeTrust(certificates: [certificate(certificateBase64)])
    }

    /// A trust for a server that sent its chain: its own certificate, then the private CA that issued it.
    static func makeChainedTrust() -> SecTrust {
        makeTrust(certificates: [certificate(chainedCertificateBase64), certificate(issuerCertificateBase64)])
    }

    static func makeError(trust: SecTrust = makeTrust(), failingURL: URL = url) -> NSError {
        NSError(domain: NSURLErrorDomain, code: URLError.Code.serverCertificateUntrusted.rawValue, userInfo: [
            NSURLErrorFailingURLPeerTrustErrorKey: trust,
            NSURLErrorFailingURLErrorKey: failingURL,
            NSURLErrorFailingURLStringErrorKey: failingURL.absoluteString,
        ])
    }

    private static func certificate(_ base64: String) -> SecCertificate {
        let data = Data(base64Encoded: base64, options: .ignoreUnknownCharacters)!
        return SecCertificateCreateWithData(nil, data as CFData)!
    }

    private static func makeTrust(certificates: [SecCertificate]) -> SecTrust {
        var trust: SecTrust?
        SecTrustCreateWithCertificates(certificates as CFArray, SecPolicyCreateSSL(true, host as CFString), &trust)
        _ = SecTrustEvaluateWithError(trust!, nil)
        return trust!
    }
}
