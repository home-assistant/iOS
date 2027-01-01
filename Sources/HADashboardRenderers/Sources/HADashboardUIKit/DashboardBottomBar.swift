import SwiftUI

/// Controls kept at the foot of a dashboard screen as a bar of it (`safeAreaBar`): the content
/// scrolls under them and fades out under the system's soft edge, as it does under the system's
/// bars, rather than stopping at a hard edge above them.
public struct DashboardBottomBar<Bar: View>: ViewModifier {
    @ViewBuilder let bar: () -> Bar

    public init(@ViewBuilder bar: @escaping () -> Bar) {
        self.bar = bar
    }

    public func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.safeAreaBar(edge: .bottom, spacing: .zero, content: bar)
        } else {
            content.safeAreaInset(edge: .bottom, spacing: .zero, content: bar)
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            Color.blue.opacity(0.3).frame(height: 2000)
        }
        .modifier(DashboardBottomBar {
            Button("Update") {}
                .buttonStyle(.borderedProminent)
                .padding()
        })
    }
}
