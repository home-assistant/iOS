import HADashboardUIKit
import SwiftUI

/// Something an editor draws between two of its form's fields, bound to the form's values: what
/// the frontend's dialog has there that is no field of a form, as a picture is.
struct RegistriesFormInset {
    /// The name of the field it is drawn under.
    let after: String
    /// Given the form's values, and whether it is busy with something the form has to wait for.
    let content: (Binding<[String: HADashboardValue]>, Binding<Bool>) -> AnyView
}
