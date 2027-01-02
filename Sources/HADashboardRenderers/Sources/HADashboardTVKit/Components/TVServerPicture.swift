#if os(tvOS)
import SwiftUI

/// Reads a picture from the server through the dashboard's context, again whenever what it is a
/// picture of changes, and on a timer for a camera.
struct TVServerPicture: ViewModifier {
    @EnvironmentObject private var context: DashboardContext

    let source: DashboardImageSource?
    /// How often the picture is read again. `nil` for one that stays as it is.
    var refreshInterval: Duration?
    @Binding var picture: UIImage?

    func body(content: Content) -> some View {
        content.task(id: source) {
            guard let source else {
                picture = nil
                return
            }
            repeat {
                if let data = await data(of: source), let image = UIImage(data: data) {
                    picture = await image.byPreparingForDisplay() ?? image
                }
                guard let refreshInterval else {
                    return
                }
                try? await Task.sleep(for: refreshInterval)
            } while !Task.isCancelled
        }
    }

    private func data(of source: DashboardImageSource) async -> Data? {
        switch source {
        case .camera: await context.loadImageData(source)
        case let .serverPath(address): await context.pictureData(at: address)
        }
    }
}

extension View {
    func serverPicture(
        _ source: DashboardImageSource?,
        refreshedEvery interval: Duration? = nil,
        into picture: Binding<UIImage?>
    ) -> some View {
        modifier(TVServerPicture(source: source, refreshInterval: interval, picture: picture))
    }
}
#endif
