import Foundation

/// The languages that put a space between a number and the percent sign, from the frontend's
/// `blankBeforePercent` (`src/common/translations/blank_before_percent.ts`).
public enum BlankBeforePercentLanguage: String, CaseIterable, Hashable, Sendable {
    case czech = "cs"
    case german = "de"
    case finnish = "fi"
    case french = "fr"
    case slovak = "sk"
    case swedish = "sv"
}
