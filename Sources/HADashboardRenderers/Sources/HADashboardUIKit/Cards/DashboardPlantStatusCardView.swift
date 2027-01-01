import SwiftUI

/// A plant status card: the plant's picture and name over its readings (moisture, temperature,
/// light, conductivity, battery), each a problem in its colour when the plant says so. The app's
/// side of the frontend's `hui-plant-status-card`. A tap opens the plant's details.
struct DashboardPlantStatusCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let card: HADashboardPlantStatusCard
    @State private var picture: UIImage?

    init(card: HADashboardPlantStatusCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        if let plant = entity.entity {
            let presenter = context.presenter
            let picturePath = plant.attributes.dictionary["entity_picture"] as? String
            HAPlantStatusCard(
                name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: plant)
                    ?? presenter.name(entityId: card.entity, entity: plant),
                picture: picture.map(Image.init(uiImage:)),
                attributes: PlantStatusReading.readings(of: plant).map { reading in
                    // The sensor's own state where the plant names it, as the frontend writes it.
                    let sensor = reading.sensorEntityId.flatMap(context.states.entity)
                    return HAPlantAttribute(
                        id: reading.attribute.rawValue,
                        icon: reading.attribute == .battery
                            ? BatteryLevel.icon(level: reading.value)
                            : reading.attribute.icon,
                        value: sensor.map(presenter.stateText) ?? reading.value,
                        unit: sensor == nil ? reading.unit : nil,
                        isProblem: reading.isProblem
                    )
                }
            ) {
                context.run(.moreInfo(entityId: card.entity))
            }
            .task(id: picturePath) {
                guard let picturePath else {
                    picture = nil
                    return
                }
                picture = await context.loadImageData(.serverPath(picturePath)).flatMap(UIImage.init(data:))
            }
        } else {
            HAMessageCard(header: card.entity, message: context.strings.entityNotFound)
        }
    }
}

#Preview {
    if let card = HADashboardPlantStatusCard(value: ["entity": "plant.basil"]) {
        DashboardPlantStatusCardView(
            card: card,
            entity: DashboardPreviewFixtures.context.states.observable(for: "plant.basil")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
