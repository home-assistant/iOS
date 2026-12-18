import SwiftUI

/// Controls kept at an edge of a native home screen (a toolbar under the title, the date at the
/// foot) as a bar of the screen: the content scrolls under them and fades out under a soft blur,
/// as it does under the system's bars, rather than stopping at a hard edge above or below them.
struct NativeHomeScreenBar<BarContent: View>: ViewModifier {
    let edge: VerticalEdge
    @ViewBuilder let barContent: () -> BarContent

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.safeAreaBar(edge: edge, spacing: .zero, content: barContent)
        } else {
            content.safeAreaInset(edge: edge, spacing: .zero, content: barContent)
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            Color.blue.frame(height: 2000)
        }
        .modifier(NativeHomeScreenBar(edge: .top) {
            Text(verbatim: "Toolbar")
                .padding()
        })
        .navigationTitle("History")
        .nativeHomeBarStyle()
    }
}
