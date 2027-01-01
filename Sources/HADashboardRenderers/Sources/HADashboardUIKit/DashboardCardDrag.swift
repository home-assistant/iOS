import SwiftUI

/// A card of a view that is being dragged: the others make room for it as it goes, as if it were
/// dropped where the finger is, and the configuration only changes once it is.
@MainActor
final class DashboardCardDrag: ObservableObject {
    /// The cards in the order they are drawn in while one is dragged, and until the server has them in
    /// it. `nil` for the order of the configuration.
    @Published private(set) var preview: DashboardCardArrangement?
    /// The card that is dragged, while it has a place among the others.
    @Published private(set) var dragged: DashboardReorderableCard.ID?

    /// Where each card is drawn, in the view the drag goes over.
    var frames: [DashboardReorderableCard.ID: CGRect] = [:]

    /// How high the cards are in the order of the configuration.
    private var height: CGFloat?

    private var lifted: DashboardReorderableCard.ID?
    /// The card that last made room. It does so once: of two of different sizes, the finger can still be
    /// on it afterwards, and it would go back and forth.
    private var last: DashboardReorderableCard.ID?
    /// Where the finger was when room was last made, until it goes on from there.
    private var madeRoomAt: CGPoint?
    private var isSaving = false

    /// Tells the cards lifted from this view from those of another: the same card can be on the screen
    /// in two windows, and the one of another server can have the same name.
    private let token = UUID().uuidString
    /// How far the finger goes before another card makes room.
    private static let step = 10.0

    /// What is dragged when a card is. Its name tells it from a card of another view and from a text of
    /// another app, which a card that was lifted and let go before is not to be moved by.
    func provider(for id: DashboardReorderableCard.ID) -> NSItemProvider {
        let provider = NSItemProvider(object: id as NSString)
        provider.suggestedName = name(of: id)
        return provider
    }

    private func name(of id: DashboardReorderableCard.ID) -> String {
        "\(token)/\(id)"
    }

    /// Whether what is dragged over the view is the card that was lifted from it.
    func takes(_ providers: [NSItemProvider]) -> Bool {
        guard takesDrag, let lifted else {
            return false
        }
        return providers.contains { $0.suggestedName == name(of: lifted) }
    }

    /// The view was laid out. Only the height it has before the cards make room counts.
    func laidOut(height: CGFloat) {
        if preview == nil {
            self.height = height
        }
    }

    /// How high the view stays while the cards are in another order.
    var minimumHeight: CGFloat? {
        preview == nil ? nil : height
    }

    /// Whether a card is lifted. The move of the one before has to be saved first: the places on the
    /// screen are not those of the configuration until then.
    var takesDrag: Bool {
        lifted != nil && !isSaving
    }

    /// A card was held long enough to be dragged. SwiftUI says so again each time the card is drawn while
    /// it is dragged, which begins nothing new.
    func lift(_ id: DashboardReorderableCard.ID) {
        guard !isSaving, lifted != id else {
            return
        }
        lifted = id
        last = nil
        madeRoomAt = nil
    }

    /// The finger moved over the view. It does so many times a second, and only what changes is told and
    /// animated: an animation that is begun again each time never gets anywhere.
    func move(to point: CGPoint, from arrangement: DashboardCardArrangement, animation: Animation? = nil) {
        guard takesDrag, let lifted else {
            return
        }
        if dragged != lifted {
            withAnimation(animation) {
                dragged = lifted
            }
        }
        if let from = madeRoomAt, hypot(point.x - from.x, point.y - from.y) >= Self.step {
            madeRoomAt = nil
        }
        guard let target = frames.first(where: { $0.value.contains(point) })?.key, target != lifted else {
            last = nil
            return
        }
        // The cards are laid out anew under a finger that did not go anywhere. The one that comes under
        // it that way is not one it went to: in columns, that would move the cards again and again.
        guard madeRoomAt == nil else {
            last = target
            return
        }
        guard target != last else {
            return
        }
        last = target
        if let moved = (preview ?? arrangement).moving(lifted, toPlaceOf: target) {
            madeRoomAt = point
            withAnimation(animation) {
                preview = moved
            }
        }
    }

    /// The finger left the view: everything goes back.
    func leave() {
        guard !isSaving else {
            return
        }
        preview = nil
        dragged = nil
        last = nil
        madeRoomAt = nil
    }

    /// The card was let go where it is drawn.
    ///
    /// - Returns: What that changes in the configuration of the view at `view`. ``finish()`` ends it.
    func drop(on arrangement: DashboardCardArrangement, view: DashboardConfigPath) -> DashboardCardMove? {
        defer {
            lifted = nil
            dragged = nil
        }
        guard let lifted, let place = preview?.position(of: lifted),
              let move = arrangement.move(lifted, to: place.position, in: place.collection, view: view) else {
            leave()
            return nil
        }
        isSaving = true
        return move
    }

    /// The server has the card in its place, or did not take it: the configuration is drawn again.
    func finish() {
        isSaving = false
        preview = nil
        last = nil
        madeRoomAt = nil
    }
}
