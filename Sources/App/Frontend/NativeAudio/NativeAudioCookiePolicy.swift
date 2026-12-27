import Foundation

enum NativeAudioCookiePolicy {
    static func cookies(
        _ cookies: [HTTPCookie], for url: URL, source: NativeAudioOrigin, now: Date = Date()
    ) -> [HTTPCookie] {
        guard NativeAudioOrigin(url: url) == source else { return [] }
        return cookies.filter { cookie in
            let host = url.host?.lowercased() ?? ""
            let domain = cookie.domain.lowercased()
            let bareDomain = domain.hasPrefix(".") ? String(domain.dropFirst()) : domain
            let matchesHost = host == bareDomain || (domain.hasPrefix(".") && host.hasSuffix(".\(bareDomain)"))
            let path = url.path.isEmpty ? "/" : url.path
            let matchesPath = path == cookie.path ||
                (
                    path.hasPrefix(cookie.path) &&
                        (cookie.path.hasSuffix("/") || path.dropFirst(cookie.path.count).first == "/")
                )
            let port = url.port ?? (url.scheme?.lowercased() == "https" ? 443 : 80)
            let matchesPort = cookie.portList.map { $0.isEmpty || $0.contains(NSNumber(value: port)) } ?? true
            return matchesHost && matchesPath && matchesPort &&
                (!cookie.isSecure || url.scheme?.lowercased() == "https") &&
                (cookie.expiresDate.map { $0 > now } ?? true)
        }
    }
}
