import CryptoKit
import Shared
import TVServices
import UIKit

/// Keeps the Top Shelf showing the areas of the home: the one the TV is in first, then the others in the
/// order they have in Home Assistant.
@MainActor
final class TVTopShelf {
    typealias LoadPicture = @MainActor (_ path: String) async -> Data?

    private struct Request: Equatable {
        let areas: [DashboardArea]
        let first: String?
    }

    private let folder: TVTopShelfFolder?
    private let didChange: @MainActor () -> Void
    private var shown: Request?
    private var task: Task<Void, Never>?
    private var isWriting = false

    init(
        folder: TVTopShelfFolder? = .shared,
        didChange: @escaping @MainActor () -> Void = { TVTopShelfContentProvider.topShelfContentDidChange() }
    ) {
        self.folder = folder
        self.didChange = didChange
    }

    /// Shows the areas, unless they are what it shows already. tvOS may have cleared the folder since,
    /// which is in the caches.
    ///
    /// - Parameter first: the area the TV is in.
    func show(_ groups: [TVAreaGroup], first: String?, loadPicture: @escaping LoadPicture) {
        let request = Request(areas: Self.ordered(groups, first: first), first: first)
        guard let folder, request != shown || !(isWriting || areas(request.areas, areIn: folder)) else {
            return
        }
        shown = request
        isWriting = true
        task?.cancel()
        task = Task { [weak self] in
            let isComplete = await self?.write(request.areas, to: folder, loadPicture: loadPicture) ?? true
            guard !Task.isCancelled else {
                return
            }
            self?.isWriting = false
            // What could not be read or written is tried again the next time the home is read.
            if !isComplete {
                self?.shown = nil
            }
        }
    }

    /// Goes back to the app's own image, as before the TV was signed in.
    func clear() {
        task?.cancel()
        isWriting = false
        shown = nil
        folder?.remove()
        didChange()
    }

    /// Waits for what was last asked for to be shown.
    func finish() async {
        await task?.value
    }

    static func ordered(_ groups: [TVAreaGroup], first: String?) -> [DashboardArea] {
        let areas = groups.flatMap(\.areas)
        return areas.filter { $0.areaId == first } + areas.filter { $0.areaId != first }
    }

    private func areas(_ areas: [DashboardArea], areIn folder: TVTopShelfFolder) -> Bool {
        guard !areas.isEmpty else {
            return true
        }
        return folder.read()?.items.allSatisfy { folder.hasImage($0.image) } ?? false
    }

    /// - Returns: whether every area is written, with the image it should have.
    private func write(
        _ areas: [DashboardArea],
        to folder: TVTopShelfFolder,
        loadPicture: LoadPicture
    ) async -> Bool {
        var items: [TVTopShelfContents.Item] = []
        var isComplete = true
        do {
            for area in areas {
                guard let url = TVLink.url(areaId: area.areaId) else {
                    continue
                }
                var image = Self.imageName(for: area, picture: area.picture)
                if !folder.hasImage(image) {
                    var picture: UIImage?
                    if let path = area.picture {
                        picture = await loadPicture(path).flatMap(UIImage.init(data:))
                        if picture == nil {
                            isComplete = false
                            image = Self.imageName(for: area, picture: nil)
                        }
                    }
                    guard !Task.isCancelled else {
                        return false
                    }
                    try folder.writeImage(
                        TVTopShelfImage.data(name: area.name, picture: picture, icon: area.icon),
                        name: image
                    )
                }
                items.append(.init(id: area.areaId, title: area.name, image: image, url: url))
            }
            guard !Task.isCancelled else {
                return false
            }
            let contents = TVTopShelfContents(title: L10n.HomeView.Areas.title, items: items)
            if items.isEmpty {
                folder.remove()
            } else if contents != folder.read() {
                try folder.write(contents)
            } else {
                return isComplete
            }
            didChange()
        } catch {
            Current.Log.error("The Top Shelf could not be written: \(error)")
            return false
        }
        return isComplete
    }

    /// Named after what is drawn, so that an image is drawn once, and again when the area's changes.
    private static func imageName(for area: DashboardArea, picture: String?) -> String {
        let drawn = [area.name, picture.map { "picture \($0)" } ?? "icon \(area.icon ?? "")"].joined(separator: "\n")
        return SHA256.hash(data: Data(drawn.utf8)).prefix(16).map { String(format: "%02x", $0) }.joined() + ".jpg"
    }
}
