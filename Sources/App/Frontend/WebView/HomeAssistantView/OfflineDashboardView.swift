import SFSafeSymbols
import Shared
import SwiftUI

struct OfflineDashboardView: View {
    let entry: OfflineDashboard.Entry
    var preview: UIImage? = nil
    var previewEdges: Edge.Set = .all
    let retry: (() -> Void)?
    let dismiss: () -> Void
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var connecting = false
    @ScaledMetric(relativeTo: .body) private var baseSize: CGFloat = 14

    static func matches(_ image: CGSize, viewport: CGSize) -> Bool {
        guard image.width > 0, image.height > 0, viewport.width > 0, viewport.height > 0,
              (image.width > image.height) == (viewport.width > viewport.height) else { return false }
        let scaledHeight = viewport.width * image.height / image.width
        return abs(scaledHeight - viewport.height) <= min(100, viewport.height * 0.15)
    }

    var body: some View {
        Group {
            if let preview, !voiceOver || entry.dashboard.items.isEmpty {
                GeometryReader { proxy in
                    let size = proxy.size
                    let aspect = preview.size.width / max(1, preview.size.height)
                    // The status bar can have a different height before HA supplies its theme.
                    // Both web views end at the same bottom edge. Keep card widths and anchor there.
                    let height = size.width / aspect
                    if Self.matches(preview.size, viewport: size) {
                        Image(uiImage: preview)
                            .resizable()
                            .scaledToFit()
                            .frame(width: size.width, height: height)
                            .frame(width: size.width, height: size.height, alignment: .bottom)
                            .clipped()
                            .background(Color(uiColor: .systemBackground))
                            .accessibilityHidden(true)
                            .contentShape(Rectangle())
                            .onTapGesture { /* The saved controls are display-only. */ }
                    } else {
                        // Never animate the previous orientation into the new window.
                        Color(uiColor: .systemBackground)
                    }
                }
                .ignoresSafeArea(edges: previewEdges)
                .overlay(alignment: .topTrailing) {
                    HStack(spacing: 0) {
                        if let retry {
                            Button(action: retry) {
                                Image(systemSymbol: .arrowClockwise).frame(width: 44, height: 44)
                            }
                            .accessibilityLabel(L10n.WebView.EmptyState.retryButton)
                        }
                        Button(action: dismiss) {
                            HStack(spacing: 5) {
                                Image(systemSymbol: .clock)
                                Text(L10n.OfflineDashboard.saved)
                                Text(entry.savedAt, style: .time)
                                Image(systemSymbol: .ellipsis)
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.regularMaterial, in: Capsule())
                            .frame(minHeight: 44)
                        }
                        .accessibilityHint(Text(L10n.OfflineDashboard.options))
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 48)
                    .padding(.top, 4)
                }
            } else {
                summary
            }
        }
        .task(id: entry.savedAt) {
            let duration = max(0, entry.expiresAt.timeIntervalSinceNow)
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            if !Task.isCancelled { dismiss() }
        }
    }

    private var summary: some View {
        let surface = Color(uiColor: .secondarySystemGroupedBackground)
        let background = Color(white: scheme == .dark ? 0.07 : 0.98)
        return VStack(spacing: 0) {
            HStack(spacing: 8) {
                let blue = Color(red: 0.01, green: scheme == .dark ? 0.72 : 0.53, blue: 0.82)
                Image(systemSymbol: .clockArrowCirclepath)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(blue)
                    .frame(width: 36, height: 36)
                    .background(blue.opacity(0.12), in: Circle())
                    .overlay {
                        if retry == nil, !reduceMotion {
                            Circle().trim(from: 0, to: 0.28)
                                .stroke(blue, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                                .rotationEffect(.degrees(connecting ? 360 : 0))
                                .animation(.linear(duration: 1.8).repeatForever(autoreverses: false), value: connecting)
                                .onAppear { connecting = true }
                                .onDisappear { connecting = false }
                        }
                    }
                    .accessibilityHidden(true)
                    .padding(.trailing, 4)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: entry.dashboard.title)
                        .font(.system(size: baseSize * 1.29, weight: .semibold))
                        .lineLimit(textSize.isAccessibilitySize ? nil : 1)
                        .accessibilityAddTraits(.isHeader)
                    HStack(spacing: 5) {
                        Text(L10n.OfflineDashboard.saved)
                        Text(verbatim: "·").accessibilityHidden(true)
                        if Calendar.current.isDateInToday(entry.savedAt) {
                            Text(entry.savedAt, format: .dateTime.hour().minute())
                        } else {
                            Text(entry.savedAt, format: .dateTime.day().month().hour().minute())
                        }
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .accessibilityElement(children: .combine)
                }
                Spacer(minLength: 0)
                if let retry {
                    Button(action: retry) {
                        Image(systemSymbol: .arrowClockwise).frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(L10n.WebView.EmptyState.retryButton)
                }
                Button(action: dismiss) {
                    Image(systemSymbol: .ellipsis)
                        .font(.title3.weight(.medium))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(L10n.OfflineDashboard.options)
            }
            .tint(.primary)
            .padding(.leading, 12)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .background(surface)
            Divider()
            GeometryReader { geometry in
                let compact = geometry.size.width < 360 || textSize.isAccessibilitySize
                let rows = entry.dashboard.rows(singleColumn: compact)
                let step = max(0, geometry.size.width - 8) / 12
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(rows.indices, id: \.self) { row in
                            let items = rows[row]
                            HStack(alignment: .top, spacing: 8) {
                                ForEach(items.indices, id: \.self) { index in
                                    let item = items[index]
                                    let start = compact ? 1 : item.layout?.start ?? 1
                                    let previous = index == 0 ? 1 : items[index - 1].end
                                    let width = max(1, step * CGFloat(compact ? 12 : item.layout?.span ?? 12) - 8)
                                    let chip = item.kind == .chip
                                    let button = item.kind == .button
                                    let heading = item.kind == .heading
                                    let bubble = item.kind == .bubble
                                    let graph = item.kind == .graph
                                    let apex = item.layout?.apex == true
                                    let alignment: Alignment = button ? .center : .leading
                                    let radius = CGFloat(item.layout?.radius ?? (bubble || chip ? 32 : 12))
                                    let tint = item.iconTint
                                    let fill = item.cardColor ?? (bubble ? Color(uiColor: .systemGray5) : surface)
                                    let names = apex ? item.name.components(separatedBy: " · ") : [item.name]
                                    HStack(spacing: 10) {
                                        if !graph, !button, let icon = item.icon {
                                            Image(uiImage: icon).renderingMode(.template)
                                                .font(.title3)
                                                .foregroundStyle(tint)
                                                .frame(width: 36, height: 36)
                                                .background(
                                                    bubble && item.cardColor == nil ? surface : tint
                                                        .opacity(item.active == true ? 0.2 : 0),
                                                    in: Circle()
                                                )
                                                .accessibilityHidden(true)
                                        }
                                        VStack(alignment: button ? .center : .leading, spacing: item.spacing) {
                                            if button, let icon = item.icon {
                                                Image(uiImage: icon).renderingMode(.template)
                                                    .foregroundStyle(tint).font(.title2)
                                                    .accessibilityHidden(true)
                                            }
                                            HStack {
                                                Text(verbatim: names[0])
                                                    .font(item.titleFont(baseSize))
                                                    .foregroundStyle(item.titleColor)
                                                if graph, let icon = item.icon {
                                                    Spacer()
                                                    Image(uiImage: icon).renderingMode(.template).foregroundStyle(tint)
                                                        .accessibilityHidden(true)
                                                }
                                            }
                                            if !item.value.isEmpty {
                                                Text(item.displayValue(baseSize))
                                                    .font(item.valueFont(baseSize))
                                                    .foregroundStyle(item.valueColor)
                                            }
                                            if names.count > 1 {
                                                HStack(spacing: 4) {
                                                    Circle().fill(item.accent).frame(width: 9, height: 9)
                                                    Text(verbatim: names.dropFirst().joined(separator: " · "))
                                                        .font(.caption).foregroundStyle(Color(uiColor: .secondaryLabel))
                                                }
                                            }
                                            if let trend = item.trend, trend.count > 1 {
                                                Canvas { context, size in
                                                    item.drawChart(trend, context: &context, size: size)
                                                }
                                                // Discard the previous drawing surface when the grid reflows.
                                                .id(width)
                                                .frame(height: item.plotHeight)
                                                .padding(.horizontal, apex ? 0 : -16)
                                                .accessibilityHidden(true)
                                            }
                                        }
                                        .frame(maxWidth: chip ? nil : .infinity, alignment: alignment)
                                    }
                                    .padding(item.insets)
                                    .frame(
                                        maxWidth: chip ? nil : .infinity,
                                        minHeight: item.height,
                                        alignment: alignment
                                    )
                                    .background(heading ? Color.clear : fill)
                                    .clipShape(RoundedRectangle(cornerRadius: radius))
                                    .overlay {
                                        if !heading, !bubble, item.cardColor == nil {
                                            RoundedRectangle(cornerRadius: radius)
                                                .strokeBorder(Color.primary.opacity(0.13))
                                        }
                                    }
                                    .accessibilityElement(children: .combine)
                                    .accessibilityAddTraits(heading ? .isHeader : [])
                                    .frame(width: width, alignment: .leading)
                                    .padding(.leading, CGFloat(max(0, start - previous)) * step)
                                }
                            }
                        }
                    }
                    .padding(8)
                    .padding(.top, entry.dashboard.sections == true ? 16 : 0)
                }
            }
        }
        .background(background.ignoresSafeArea())
    }
}

private extension OfflineDashboard {
    func rows(singleColumn: Bool) -> [[Item]] {
        items.reduce(into: [[Item]]()) { rows, item in
            if !singleColumn, let previous = rows.last?.last, let layout = item.layout, layout.start >= previous.end {
                rows[rows.count - 1].append(item)
            } else {
                rows.append([item])
            }
        }
    }
}

private extension OfflineDashboard.Item {
    var end: Int { (layout?.start ?? 1) + (layout?.span ?? 12) }
    var height: CGFloat { CGFloat(layout?.height ?? (kind == .chip ? 38 : 56)) }
    var plotHeight: CGFloat { max(52, height - (layout?.apex == true ? 124 : 115)) }

    var spacing: CGFloat {
        switch kind {
        case .heading: 8
        case .graph: layout?.apex == true ? 10 : 16
        default: 1
        }
    }

    var insets: EdgeInsets {
        switch kind {
        case .heading: EdgeInsets(top: 24, leading: 12, bottom: 8, trailing: 12)
        case .graph: EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16)
        case .chip: EdgeInsets(top: 5, leading: 12, bottom: 5, trailing: 12)
        default: EdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)
        }
    }

    func titleFont(_ size: CGFloat) -> Font {
        switch kind {
        case .heading: .system(size: size * 1.71, weight: .medium)
        case .button: .system(size: size * 1.2)
        case .bubble: .system(size: size * 0.93, weight: .semibold)
        case .graph: .system(
                size: size * (layout?.apex == true ? 1.43 : 1.14),
                weight: layout?.apex == true ? .regular : .semibold
            )
        case .chip: .caption.weight(.medium)
        default: .system(size: size, weight: .medium)
        }
    }

    func displayValue(_ size: CGFloat) -> AttributedString {
        var result = AttributedString(value)
        if kind == .graph, let space = result.characters.firstIndex(where: { $0.isWhitespace }) {
            result[space...].font = .system(size: size * (layout?.apex == true ? 1.14 : 1.4))
        }
        return result
    }

    func valueFont(_ size: CGFloat) -> Font {
        switch kind {
        case .heading: .system(size: size * 1.14)
        case .button: .system(size: size * 1.2)
        case .graph: .system(size: size * (layout?.apex == true ? 1.86 : 2.4), weight: .light)
        default: .caption
        }
    }

    var cardColor: Color? { layout?.surface.map(Self.color) }

    var titleColor: Color {
        if let ink = layout?.textColor { return Self.color(ink) }
        return kind == .graph && layout?.apex != true ? Color(uiColor: .secondaryLabel) : .primary
    }

    var valueColor: Color {
        if let ink = layout?.textColor { return Self.color(ink) }
        if layout?.apex == true { return accent }
        return kind == .button || kind == .graph ? .primary : Color(uiColor: .secondaryLabel)
    }

    var accent: Color {
        Self.color(layout?.accent ?? 0xFF9800)
    }

    var iconTint: Color {
        if let ink = layout?.textColor { return Self.color(ink) }
        if let color = layout?.iconColor { return Self.color(color) }
        return Self.color(active == true ? 0xFF9800 : 0x9E9E9E)
    }

    static func color(_ rgb: Int) -> Color {
        Color(red: Double(rgb >> 16) / 255, green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }

    func drawChart(_ values: [Int], context: inout GraphicsContext, size: CGSize) {
        let apex = layout?.apex == true
        let left: CGFloat = apex ? 24 : 0
        let width = max(1, size.width - left)
        let top: CGFloat = apex ? 10 : 2
        let height = max(1, size.height - (apex ? 52 : 4))
        let ticks = layout?.ticks ?? []
        let times = layout?.times ?? []
        for (index, label) in ticks.enumerated() {
            let y = top + height * CGFloat(index) / CGFloat(max(1, ticks.count - 1))
            var rule = Path()
            rule.move(to: CGPoint(x: left, y: y))
            rule.addLine(to: CGPoint(x: size.width, y: y))
            context.stroke(rule, with: .color(.secondary.opacity(0.16)), lineWidth: 1)
            context.draw(Text(verbatim: label).font(.caption2), at: CGPoint(x: left - 6, y: y), anchor: .trailing)
        }
        if width >= CGFloat(times.count * 88) {
            for (index, label) in times.enumerated() {
                let x = left + width * CGFloat(index + 1) / CGFloat(times.count + 1)
                context.draw(Text(verbatim: label).font(.caption2), at: CGPoint(x: x, y: height + top + 20))
            }
        }
        var path = Path()
        if let curve {
            for i in stride(from: 0, to: curve.count - 1, by: 2) {
                let x = left + width * CGFloat(curve[i]) / 1000
                let y = top + height * CGFloat(curve[i + 1]) / 1000
                let point = CGPoint(x: x, y: y)
                if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
        } else {
            for (index, value) in values.enumerated() {
                let x = left + width * CGFloat(index) / CGFloat(values.count - 1)
                let point = CGPoint(x: x, y: top + height * CGFloat(value) / 100)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
        let style = StrokeStyle(lineWidth: apex ? 2 : 4, lineJoin: .round)
        context.stroke(path, with: .color(accent), style: style)
        if !apex {
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.addLine(to: CGPoint(x: 0, y: size.height))
            path.closeSubpath()
            let stops = Gradient(colors: [accent.opacity(0.28), accent.opacity(0.025)])
            context.fill(path, with: .linearGradient(stops, startPoint: .zero, endPoint: CGPoint(x: 0, y: height)))
        }
    }

    var icon: UIImage? {
        let fallback: String? = switch symbol {
        case .light: "lightbulb"
        case .lamp: "lamp"
        case .power: "power"
        case .temperature: "thermometer"
        case .humidity: "water"
        case .fan: "fan"
        case .meter: "gauge"
        case .home: "home"
        case .unknown, nil: nil
        }
        guard let name = layout?.icon ?? fallback else { return nil }
        let icon = MaterialDesignIcons(serversideValueNamed: "mdi:" + name, fallback: .homeIcon)
        return icon.image(ofSize: CGSize(width: 24, height: 24), color: .label)
    }
}

#if DEBUG
#Preview {
    OfflineDashboardView(entry: .example, retry: nil, dismiss: {})
}
#endif
