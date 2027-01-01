#if os(tvOS)
import SwiftUI

/// The pictures and gradients of a CSS `background`, the first in front.
struct TVBackgroundLayersView: View {
    let layers: [ThemeBackgroundLayer]
    /// By their addresses.
    let pictures: [String: UIImage]

    var body: some View {
        Canvas { context, size in
            for layer in layers.reversed() {
                switch layer.content {
                case let .gradient(gradient):
                    context.fill(Path(CGRect(origin: .zero, size: size)), with: gradient.shading(in: size))
                case let .picture(address):
                    guard let picture = pictures[address] else {
                        continue
                    }
                    let image = context.resolve(Image(uiImage: picture))
                    for tile in layer.tiles(of: picture.size, on: size) {
                        context.draw(image, in: tile)
                    }
                }
            }
        }
    }
}

extension ThemeBackgroundLayer {
    /// A picture of a few points across that repeats would take for ever to draw.
    private static let mostTiles = 2000

    /// Where a picture goes on a page: once, or as many times as it takes to cover it.
    func tiles(of picture: CGSize, on page: CGSize) -> [CGRect] {
        guard picture.width > 0, picture.height > 0, page.width > 0, page.height > 0 else {
            return []
        }
        let across = page.width / picture.width
        let down = page.height / picture.height
        let tile: CGSize = switch size {
        case .auto: picture
        case .cover: CGSize(width: picture.width * max(across, down), height: picture.height * max(across, down))
        case .contain: CGSize(width: picture.width * min(across, down), height: picture.height * min(across, down))
        case .stretch: page
        }
        let first = CGRect(
            x: (page.width - tile.width) * position.x,
            y: (page.height - tile.height) * position.y,
            width: tile.width,
            height: tile.height
        )
        guard repeats else {
            return [first]
        }
        let left = first.minX - (first.minX / tile.width).rounded(.up) * tile.width
        let top = first.minY - (first.minY / tile.height).rounded(.up) * tile.height
        let columns = Int(((page.width - left) / tile.width).rounded(.up))
        let rows = Int(((page.height - top) / tile.height).rounded(.up))
        guard columns * rows <= Self.mostTiles else {
            return [first]
        }
        return (0 ..< rows).flatMap { row in
            (0 ..< columns).map { column in
                CGRect(
                    x: left + CGFloat(column) * tile.width,
                    y: top + CGFloat(row) * tile.height,
                    width: tile.width,
                    height: tile.height
                )
            }
        }
    }
}

extension ThemeGradient {
    func shading(in size: CGSize) -> GraphicsContext.Shading {
        let gradient = Gradient(stops: stops.map { Gradient.Stop(color: Color($0.color), location: $0.location) })
        switch direction {
        case let .angle(degrees):
            let line = Self.line(at: degrees, in: size)
            return .linearGradient(gradient, startPoint: line.start, endPoint: line.end)
        case let .corner(corner):
            return .linearGradient(
                gradient,
                startPoint: CGPoint(x: size.width * (1 - corner.x), y: size.height * (1 - corner.y)),
                endPoint: CGPoint(x: size.width * corner.x, y: size.height * corner.y)
            )
        case let .circle(center), let .ellipse(center):
            let center = CGPoint(x: size.width * center.x, y: size.height * center.y)
            return .radialGradient(
                gradient,
                center: center,
                startRadius: 0,
                endRadius: hypot(max(center.x, size.width - center.x), max(center.y, size.height - center.y))
            )
        }
    }

    /// The line CSS draws a gradient along: through the middle, and as long as it takes for the corners to
    /// have the first and the last colour. 0° is up, and 90° to the right.
    static func line(at degrees: Double, in size: CGSize) -> (start: CGPoint, end: CGPoint) {
        let angle = degrees * .pi / 180
        let half = (abs(size.width * sin(angle)) + abs(size.height * cos(angle))) / 2
        let offset = CGPoint(x: sin(angle) * half, y: -cos(angle) * half)
        return (
            CGPoint(x: size.width / 2 - offset.x, y: size.height / 2 - offset.y),
            CGPoint(x: size.width / 2 + offset.x, y: size.height / 2 + offset.y)
        )
    }
}

#Preview {
    TVBackgroundLayersView(layers: [], pictures: [:])
}
#endif
