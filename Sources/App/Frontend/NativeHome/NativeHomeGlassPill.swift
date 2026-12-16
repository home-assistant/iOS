import SwiftUI

/// A floating pill of the system's glass, for a control that sits over the content rather than in
/// a bar.
struct NativeHomeGlassPill: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .clipShape(Capsule())
                .glassEffect(.regular.interactive(), in: Capsule())
        } else {
            content
                .background(.regularMaterial, in: Capsule())
                .clipShape(Capsule())
        }
    }
}

#Preview {
    Text("Pill")
        .padding()
        .modifier(NativeHomeGlassPill())
}
