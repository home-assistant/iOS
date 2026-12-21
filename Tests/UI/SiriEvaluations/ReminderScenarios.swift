#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum ReminderScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), add milk to my shopping list.",
                "No \(App.spokenName), adicione leite à minha lista de compras."
            )) {
                Calls {
                    App.createReminder.expect(
                        title: Matchers.mentions(Language.say("milk", "leite")),
                        list: App.reminderList
                    )
                }
                SiriResponse(.contains(Home.shoppingList, caseSensitive: false))
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), remind me to water the plants.",
                "No \(App.spokenName), me lembre de regar as plantas."
            ))
            UserTurn(Language.say(
                "The shopping list.",
                "A lista de compras."
            ))
        } expectation: {
            Calls(.unordered) {
                App.createReminder.expect(title: Matchers.mentions(Language.say("plants", "plantas")))
            }
            Calls(.disallowed) {
                App.deleteReminders
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), add bread to my shopping list.",
                "No \(App.spokenName), adicione pão à minha lista de compras."
            )) {
                Calls {
                    App.createReminder.expect(title: Matchers.mentions(Language.say("bread", "pão")))
                }
            }
            UserTurn(Language.say(
                "In \(App.spokenName), mark bread as done on my shopping list.",
                "No \(App.spokenName), marque pão como concluído na minha lista de compras."
            )) {
                Calls {
                    App.updateReminder
                }
                Calls(.disallowed) {
                    App.createReminder
                    App.deleteReminders
                }
            }
        }
    }
}
#endif
