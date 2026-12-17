import Foundation

/// What the sun's details list first: whichever of its rising and its setting comes next, as the
/// frontend's `more-info-sun` orders them.
public enum SunRules {
    /// The sun's two daily moments.
    public enum Moment: String, CaseIterable, Sendable {
        case rising
        case setting

        /// The attribute of the sun's state that holds when the moment is next.
        public var attribute: String {
            switch self {
            case .rising: "next_rising"
            case .setting: "next_setting"
            }
        }
    }

    /// The two moments, the sooner first, each with when it is. A moment the state does not
    /// tell is left out.
    public static func moments(attributes: [String: Any]) -> [(moment: Moment, date: Date)] {
        Moment.allCases.compactMap { moment in
            (attributes[moment.attribute] as? String).flatMap(WeatherPresentation.date(from:)).map { (moment, $0) }
        }
        .sorted { $0.date < $1.date }
    }
}
