#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum PhrasingVariationScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "\(App.spokenName), kitchen lights on.",
                "\(App.spokenName), luzes da cozinha ligadas."
            )) {
                Calls {
                    App.turnOnOff.expect(action: Matchers.on, entity: App.controllableEntity)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "It's too dark in the kitchen, use \(App.spokenName) to fix that.",
                "Está muito escuro na cozinha, use o \(App.spokenName) para resolver isso."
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
                "Ask \(App.spokenName) to kill the bed light.",
                "Peça ao \(App.spokenName) para apagar a luz da cama."
            )) {
                Calls {
                    App.turnOnOff.expect(action: Matchers.off, entity: App.controllableEntity)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to dim the bed light to about a quarter.",
                "Use o \(App.spokenName) para baixar a luz da cama para mais ou menos um quarto do brilho."
            )) {
                Calls {
                    App.setBrightness.expect(light: App.dimmableLight, brightness: Matchers.whole(25))
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to warm the living room up to 22.",
                "Use o \(App.spokenName) para aquecer a sala até 22."
            )) {
                Calls {
                    App.setTemperature.expect(entity: App.thermostat, temperature: Matchers.degrees(22))
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Did I leave the garage open? Check \(App.spokenName).",
                "Deixei a garagem aberta? Confira no \(App.spokenName)."
            )) {
                Calls {
                    App.getEntityState.expect(entity: App.readableEntity)
                }
                Calls(.disallowed) {
                    App.openClose
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Shut the garage with \(App.spokenName).",
                "Feche a garagem com o \(App.spokenName)."
            )) {
                Calls {
                    App.openClose.expect(action: Matchers.close, entity: App.openableEntity)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), turn on the lights.",
                "No \(App.spokenName), ligue as luzes."
            ))
            UserTurn(Language.say(
                "The kitchen ones.",
                "As da cozinha."
            ))
        } expectation: {
            Calls(.unordered) {
                App.turnOnOff.expect(
                    action: Matchers.on,
                    entity: App.controllableEntity
                )
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Put eggs on the \(App.spokenName) shopping list.",
                "Coloque ovos na lista de compras do \(App.spokenName)."
            )) {
                Calls {
                    App.createReminder.expect(title: Matchers.mentions(Language.say("eggs", "ovos")))
                }
            }
        }
    }
}
#endif
