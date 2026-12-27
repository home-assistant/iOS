import SwiftUI

extension View {
    /// Loads the asynchronous images below it through ``OfflineURLProtocol``: from iOS 27 they
    /// use a session of their own.
    @ViewBuilder
    func offlineImages() -> some View {
        if #available(iOS 27.0, *) {
            asyncImageURLSession(OfflineURLProtocol.session)
        } else {
            self
        }
    }
}
