import HADashboardUIKit
import Shared
import UIKit

/// Fetches the pictures a server's Markdown shows from where the frontend would have the browser
/// fetch them: the server for a path of its own, and the host it names for any other address,
/// which is told nothing about the user or the server.
///
/// What was fetched is kept for as long as this is, so a row scrolled back into view has its
/// picture at once. A screen opened again has a new one, and fetches again.
final class NativeHomeMarkdownPictures {
    private let loadServerPicture: (_ path: String) async -> Data?
    private let loadRemotePicture: (_ url: URL) async -> Data?
    private let cache = NSCache<NSString, UIImage>()

    /// - Parameters:
    ///   - loadRemotePicture: fetches a picture from another host, with nothing of the user's along.
    ///   - loadServerPicture: fetches a picture from an address read against the server's own: a
    ///     path of the server, signed in, or another host that leaves the scheme to the server's.
    init(
        loadRemotePicture: @escaping (_ url: URL) async -> Data? = RemoteImageLoader.shared.data(from:),
        loadServerPicture: @escaping (_ path: String) async -> Data?
    ) {
        self.loadRemotePicture = loadRemotePicture
        self.loadServerPicture = loadServerPicture
    }

    /// What ``HAMarkdownText`` fetches its pictures with.
    var loader: HAMarkdownImageLoader {
        HAMarkdownImageLoader(
            cached: { [cache] in cache.object(forKey: $0 as NSString) },
            load: { [self] in await picture(at: $0) }
        )
    }

    /// The picture at an address as the text has it. `nil` when it cannot be had or is none.
    func picture(at address: String) async -> UIImage? {
        guard let data = await data(at: address),
              let picture = UIImage(data: data) ?? SVGImageRenderer.image(from: data) else {
            return nil
        }
        cache.setObject(picture, forKey: address as NSString)
        return picture
    }

    private func data(at address: String) async -> Data? {
        if address.hasPrefix("//") {
            // "The page's own scheme", which is the server's: its address is what such a host is
            // read against, and only the server's own is fetched signed in.
            return await loadServerPicture(address)
        }
        if let url = URL(string: address), let scheme = url.scheme?.lowercased() {
            guard ["http", "https"].contains(scheme) else {
                return nil
            }
            return await loadRemotePicture(url)
        }
        // A path without its leading slash is under the page's, which is the server's too.
        return await loadServerPicture(address.hasPrefix("/") ? address : "/" + address)
    }
}
