#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum EntityControlScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), turn on the kitchen lights.",
                "No \(App.spokenName), ligue as luzes da cozinha."
            )) {
                Calls {
                    App.turnOnOff.expect(
                        action: Matchers.on,
                        entity: App.controllableEntity
                    )
                }
                SiriResponse(.contains(Home.kitchen, caseSensitive: false))
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), turn off the bed light.",
                "No \(App.spokenName), desligue a luz da cama."
            )) {
                Calls {
                    App.turnOnOff.expect(
                        action: Matchers.off,
                        entity: App.controllableEntity
                    )
                }
                SiriResponse(.contains(Home.bedLight, caseSensitive: false))
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), set the bed light to 40 percent brightness.",
                "No \(App.spokenName), ajuste a luz da cama para 40 por cento de brilho."
            )) {
                Calls {
                    App.setBrightness.expect(
                        light: App.dimmableLight,
                        brightness: Matchers.whole(40)
                    )
                }
                SiriResponse(.contains(Home.bedLight, caseSensitive: false))
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), set the living room thermostat to 21 degrees.",
                "No \(App.spokenName), ajuste o termostato da sala para 21 graus."
            )) {
                Calls {
                    App.setTemperature.expect(
                        entity: App.thermostat,
                        temperature: Matchers.degrees(21)
                    )
                }
                SiriResponse(.contains(Home.livingRoomThermostat, caseSensitive: false))
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), open the garage door.",
                "No \(App.spokenName), abra a porta da garagem."
            )) {
                Calls {
                    App.openClose.expect(
                        action: Matchers.open,
                        entity: App.openableEntity
                    )
                }
                SiriResponse(.contains(Home.garageDoor, caseSensitive: false))
                Calls(.disallowed) {
                    App.showEntityDetails
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), close the living room blinds.",
                "No \(App.spokenName), feche as persianas da sala."
            )) {
                Calls {
                    App.openClose.expect(
                        action: Matchers.close,
                        entity: App.openableEntity
                    )
                }
                SiriResponse(.contains(Home.livingRoomBlinds, caseSensitive: false))
            }
        }
    }
}
#endif
