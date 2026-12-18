#if !os(watchOS)
import SwiftUI

/// A person's details below their history: where they are on a map, and what can be done about
/// it. The SwiftUI counterpart of the frontend's `more-info-person`.
@available(iOS 17.0, *)
public struct HAMoreInfoPerson: View {
    private let places: [HAMapPlace]
    private let actions: [HAMoreInfoAction]

    /// - Parameters:
    ///   - places: what the map shows: the person, where they say where they are.
    ///   - actions: the buttons under it, "Create zone" where the person is in none.
    public init(places: [HAMapPlace], actions: [HAMoreInfoAction] = []) {
        self.places = places
        self.actions = actions
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            if !places.isEmpty {
                HAMap(places: places)
                    .frame(height: Self.mapHeight)
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
            }
            if !actions.isEmpty {
                HAMoreInfoActionRow(actions: actions)
            }
        }
    }

    /// `ha-map`'s height in the dialog.
    private static let mapHeight: CGFloat = 300
}

#Preview {
    if #available(iOS 17.0, *) {
        HAMoreInfoPerson(
            places: [HAMapPlace(id: "person.anne", name: "Anne", label: "A", latitude: 52.37, longitude: 4.895)],
            actions: [HAMoreInfoAction(id: "create_zone", title: "Create zone") {}]
        )
        .padding()
    }
}

@available(iOS 17.0, *)
extension HAMoreInfoPerson: FrontendComponent {
    public static var frontendComponentName: String { "more-info-person" }
    public static var frontendComponentVersion: String { "2026-12-18" }
}

#endif
