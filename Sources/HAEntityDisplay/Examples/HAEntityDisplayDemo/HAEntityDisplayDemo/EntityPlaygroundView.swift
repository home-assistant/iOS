import Foundation
import HAEntityDisplay
import SwiftUI

/// Type an entity's id, state and attributes, or start from a fixture, pick the user's language and
/// formats, and see how the frontend would write it: the state, what a tile says, the state's parts
/// and every attribute.
struct EntityPlaygroundView: View {
    @State private var entityId = "sensor.outside_temperature"
    @State private var state = "15.6"
    @State private var attributesJSON = #"{"unit_of_measurement": "°C", "device_class": "temperature"}"#
    @State private var language = DemoLanguage.english
    @State private var numberFormat = FrontendNumberFormat.language
    @State private var timeFormat = FrontendTimeFormat.language
    @State private var dateFormat = FrontendDateFormat.language

    var body: some View {
        let attributes = (try? JSONSerialization.jsonObject(with: Data(attributesJSON.utf8))) as? [String: Any]
        let entity = DisplayEntity(entityId: entityId, state: state, attributes: attributes ?? [:])
        let formatter = EntityDisplayFormatter(
            locale: FrontendLocale(
                language: language.rawValue,
                numberFormat: numberFormat,
                timeFormat: timeFormat,
                dateFormat: dateFormat
            ),
            config: ServerConfiguration(
                timeZone: "Europe/Amsterdam",
                unitSystem: ServerUnitSystem(units: ["temperature": "°C", "length": "km", "wind_speed": "km/h"])
            ),
            localization: FrontendLocalization(backend: { DemoEntities.translations[$0] }),
            entities: { DemoEntities.registry[$0] }
        )
        NavigationStack {
            Form {
                Section {
                    Menu("Start from a fixture") {
                        ForEach(DemoEntities.all) { fixture in
                            Button(fixture.entityId) {
                                entityId = fixture.entityId
                                state = fixture.state
                                attributesJSON = fixture.attributesJSON
                            }
                        }
                    }
                    TextField("Entity id", text: $entityId)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.body.monospaced())
                    TextField("State", text: $state)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.body.monospaced())
                    TextField("Attributes (JSON)", text: $attributesJSON, axis: .vertical)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.footnote.monospaced())
                } header: {
                    Text("Entity")
                } footer: {
                    if attributes == nil {
                        Text("The attributes are not a JSON object, so none are used.")
                            .foregroundStyle(.red)
                    }
                }
                Section {
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        VStack(alignment: .leading, spacing: 8) {
                            LabeledContent("State", value: formatter.stateDisplay(entity))
                            LabeledContent("Tile", value: formatter.stateContentText(entity))
                        }
                    }
                    LabeledContent("Parts") {
                        Text(formatter.stateParts(entity).map { "\($0.type.rawValue): \"\($0.value)\"" }
                            .joined(separator: "\n"))
                            .font(.caption.monospaced())
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text("Reads as")
                }
                if let attributes, !attributes.isEmpty {
                    Section {
                        ForEach(attributes.keys.sorted(), id: \.self) { attribute in
                            LabeledContent(
                                formatter.attributeNameDisplay(entity, attribute: attribute),
                                value: formatter.attributeValueDisplay(entity, attribute: attribute)
                            )
                        }
                    } header: {
                        Text("Attributes")
                    }
                }
                Section {
                    Picker("Language", selection: $language) {
                        ForEach(DemoLanguage.allCases) { language in
                            Text(language.rawValue).tag(language)
                        }
                    }
                    Picker("Numbers", selection: $numberFormat) {
                        ForEach(FrontendNumberFormat.allCases.filter { $0 != .unknown }, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    Picker("Times", selection: $timeFormat) {
                        ForEach(FrontendTimeFormat.allCases.filter { $0 != .unknown }, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    Picker("Dates", selection: $dateFormat) {
                        ForEach(FrontendDateFormat.allCases.filter { $0 != .unknown }, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                } header: {
                    Text("The user's profile")
                } footer: {
                    Text(
                        "The server is in Europe/Amsterdam and metric. No server is needed: the translations are built in."
                    )
                }
            }
            .navigationTitle("Entity display")
        }
    }
}

#Preview {
    EntityPlaygroundView()
}
