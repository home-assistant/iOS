import SwiftUI

/// The spinner the camera screen shows until a picture is there, in the system's own colour rather
/// than the app's tint.
struct WatchCameraLoadingView: View {
    var body: some View {
        ProgressView()
            .progressViewStyle(.circular)
            .tint(nil)
    }
}

#Preview {
    WatchCameraLoadingView()
}
