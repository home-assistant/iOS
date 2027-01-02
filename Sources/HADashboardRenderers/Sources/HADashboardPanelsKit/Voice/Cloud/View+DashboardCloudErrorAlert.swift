import SwiftUI

extension View {
    /// Says what the server answered to a change it refused, where the frontend shows a toast or
    /// an alert, until it is acknowledged.
    func dashboardCloudErrorAlert(_ message: Binding<String?>, title: String, ok: String) -> some View {
        alert(
            title,
            isPresented: Binding(
                get: { message.wrappedValue != nil },
                set: { isPresented in
                    if !isPresented {
                        message.wrappedValue = nil
                    }
                }
            )
        ) {
            Button(ok, role: .cancel) {}
        } message: {
            Text(message.wrappedValue ?? "")
        }
    }
}
