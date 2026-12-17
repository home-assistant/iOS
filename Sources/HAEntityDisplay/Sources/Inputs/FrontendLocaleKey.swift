import Foundation

/// The keys of the `language` data the server keeps for a user (`frontend/get_user_data`), the
/// fields of the frontend's `FrontendLocaleData`.
public enum FrontendLocaleKey: String, CaseIterable, Hashable, Sendable {
    case language
    case numberFormat = "number_format"
    case timeFormat = "time_format"
    case dateFormat = "date_format"
    case timeZone = "time_zone"
    case firstWeekday = "first_weekday"
}
