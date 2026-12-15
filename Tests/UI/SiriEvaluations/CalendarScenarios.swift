#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum CalendarScenarios {
    private typealias App = SiriEvaluationApp
    private typealias Home = SiriEvaluationHome
    private typealias Language = SiriEvaluationLanguage
    private typealias Matchers = SiriEvaluationMatchers

    static let dataset = SiriScenarioLoader {
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), add a dentist appointment to the family calendar tomorrow at 3 PM.",
                "No \(App.spokenName), adicione uma consulta no dentista ao calendário da família amanhã às 15h."
            )) {
                Calls {
                    App.createEvent.expect(
                        title: Matchers.mentions(Language.say("dentist", "dentista")),
                        calendar: App.calendar
                    )
                }
                SiriResponse(.contains(Home.familyCalendar, caseSensitive: false))
                Calls(.disallowed) {
                    App.deleteEvent
                    App.createReminder
                }
            }
        }
        SiriScenario {
            UserTurn(Language.say(
                "In \(App.spokenName), schedule a school play on Friday from 6 to 8 PM.",
                "No \(App.spokenName), agende uma peça da escola na sexta-feira das 18h às 20h."
            ))
            UserTurn(Language.say(
                "The family calendar.",
                "O calendário da família."
            ))
        } expectation: {
            Calls(.unordered) {
                App.createEvent.expect(title: Matchers.mentions(Language.say("school play", "peça")))
            }
            Calls(.disallowed) {
                App.deleteEvent
            }
        }
    }
}
#endif
