import Foundation

/// What an editor's delete button asks before it deletes, as the frontend's confirmation dialog
/// does, and what it then does.
struct RegistriesDeletion {
    /// The button's own words ("Delete").
    let button: String
    /// The question's title ("Delete Kitchen?").
    let title: String
    /// What deleting does, under the title.
    var text: String?
    /// The words of the button that goes ahead.
    let confirm: String
    /// Deletes, and says what went wrong: `nil` once done.
    let run: () async -> String?
}
