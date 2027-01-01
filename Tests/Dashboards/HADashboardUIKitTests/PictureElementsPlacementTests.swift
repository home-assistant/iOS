@testable import HADashboardUIKit
import Testing

/// Which elements of a `picture-elements` card are drawn, and where.
@MainActor
struct PictureElementsPlacementTests {
    private func card(_ yaml: String) -> HADashboardPictureElementsCard? {
        guard case let .pictureElements(card) = DashboardPreviewFixtures.card(yaml: yaml).content else {
            return nil
        }
        return card
    }

    @Test func aConditionalElementShowsItsElementsInItsPlaceWhileItsConditionsHold() {
        let elements = card("""
        type: picture-elements
        image: /local/plan.png
        elements:
          - type: icon
            icon: mdi:fan
          - type: conditional
            conditions:
              - condition: state
                entity: light.ceiling
                state: "on"
            elements:
              - type: state-icon
                entity: light.ceiling
          - type: conditional
            conditions:
              - condition: state
                entity: light.ceiling
                state: "off"
            elements:
              - type: state-label
                entity: light.ceiling
        """)?.elements ?? []
        let context = DashboardPreviewFixtures.context.conditionContext(viewColumns: 1)
        let visible = elements.visible(in: context)
        #expect(visible.map(\.type) == ["icon", "state-icon"])
    }

    @Test func anElementIsPlacedByItsStyle() {
        let element = card("""
        type: picture-elements
        image: /local/plan.png
        elements:
          - type: icon
            icon: mdi:fan
            style: {top: 12px, left: 12px, transform: none, color: var(--primary-color)}
        """)?.elements.first
        let placement = DashboardPictureElementsCardView.placement(PictureElementStyle(element?.style ?? [:]))
        #expect(placement == HAPictureElementPlacement(left: .points(12), top: .points(12), anchor: .topLeading))
        #expect(DashboardPictureElementView.color(css: element?.style["color"]) != nil)
    }
}
