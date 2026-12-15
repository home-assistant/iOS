#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum ShortcutPhraseScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        for appName in [App.spokenName] + App.alternativeNames {
            SiriScenario {
                UserTurn(Language.say(
                    "What is the state of \(Home.livingRoomBlinds) in \(appName)",
                    "Qual é o estado de \(Home.livingRoomBlinds) no \(appName)"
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
        }
        SiriScenario {
            UserTurn(Language.say(
                "Is \(Home.kitchenLights) on in \(App.spokenName)",
                "\(Home.kitchenLights) está ligado no \(App.spokenName)"
            )) {
                Calls {
                    App.getEntityState.expect(entity: App.readableEntity)
                }
                SiriResponse(.contains(Home.kitchenLights, caseSensitive: false))
                Calls(.disallowed) {
                    App.turnOnOff
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Show \(Home.garageDoor) in \(App.spokenName)",
                "Mostrar \(Home.garageDoor) no \(App.spokenName)"
            )) {
                Calls {
                    App.showEntityDetails.expect(target: App.indexedEntity)
                }
                Calls(.disallowed) {
                    App.openClose
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "\(App.spokenName) show \(Home.kitchenLights)",
                "\(App.spokenName) mostrar \(Home.kitchenLights)"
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
