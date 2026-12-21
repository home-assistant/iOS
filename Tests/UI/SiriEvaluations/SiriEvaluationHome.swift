#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum SiriEvaluationHome {
    static let serverName = "Siri Evaluations"

    static let kitchen = SiriEvaluationLanguage.say("Kitchen", "Cozinha")
    static let kitchenLights = SiriEvaluationLanguage.say("Kitchen Lights", "Luzes da Cozinha")
    static let bedLight = SiriEvaluationLanguage.say("Bed Light", "Luz da Cama")
    static let livingRoomThermostat = SiriEvaluationLanguage.say("Living Room Thermostat", "Termostato da Sala")
    static let livingRoomBlinds = SiriEvaluationLanguage.say("Living Room Blinds", "Persianas da Sala")
    static let garageDoor = SiriEvaluationLanguage.say("Garage Door", "Porta da Garagem")
    static let shoppingList = SiriEvaluationLanguage.say("Shopping List", "Lista de Compras")
    static let movieNight = SiriEvaluationLanguage.say("Movie Night", "Noite de Cinema")
    static let goodNight = SiriEvaluationLanguage.say("Good Night", "Boa Noite")
    static let vacationMode = SiriEvaluationLanguage.say("Vacation Mode", "Modo Férias")
    static let sideDoor = SiriEvaluationLanguage.say("Side Door", "Porta Lateral")
    static let familyCalendar = SiriEvaluationLanguage.say("Family", "Família")
    static let camera = SiriEvaluationLanguage.say("Demo camera", "Demo camera")
    static let energyPage = SiriEvaluationLanguage.say("Energy", "Energia")

    static func requireOnlyEvaluationServer() async throws {
        let configured = try await SiriEvaluationApp.server.suggestedEntities()
        guard configured.count == 1 else {
            throw SiriEvaluationServerMismatch(expected: serverName, found: ["\(configured.count) servers"])
        }
        let offered = try await SiriEvaluationApp.controllableEntity.suggestedEntities()
        let servers = try Set(offered.map { entity -> String in try entity.serverName })
        guard servers == [serverName] else {
            throw SiriEvaluationServerMismatch(expected: serverName, found: servers.sorted())
        }
    }
}
#endif
