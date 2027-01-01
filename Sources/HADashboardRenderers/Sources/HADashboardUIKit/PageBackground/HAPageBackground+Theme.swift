import SwiftUI

extension HAPageBackground {
    /// A page with the pictures of it that have been fetched. A page none of whose pictures and
    /// gradients can be drawn is in its fallback colour, on which see-through cards stand out.
    init(_ page: ThemePage, picture: (String) -> DashboardPagePicture?) {
        let layers = page.layers.compactMap { layer -> HAPageBackgroundLayer? in
            let content: HAPageBackgroundLayer.Content
            switch layer.content {
            case let .gradient(gradient):
                content = .gradient(HAPageBackgroundGradient(gradient))
            case let .picture(address):
                guard let picture = picture(address) else {
                    return nil
                }
                // A picture that repeats is laid out by what it is drawn from.
                content = .image(
                    Image(uiImage: picture.image),
                    size: layer.repeats ? picture.image.size : picture.size
                )
            }
            return HAPageBackgroundLayer(
                content: content,
                size: .init(layer.size),
                position: UnitPoint(layer.position),
                repeats: layer.repeats
            )
        }
        let isMissing = page.isUnreadable || (layers.isEmpty && !page.layers.isEmpty)
        self.init(
            color: Color(isMissing ? page.fallbackColor : page.color),
            layers: layers,
            opacity: page.opacity,
            isFixed: page.isFixed
        )
    }
}

extension HAPageBackgroundLayer.Size {
    init(_ size: ThemeBackgroundSize) {
        switch size {
        case .auto: self = .auto
        case .cover: self = .cover
        case .contain: self = .contain
        case .stretch: self = .stretch
        }
    }
}

extension HAPageBackgroundGradient {
    init(_ gradient: ThemeGradient) {
        let direction: Direction = switch gradient.direction {
        case let .angle(degrees): .angle(degrees)
        case let .corner(corner): .corner(UnitPoint(corner))
        case let .circle(center): .circle(center: UnitPoint(center))
        case let .ellipse(center): .ellipse(center: UnitPoint(center))
        }
        self.init(direction: direction, stops: gradient.stops.map { stop in
            Gradient.Stop(color: Color(stop.color), location: stop.location)
        })
    }
}

extension UnitPoint {
    init(_ position: ThemeBackgroundPosition) {
        self.init(x: position.x, y: position.y)
    }
}
