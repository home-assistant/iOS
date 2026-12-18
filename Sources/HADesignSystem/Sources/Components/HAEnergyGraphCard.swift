#if !os(watchOS)
import SwiftUI

/// The frame every energy graph card shares: the title on the left of the header with figures or
/// a control on the right, the chart under it with 16pt around (none above it under a header),
/// and, when there is nothing to show, the "no data" sentence laid over the chart — centred,
/// inset by a fifth of the chart and 32pt from its leading edge, as the frontend's `.no-data`.
///
/// The SwiftUI counterpart of the card shell of `hui-energy-usage-graph-card` and its siblings
/// (solar, gas, water, devices).
public struct HAEnergyGraphCard<Accessory: View, Content: View>: View {
    private let title: String?
    private let noDataText: String?
    private let accessory: Accessory
    private let content: Content

    /// - Parameters:
    ///   - noDataText: "There is no data for this period." or the longer sentence for today; laid
    ///     over the content when set.
    ///   - accessory: The header's trailing side: ``HAEnergyGraphChip``s, or a button.
    ///   - content: The chart, and the legend under it.
    public init(
        title: String?,
        noDataText: String? = nil,
        @ViewBuilder accessory: () -> Accessory,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.noDataText = noDataText
        self.accessory = accessory()
        self.content = content()
    }

    public var body: some View {
        HACard {
            VStack(alignment: .leading, spacing: .zero) {
                if title != nil || !(accessory is EmptyView) {
                    HStack(alignment: .center, spacing: DesignSystem.Spaces.one) {
                        Text(title ?? "")
                            .font(DesignSystem.Font.title2)
                            .foregroundStyle(Color(uiColor: .label))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        accessory
                    }
                    .padding(.horizontal, DesignSystem.Spaces.two)
                    .padding(.top, DesignSystem.Spaces.oneAndHalf)
                    // The frontend's header has no bottom padding, but its chart starts 15px down
                    // and writes the unit there; the charts here write it above themselves.
                    .padding(.bottom, DesignSystem.Spaces.two)
                }
                content
                    .padding(.horizontal, DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.two)
                    .padding(.top, title == nil ? DesignSystem.Spaces.two : 0)
                    .overlay {
                        if let noDataText {
                            GeometryReader { proxy in
                                Text(noDataText)
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color(uiColor: .label))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, proxy.size.width * 0.2)
                                    .padding(.vertical, proxy.size.height * 0.2)
                                    .frame(width: max(proxy.size.width - 32, 0), height: proxy.size.height)
                                    .offset(x: 32)
                            }
                        }
                    }
            }
        }
    }
}

public extension HAEnergyGraphCard where Accessory == EmptyView {
    /// A card with nothing on the right of its header.
    init(title: String?, noDataText: String? = nil, @ViewBuilder content: () -> Content) {
        self.init(title: title, noDataText: noDataText, accessory: { EmptyView() }, content: content)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAEnergyGraphCard(title: "Electricity") {
            HAEnergyGraphChip("2.82 kWh", tooltip: "Total consumed 2.82 kWh")
        } content: {
            Color.haPrimary.opacity(0.2).frame(height: 160)
        }
        HAEnergyGraphCard(title: "Solar production", noDataText: "There is no data for this period.") {
            Color.clear.frame(height: 160).border(Color.haDivider)
        }
    }
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

extension HAEnergyGraphCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-usage-graph-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
