import HAIconic
import SwiftUI

/// The size and colour controls, opened from the toolbar of either tab.
struct IconStyleView: View {
    @Binding var style: IconStyle
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        Image(uiImage: MaterialDesignIcons.homeAssistantIcon.image(
                            ofSize: style.size,
                            color: style.uiColor
                        ))
                        .accessibilityLabel("Preview of the icon style")
                        Spacer()
                    }
                    .frame(height: IconStyle.sizes.upperBound + 16)
                }
                Section {
                    LabeledContent("Size", value: "\(Int(style.side)) pt")
                    Slider(value: $style.side, in: IconStyle.sizes, step: 1) {
                        Text("Size")
                    }
                    ColorPicker("Colour", selection: $style.color)
                    Button("Reset") {
                        style = IconStyle()
                    }
                    .disabled(style == IconStyle())
                } footer: {
                    Text("Icons are drawn by IconDrawable.image(ofSize:color:), which caches each size and colour.")
                }
            }
            .navigationTitle("Icon style")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    MaterialDesignIcons.register()
    return IconStyleView(style: .constant(IconStyle()))
}
