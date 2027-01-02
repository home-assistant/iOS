import Foundation

/// What every HLS camera player needs to know about the stream the server started, whichever
/// platform draws it.
public enum CameraHLSStream {
    /// Resolves the playlist against the server's URL. `hls_path` comes back server-absolute, so
    /// appending it with its leading slash intact leaves a double slash in the URL and swallows the
    /// base path of a server installed under a subpath.
    public static func playlistURL(baseURL: URL, hlsPath: String) -> URL {
        let relativePath = hlsPath.hasPrefix("/") ? String(hlsPath.dropFirst()) : hlsPath
        return baseURL.appendingPathComponent(relativePath)
    }

    /// Whether AVFoundation's own networking would fail to reach this server. It cannot present a
    /// client certificate, and it never raises the trust challenge a security exception answers, so
    /// either one means the app has to fetch the stream itself. A local file needs neither.
    public static func needsCustomLoading(url: URL, connection: ConnectionInfo) -> Bool {
        guard !url.isFileURL else { return false }
        return connection.securityExceptions.hasExceptions || connection.clientCertificate != nil
    }
}
