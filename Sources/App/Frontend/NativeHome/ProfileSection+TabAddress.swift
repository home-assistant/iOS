import Foundation
import Shared

extension ProfileSection {
    /// The address the profile's page reads for one of the frontend's (`/profile/preferences`,
    /// `/profile/security`): the tab of the page that holds what the frontend shows there. An
    /// address that is not the profile's comes back as it is.
    static func tabAddress(for address: String?) -> String? {
        address.flatMap(ProfileSection.init(address:))?.tab.address ?? address
    }
}
