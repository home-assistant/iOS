#if !os(watchOS)
import SwiftUI

/// Text shown over a figure when it is tapped: the frontend's `ha-tooltip` with
/// `trigger="hover focus click"`, which the energy cards put on their chips, equations, bars and
/// info icons. A touch screen has no hover, so a tap opens it and a tap anywhere else closes it.
///
/// Nothing is attached when the text is `nil`, so a caller can pass an optional straight through.
public struct HAEnergyTooltip: ViewModifier {
    private let text: String?
    @State private var isPresented = false

    public init(text: String?) {
        self.text = text
    }

    public func body(content: Content) -> some View {
        if let text {
            content
                .contentShape(Rectangle())
                .onTapGesture { isPresented = true }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(Text(text))
                .popover(isPresented: $isPresented) {
                    Text(text)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .label))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 280, alignment: .leading)
                        .padding(DesignSystem.Spaces.oneAndHalf)
                        .modify { view in
                            if #available(iOS 16.4, *) {
                                // A bubble beside the figure, as on the web, rather than a sheet.
                                view.presentationCompactAdaptation(.popover)
                            } else {
                                view
                            }
                        }
                }
        } else {
            content
        }
    }
}

public extension View {
    /// Shows `text` in a bubble when the view is tapped. See ``HAEnergyTooltip``.
    func haEnergyTooltip(_ text: String?) -> some View {
        modifier(HAEnergyTooltip(text: text))
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        Text("2.7 kWh")
            .foregroundStyle(FrontendColors.energyGridConsumptionColor.color)
            .haEnergyTooltip("Total energy imported: 2.7 kWh")
        Text("No tooltip")
            .haEnergyTooltip(nil)
    }
    .padding()
}

extension HAEnergyTooltip: FrontendComponent {
    public static var frontendComponentName: String { "ha-tooltip" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
