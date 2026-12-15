#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum AppToolScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Language = SiriEvaluationLanguage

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
