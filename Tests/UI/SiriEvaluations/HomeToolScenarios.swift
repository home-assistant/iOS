#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum HomeToolScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to get a snapshot from the \(Home.camera) camera.",
                "Use o \(App.spokenName) para tirar uma foto da câmera \(Home.camera)."
            )) {
                Calls {
                    App.cameraSnapshot.expect(camera: App.camera)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to list the items on the \(Home.shoppingList).",
                "Use o \(App.spokenName) para listar os itens da \(Home.shoppingList)."
            )) {
                Calls {
                    App.getReminders.expect(list: App.reminderList)
                }
                Calls(.disallowed) {
                    App.createReminder
                    App.deleteReminders
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to show the details of the \(Home.livingRoomThermostat).",
                "Use o \(App.spokenName) para mostrar os detalhes do \(Home.livingRoomThermostat)."
            )) {
                Calls {
                    App.showEntityDetails.expect(target: App.indexedEntity)
                }
                Calls(.disallowed) {
                    App.setTemperature
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to activate the \(Home.movieNight) scene.",
                "Use o \(App.spokenName) para ativar a cena \(Home.movieNight)."
            )) {
                Calls {
                    App.activateScene.expect(scene: App.scene)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to run the \(Home.goodNight) script.",
                "Use o \(App.spokenName) para rodar o script \(Home.goodNight)."
            )) {
                Calls {
                    App.runScript.expect(script: App.script)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to trigger the \(Home.vacationMode) automation.",
                "Use o \(App.spokenName) para disparar a automação \(Home.vacationMode)."
            )) {
                Calls {
                    App.triggerAutomation.expect(automation: App.automation)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to lock the \(Home.sideDoor).",
                "Use o \(App.spokenName) para trancar a \(Home.sideDoor)."
            )) {
                Calls {
                    App.lock.expect(entity: App.lockEntity)
                }
                Calls(.disallowed) {
                    App.openClose
                }
            }
        }
    }
}
#endif
