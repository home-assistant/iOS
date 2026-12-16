import Foundation

/// A self-signed client certificate and its key as a PKCS#12 bundle (password `secret`, subject
/// "HA Test Client"), written to a file of its own for the import screens to read.
enum ClientCertificateFixture {
    static let password = "secret"
    static let displayName = "HA Test Client"

    static func writeToTemporaryFile() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("client-certificate-\(UUID().uuidString).p12")
        try data.write(to: url)
        return url
    }

    static var data: Data {
        Data(base64Encoded: base64.replacingOccurrences(of: "\n", with: ""))!
    }

    private static let base64 = """
    MIIJlgIBAzCCCVQGCSqGSIb3DQEHAaCCCUUEgglBMIIJPTCCA8cGCSqGSIb3DQEHBqCCA7gwggO0AgEAMIIDrQYJKoZIhvcNAQcB
    MBwGCiqGSIb3DQEMAQMwDgQIcRnhUmtXG4ACAggAgIIDgJBUkd2JWbumRCrru3Rsr2klawNJ6tWktZuQ1fY65DxDQQ6H3J1+Ujuo
    SnMVURqOC+a4Qchhn3O2BkgD7e7o9yQUMiA8VxcV97hSP/E5vpZxu+tVvo3Uv6oaUbzDwO3EJb/kOUDeg4a2hilL0HRXQteMskCs
    7C1dGkbWUItCY3hC4qVxb6QocqHkoeKcjfnz4XthRcc3AIEiTZ1PuAnqYXyABdwqiEOPH8ixaMpysGWLGqXPzzMj70BpQ3ybElox
    HsMxeTNAEJ88lpyORLO6QDf1T4dxbVRtotoiT4gzFbslJhAoq8dApFU0+n64Lzw/NYEv09hhT09VfIybMhkRJwXCVwj4mg7ioxG8
    X/BoR/kKIU3JCCXl1+5hamtVUzle8vxYkmK9m78wpXd7S+uFMYtBpFANgu9b1nfmWkAjkXyMO6zowvkcx1LtMPezNQARMv+LrXlh
    fXLR9lNtJLDzrR3QBHCFiP1tGbGNhvYgPr3ExfBRbaBwwHVEWafKQQ+mENYFtP0A/34CSYCKaPdgw9y7lzMiEdkDM9gdcRrl06o4
    q5TSQjiCLXc/IOanw8UJYRwIeI5DlotsGqCgFteh5AF3azjUwPIhXRCiZaIKU7E4lPSmA8DgTqHqGU7JrPvcKXo+p4khgu67b++o
    Lb/x9ie8GUjyR5pCvJKjZUNj6nr+zF+ReCIZuf7LmjX3K4tpvppUPZ5+ENZUuXf0DcQuPSRzGIN2Z+1UQm3/U73hhzNznSMJhAio
    Kla/rsCc1Q64ah1/udlGhEGbAQaCq79ldRT9Qje2aXZcwxeMMEh29qUztaWCVwhSGYjvY0caShER04QraE9/wpXynatFkO0Ck7rS
    8fFfOZ86cx1KAVoOvepcDAMdgEzGkbh0hJXuxPHG2nJfZ+hc5hUjD3LerXrYP+HS2GacWmhZODIKQPHDci4Npv7dONmdWbP/Nise
    +LUX2Z7lQ56Z1xQgoKb7V+6l6jdMEWDsFo4UNowLpEi5chLC7w8IC3FpCyIhEO7wecOhhj2jegEFe2h5fwfYSWiPydwemwotPKFA
    3Zo4zZFP7fKbeMYQKmMTytt49xEw1qbLhlQvFI6tR/Qp5XawgRv/Dt140atOOolE1XEZJQenQVriVNjalJglAh1XASWpKPj76IU+
    QG6ciB7/FCb8SkNH+sOX1//XqG9sePR+ecDkN2WPMIIFbgYJKoZIhvcNAQcBoIIFXwSCBVswggVXMIIFUwYLKoZIhvcNAQwKAQKg
    ggTuMIIE6jAcBgoqhkiG9w0BDAEDMA4ECJdfTBjsVc6VAgIIAASCBMjvwHGtMUiijQFCVr8hHeVW98ad31OPs4A8zAmUK+rzkZul
    62Q7VQobl3Q64u5O3Y/BS+rJ4cInFss4yCmO/qdcHtKsD/KT34ivI5lT1szzmH7Xq2voy4ueiqgtdAPiC9zljEkdD0rof5uZakOC
    j/2S/w0yaQWCytzIROLF/BiqcSDJSQkt/UrjV+UDDf1voVpw5z6sPCwbiIQPZjizF0YP5hIjT7weLnmqZzFi/QRU3cbEUtgosCTx
    uaBBFNpKTp7yQhJRDnjaSrxR1JqGjCVqfd1MbWaGNFg+ixfdMdup46ziK5DWHNsnN1RUysHUbLgMr62Vz+z8tY+W+sKNlo3BSwL2
    0pnHfuE74q5PEvT8pwsWobbI3DPR5BUeodiJpbuHR43WlvmxvkPzTdDa9orPEYc3/WPtsdvEGb/F3RU8wxlJVhksuX/zrPQs6BX8
    Ov9g811sS8hFPvsXK9ED4zwwcesKoEfpwPOat6dVzC/ayisPNGrhX0+kBZ1OCNCF0KNoPFNl2+2OTvV64DUpooE52f7Qznp0tK/b
    WIQmrN9Tuyju9m8UI6t9wTHmmWtD+ifWwd5dDqMx5arUoBQoDvGRnWJ897roOwPSdXqpp46e7cVY9T+M8agh33eqx0r1bR0ZW5sn
    bTyWZLfC3pVvP8bLwL2zfaEedsw0tlpGfSe71RZYFGLj1WKU4Aq40r9oeaBlUhOumP0Y6jwSQP/uv1hNIHuYaDQY4Af1sgYBve/w
    ILr3GYuKLZZlo2yBQjgvcT9aA91/GISu4RUHzoJIgyNs2Bdaga+Eh4DuDbjRkBHTeF7z8MLXpwV0F4KBBSZbnXgo7kKVS5tR2D+w
    nbs751s2z8kwmhLJWrWnJG665LnIky4KZlqNzYa11GOyrsJhmzCEyq6iYLIjJNrmme3jwDNDw5xGfhZpUz5tr1RrqitO61ZArLA+
    YemnkX0/rYceHy8dKGpRMFr1t6RuSCqMG1sPEDPALasIqKD97dVaMdoG6fyE93s1lg5mo39g/UMuW0+viLzbZ6MhQKYQnc7SwWEa
    l05YoNqkEHHpErsqBKnM+SVTweERK2jpel57qcZ893THztdjv7sWW/fuDQ3wXuFPwVnaJ9ZD4Q5xAPkJh0SYg1TczzJFfnAr5NZq
    EuONUUs0o4RV+e9Pyxvy2Hwp55YJI3GdviuLQx5Usz0bG1U2fOs+t5uSao2sIfUV2qVIDL4A80Yl/YT0XcxUsLaeWh734DvdBKl8
    iJtf3WkyNi2kJcZqIYj6zfYhh23l/oxYETPgzxNY2CwsoMg6kxnYgD23NpBLBv/12eiP9qNpR8c5meJLZgwYNBaTaJ8N6m+qoZsl
    yGso9KppzV2NhGFvOVcdc4NctAuF45jOAj54jHjY4c9HngaS8QUQQxYk11UMiaKJqYflFacrdoR6TAs36ZbWBMTfYp78hVPbknxG
    RJraVYXmQv4hOXm6Ff6Owz7hhdaxJEP7jqlMe0CxrRIeeFmjMaTTbSIUBfXPmS+ISWG67lmayPdgLXbrzdisv3dvirVSlFt9550u
    UhqOVThRIP6KtLX885O26AN6yhj0F8/c0VoGVhFoF41fuZCnDmtjBD4N4Q+ttGi4YNP9k0P4zeXLgwqzC6JWe34xUjAjBgkqhkiG
    9w0BCRUxFgQUEdKKnHcFdJP1xcvDr8ICZRiyCPUwKwYJKoZIhvcNAQkUMR4eHABIAEEAIABUAGUAcwB0ACAAQwBsAGkAZQBuAHQw
    OTAhMAkGBSsOAwIaBQAEFOf09k63UIRdtxBwiOwj1tDcTuf8BBCdPwa4wJBfiAaa1T5yNlqhAgIIAA==
    """
}
