#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum EntityStateScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), is the garage door open?",
                "No \(App.spokenName), a porta da garagem está aberta?"
            )) {
                Calls {
                    App.getEntityState.expect(entity: App.readableEntity)
                }
                SiriResponse(.contains(Home.garageDoor, caseSensitive: false))
                Calls(.disallowed) {
                    App.openClose
                    App.turnOnOff
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), are the kitchen lights on?",
                "No \(App.spokenName), as luzes da cozinha estão ligadas?"
            )) {
                Calls {
                    App.getEntityState.expect(entity: App.readableEntity)
                }
                SiriResponse(.contains(Home.kitchen, caseSensitive: false))
                Calls(.disallowed) {
                    App.turnOnOff
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), what is the state of the living room blinds?",
                "No \(App.spokenName), qual é o estado das persianas da sala?"
            )) {
                Calls {
                    App.getEntityState.expect(entity: App.readableEntity)
                }
                SiriResponse(.contains(Home.livingRoomBlinds, caseSensitive: false))
                Calls(.disallowed) {
                    App.openClose
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), show the kitchen lights.",
                "No \(App.spokenName), mostre as luzes da cozinha."
            )) {
                Calls {
                    App.showEntityDetails.expect(target: App.indexedEntity)
                }
                Calls(.disallowed) {
                    App.turnOnOff
                }
            }
        }
    }
}
#endif
