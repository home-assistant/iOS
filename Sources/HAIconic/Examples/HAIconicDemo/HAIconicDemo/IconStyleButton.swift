import HAIconic
import SwiftUI

/// The toolbar button that opens the size and colour controls.
struct IconStyleButton: View {
    @Binding var style: IconStyle
    @State private var isPresented = false

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Image(uiImage: MaterialDesignIcons.paletteIcon.image(ofSize: CGSize(width: 24, height: 24), color: nil)
                .withRenderingMode(.alwaysTemplate))
        }
        .accessibilityLabel("Icon size and colour")
        .sheet(isPresented: $isPresented) {
            IconStyleView(style: $style)
                .presentationDetents([.medium, .large])
        }
    }
}

#Preview {
    MaterialDesignIcons.register()
    return NavigationStack {
        Text("Icons")
            .toolbar {
                IconStyleButton(style: .constant(IconStyle()))
            }
    }
}
