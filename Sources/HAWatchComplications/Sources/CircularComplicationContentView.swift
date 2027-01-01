#if !os(macOS)
import SwiftUI
import UIKit
import WidgetKit

/// The circular complication's on-face content: a gauge around the center content (icon / value /
/// name) when a value exists — an open arc (optionally with min/max labels) or a full capacity ring —
/// otherwise just the center content.
///
/// This is the single source of truth shared by the real watch complication (`CircularComplicationView`)
/// and the in-app editor preview (`CircularComplicationPreview`). Neither should re-implement this
/// layout — they only build a `CircularComplicationRenderModel`.
@available(iOS 16.0, watchOS 10.0, *)
public struct CircularComplicationContentView: View {
    /// Layout metrics mirrored from the watch's `WatchWidgetConstants`. Sized so that icon + value +
    /// name still clear the open gauge's min/max labels — the center stack has to fit above them.
    private enum Layout {
        static let iconSize: CGFloat = 10
        /// Enlarged icon when no gauge is drawn: without a ring or min/max labels the center owns the
        /// whole disc, so the content can breathe.
        static let iconSizeNoGauge: CGFloat = 16
        /// Icon size when the value moved to the gauge's bottom label: the icon owns the inner circle,
        /// so it leads at a size the 10pt shared-center glyph could never reach.
        static let iconSizeIconLed: CGFloat = 20
        /// Icon size when the icon is alone inside a gauge with no min/max labels (open arc or capacity
        /// ring): the inner circle is all its own, so it fills it.
        static let iconSizeIconOnly: CGFloat = 24
        /// Icon size when the icon is alone inside an open gauge that shows min/max labels: larger than
        /// the shared-center glyph, but still clear of the labels at the bottom corners.
        static let iconSizeIconOnlyWithMinMax: CGFloat = 16
        /// Slightly negative to counteract the value font's tall line box, which otherwise leaves too
        /// large a gap above the name.
        static let centerSpacing: CGFloat = -2
        static let logoPadding: CGFloat = 5
        /// Inset for the center content inside an open gauge ring, so it doesn't touch the ring.
        static let iconGaugePadding: CGFloat = 2
    }

    /// Font sizes and scaling mirrored from the watch's `WatchWidgetConstants.Font`.
    private enum FontMetrics {
        /// Enlarged value used when the value is the only thing shown.
        static let valueOnlySize: CGFloat = 22
        /// Value size when it shares the center with an icon and/or name, kept small so the stack
        /// clears the gauge's min/max labels.
        static let valueSize: CGFloat = 12
        /// Value size without a gauge — no ring or labels to clear, so the text scales up with the icon.
        static let valueSizeNoGauge: CGFloat = 16
        static let valueMinScale: CGFloat = 0.2
        /// Value size in the gauge's bottom label, where the ring's own width — not the center stack —
        /// is what has to be cleared.
        static let bottomValueSize: CGFloat = 11
        static let nameSize: CGFloat = 8
        static let nameSizeNoGauge: CGFloat = 10
        static let nameMinScale: CGFloat = 0.4
    }

    public let model: CircularComplicationRenderModel

    public init(model: CircularComplicationRenderModel) {
        self.model = model
    }

    public var body: some View {
        if let fraction = model.fraction {
            if model.isCapacityGauge {
                // Ring (capacity) fills the disc, so the center needs no extra padding.
                Gauge(value: fraction) {
                    center(padded: false)
                }
                .gaugeStyle(.accessoryCircularCapacity)
                .tint(model.tint)
            } else if model.isIconLedWithBottomValue {
                // Open gauge with the min/max labels hidden: that bottom slot is free, so the value
                // moves into it and the icon leads the inner circle at full size (with the name, when
                // shown, captioning it) instead of the two sharing the middle at reading-glass sizes.
                Gauge(value: fraction) {
                    bottomValue
                } currentValueLabel: {
                    iconLedCenter
                }
                .gaugeStyle(.accessoryCircular)
                .tint(model.tint)
            } else if model.minLabel != nil || model.maxLabel != nil {
                Gauge(value: fraction) {
                    EmptyView()
                } currentValueLabel: {
                    center(padded: true)
                } minimumValueLabel: {
                    Text(verbatim: model.minLabel ?? "")
                } maximumValueLabel: {
                    Text(verbatim: model.maxLabel ?? "")
                }
                .gaugeStyle(.accessoryCircular)
                .tint(model.tint)
            } else {
                Gauge(value: fraction) {
                    EmptyView()
                } currentValueLabel: {
                    center(padded: true)
                }
                .gaugeStyle(.accessoryCircular)
                .tint(model.tint)
            }
        } else {
            center(padded: false)
                .padding(Layout.logoPadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// Whether a gauge surrounds the center. Without one, the center owns the whole disc and the
    /// icon / value / name render larger.
    private var hasGauge: Bool { model.fraction != nil }

    private var valueFontSize: CGFloat {
        if model.isValueOnly { return FontMetrics.valueOnlySize }
        return hasGauge ? FontMetrics.valueSize : FontMetrics.valueSizeNoGauge
    }

    /// The value as the open gauge's bottom label, used by the icon-led layout.
    private var bottomValue: some View {
        Text(model.valueText)
            .font(.system(size: FontMetrics.bottomValueSize, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(FontMetrics.valueMinScale)
            .foregroundStyle(model.textColor ?? .primary)
    }

    /// The icon-led center: the icon at full size, captioned by the name when one is shown. The value
    /// is not here — it renders in `bottomValue`.
    private var iconLedCenter: some View {
        VStack(spacing: Layout.centerSpacing) {
            if let iconImage = model.iconImage {
                iconImage
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.iconSizeIconLed, height: Layout.iconSizeIconLed)
                    .widgetAccentable()
            }
            if model.showsName, !model.title.isEmpty {
                Text(model.title)
                    .font(.system(size: FontMetrics.nameSize))
                    .minimumScaleFactor(FontMetrics.nameMinScale)
                    .lineLimit(1)
                    .foregroundStyle(model.textColor ?? .primary)
            }
        }
        .padding(Layout.iconGaugePadding)
    }

    /// Icon size for the shared center: enlarged when the icon has the center to itself.
    private var centerIconSize: CGFloat {
        guard hasGauge else { return Layout.iconSizeNoGauge }
        guard model.isIconOnly else { return Layout.iconSize }
        // Only the open gauge draws min/max labels; the capacity ring ignores any it carries.
        let hasMinMax = !model.isCapacityGauge && (model.minLabel != nil || model.maxLabel != nil)
        return hasMinMax ? Layout.iconSizeIconOnlyWithMinMax : Layout.iconSizeIconOnly
    }

    /// Center of the complication: icon / value / name per the toggles. `padded` insets it off the
    /// surrounding open-gauge ring.
    @ViewBuilder
    private func center(padded: Bool) -> some View {
        let textColor = model.textColor ?? .primary
        let iconSize = centerIconSize
        VStack(spacing: Layout.centerSpacing) {
            if model.showsIcon, let iconImage = model.iconImage {
                iconImage
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .widgetAccentable()
            }
            if model.showsValue, !model.valueText.isEmpty {
                Text(model.valueText)
                    .font(.system(size: valueFontSize, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(FontMetrics.valueMinScale)
                    .foregroundStyle(textColor)
            }
            if model.showsName, !model.title.isEmpty {
                Text(model.title)
                    .font(.system(size: hasGauge ? FontMetrics.nameSize : FontMetrics.nameSizeNoGauge))
                    .minimumScaleFactor(FontMetrics.nameMinScale)
                    .lineLimit(1)
                    .foregroundStyle(textColor)
            }
        }
        // The value-only layout needs the full inner circle, so skip the ring inset that would
        // otherwise shrink the enlarged value text.
        .padding(padded && !model.isValueOnly ? Layout.iconGaugePadding : 0)
    }
}

#if DEBUG
@available(iOS 16.0, watchOS 10.0, *)
public extension CircularComplicationRenderModel {
    /// Sample model for previews and snapshot tests. Independently toggleable slots so callers can
    /// exercise the full layout (icon / value / name, open-or-ring gauge, min/max).
    static func sample(
        icon: Bool = true,
        value: String = "68%",
        showValue: Bool = true,
        title: String? = "Battery",
        fraction: Double? = 0.68,
        capacity: Bool = false,
        showMinMax: Bool = true,
        tint: Color = .green,
        textColor: Color? = nil
    ) -> CircularComplicationRenderModel {
        CircularComplicationRenderModel(
            iconImage: icon ? sampleBoltIcon() : nil,
            showsIcon: icon,
            valueText: value,
            showsValue: showValue,
            title: title ?? "",
            showsName: title != nil,
            fraction: fraction,
            isCapacityGauge: capacity,
            minLabel: fraction != nil && !capacity && showMinMax ? "0" : nil,
            maxLabel: fraction != nil && !capacity && showMinMax ? "100" : nil,
            tint: tint,
            textColor: textColor
        )
    }
}

/// A white template symbol for the sample icon slot. Built via `UIImage(systemName:)` rather than the
/// SwiftUI symbol initializer, to keep this lean package free of an SFSafeSymbols dependency.
private func sampleBoltIcon() -> Image {
    Image(uiImage: (UIImage(systemName: "bolt.fill") ?? UIImage()).withRenderingMode(.alwaysTemplate))
}

/// Renders on a dark rounded "watch face" so the default `.primary` text is legible, matching the
/// watch's black face.
@available(iOS 16.0, watchOS 10.0, *)
private func face(_ model: CircularComplicationRenderModel) -> some View {
    CircularComplicationContentView(model: model)
        .frame(width: 90, height: 90)
        .padding(8)
        .background(.black, in: .circle)
        .environment(\.colorScheme, .dark)
}

@available(iOS 16.0, watchOS 10.0, *)
#Preview("Open gauge") {
    face(.sample()).padding()
}

@available(iOS 16.0, watchOS 10.0, *)
#Preview("Value only") {
    face(.sample(icon: false, title: nil)).padding()
}

@available(iOS 16.0, watchOS 10.0, *)
#Preview("Capacity ring") {
    face(.sample(capacity: true)).padding()
}

@available(iOS 16.0, watchOS 10.0, *)
#Preview("No gauge") {
    face(.sample(fraction: nil)).padding()
}
#endif
#endif
