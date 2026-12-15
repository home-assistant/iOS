#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum AppToolScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to update my sensors.",
                "Use o \(App.spokenName) para atualizar os meus sensores."
            )) {
                Calls {
                    App.updateSensors
                }
            }
        }
        for request in [
            Language.say(
                "Open the \(App.spokenName) settings.",
                "Abra as configurações do \(App.spokenName)."
            ),
            Language.say(
                "Use \(App.spokenName) to open its settings.",
                "Use o \(App.spokenName) para abrir as configurações."
            ),
        ] {
            SiriScenario {
                UserTurn(request) {
                    Calls {
                        App.openAppSettings
                    }
                }
            }
        }
        for request in [
            Language.say(
                "Use \(App.spokenName) to reload my widgets.",
                "Use o \(App.spokenName) para recarregar os meus widgets."
            ),
            Language.say(
                "Use \(App.spokenName) to refresh its widgets.",
                "Use o \(App.spokenName) para atualizar os widgets."
            ),
        ] {
            SiriScenario {
                UserTurn(request) {
                    Calls {
                        App.reloadWidgets
                    }
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to open the \(Home.energyPage) page.",
                "Use o \(App.spokenName) para abrir a página \(Home.energyPage)."
            )) {
                Calls {
                    App.openPage.expect(page: App.page)
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to add the \(Home.bedLight) to the Apple Watch.",
                "Use o \(App.spokenName) para adicionar a \(Home.bedLight) ao Apple Watch."
            )) {
                Calls {
                    App.addEntityTo.expect(
                        entity: App.indexedEntity,
                        destination: Matchers.enumCase("appleWatch")
                    )
                }
                Calls(.disallowed) {
                    App.turnOnOff
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "Use \(App.spokenName) to ask Assist how many lights are on.",
                "Use o \(App.spokenName) para perguntar ao Assist quantas luzes estão ligadas."
            )) {
                Calls {
                    App.assistPrompt.expect(prompt: .notNil)
                }
                Calls(.disallowed) {
                    App.turnOnOff
                }
            }
        }
    }
}
#endif
