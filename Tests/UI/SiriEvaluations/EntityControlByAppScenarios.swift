#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum EntityControlByAppScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to turn on the kitchen lights.",
                "Use o \(App.spokenName) para ligar as luzes da cozinha."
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
                "Use \(App.spokenName) to turn off the bed light.",
                "Use o \(App.spokenName) para desligar a luz da cama."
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
                "Use \(App.spokenName) to set the bed light to 40 percent brightness.",
                "Use o \(App.spokenName) para ajustar a luz da cama para 40 por cento de brilho."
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
                "Use \(App.spokenName) to set the living room thermostat to 21 degrees.",
                "Use o \(App.spokenName) para ajustar o termostato da sala para 21 graus."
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
                "Use \(App.spokenName) to open the garage door.",
                "Use o \(App.spokenName) para abrir a porta da garagem."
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
                "Use \(App.spokenName) to close the living room blinds.",
                "Use o \(App.spokenName) para fechar as persianas da sala."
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
