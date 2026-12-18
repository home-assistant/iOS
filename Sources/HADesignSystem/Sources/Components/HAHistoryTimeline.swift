#if !os(watchOS)
import SwiftUI

/// A row per entity showing which state it held when, as coloured bands along a shared time axis.
/// The SwiftUI counterpart of the frontend's `state-history-chart-timeline`.
///
/// The bands are proportional to time, not to how many changes there were: an entity that sat in one
/// state all day is one long band, which is the point — a timeline answers "when", where a line chart
/// answers "how much".
public struct HAHistoryTimeline: View {
    /// One entity's row.
    public struct Row: Identifiable {
        public let id: String
        public let name: String
        public let segments: [HATimelineSegment]

        public init(id: String, name: String, segments: [HATimelineSegment]) {
            self.id = id
            self.name = name
            self.segments = segments
        }
    }

    private let rows: [Row]
    private let rowHeight: CGFloat
    private let showsNames: Bool
    private let showsSegmentLabels: Bool
    private let showsAxis: Bool
    private let cornerRadius: CGFloat
    private let showsTrack: Bool
    private let timeZone: TimeZone
    private let axisLabel: ((Date) -> String)?
    private let isAxisLabelEmphasized: ((Date) -> Bool)?
    private let domain: ClosedRange<Date>?
    private let approximateTickCount: Int
    private let namesBelowBars: Bool

    @Environment(\.locale) private var locale

    /// The axis: a mark at each round time, starting at the band, and the time under it.
    private static let axisMarkHeight: CGFloat = 4
    private static let axisMarkSpacing: CGFloat = 3
    private static let axisHeight: CGFloat = 22
    private static let labelledRowHeight: CGFloat = 64

    /// - Parameters:
    ///   - showsNames: Names each row over its band. A timeline of one entity under a heading
    ///     that already names it goes without.
    ///   - showsSegmentLabels: Writes each state inside its stretch of the band, where it fits.
    ///   - showsAxis: Marks round times under the bands and writes them.
    ///   - cornerRadius: How round a band's ends are. The frontend's chart draws them square.
    ///   - showsTrack: Fills the row behind its bands, so that a gap in the history reads as
    ///     one. The frontend's chart leaves a gap empty.
    ///   - timeZone: The zone the axis counts its hours in and, without `axisLabel`, writes them in.
    ///   - axisLabel: Writes a time of the axis, for a caller that knows how its user wants times
    ///     written. Left out, the locale's hours and minutes.
    ///   - isAxisLabelEmphasized: Whether a time of the axis is written in bold, as the frontend
    ///     writes where a day begins.
    ///   - domain: The stretch the bands are measured against, when it is not their own: a page
    ///     that shows a stretch of time shows all of it.
    ///   - approximateTickCount: About how many round times the axis marks.
    ///   - namesBelowBars: Writes each row's name under its band, in a row 64 points tall, as the
    ///     frontend's history panel draws its timeline (`inside-labels`).
    public init(
        rows: [Row],
        rowHeight: CGFloat = 28,
        showsNames: Bool = true,
        showsSegmentLabels: Bool = false,
        showsAxis: Bool = false,
        cornerRadius: CGFloat = DesignSystem.CornerRadius.half,
        showsTrack: Bool = true,
        timeZone: TimeZone = .current,
        axisLabel: ((Date) -> String)? = nil,
        isAxisLabelEmphasized: ((Date) -> Bool)? = nil,
        domain: ClosedRange<Date>? = nil,
        approximateTickCount: Int = 5,
        namesBelowBars: Bool = false
    ) {
        self.namesBelowBars = namesBelowBars
        self.domain = domain
        self.approximateTickCount = approximateTickCount
        self.rows = rows
        self.rowHeight = rowHeight
        self.showsNames = showsNames
        self.showsSegmentLabels = showsSegmentLabels
        self.showsAxis = showsAxis
        self.cornerRadius = cornerRadius
        self.showsTrack = showsTrack
        self.timeZone = timeZone
        self.axisLabel = axisLabel
        self.isAxisLabelEmphasized = isAxisLabelEmphasized
    }

    private func label(forAxisDate date: Date) -> String {
        axisLabel?(date)
            ?? date.formatted(Date.FormatStyle(locale: locale, timeZone: timeZone).hour().minute())
    }

    /// The instant every row is measured from, so a position along a band means the same time on
    /// each of them.
    private var timelineStart: Date? {
        domain?.lowerBound ?? rows.flatMap(\.segments).map(\.start).min()
    }

    /// Every row is measured against the same span, so bands line up vertically and a gap in one
    /// entity's history reads against its neighbours.
    private var totalDuration: TimeInterval {
        let ends = rows.flatMap(\.segments).map(\.end)
        guard let first = timelineStart, let last = domain?.upperBound ?? ends.max() else { return 0 }
        return Swift.max(0, last.timeIntervalSince(first))
    }

    /// Where a band starts, as a fraction of the shared span.
    ///
    /// Bands are placed from this rather than packed one after another: a row whose history begins
    /// late, or has a gap in the middle, would otherwise slide left and stop lining up with its
    /// neighbours — which is the one thing a timeline has to get right.
    private func fractionalOffset(of segment: HATimelineSegment) -> Double {
        guard let timelineStart, totalDuration > 0 else { return 0 }
        return segment.start.timeIntervalSince(timelineStart) / totalDuration
    }

    private func fractionalWidth(of segment: HATimelineSegment) -> Double {
        totalDuration > 0 ? segment.duration / totalDuration : 0
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: namesBelowBars ? .zero : DesignSystem.Spaces.one) {
            ForEach(rows) { row in
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    if showsNames, !namesBelowBars {
                        Text(row.name)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            ForEach(row.segments) { segment in
                                Rectangle()
                                    .fill(segment.color)
                                    .overlay(alignment: .leading) {
                                        if showsSegmentLabels {
                                            // Cut by the band's own edge: a state too short to
                                            // name is a stripe of its colour.
                                            Text(segment.label)
                                                .font(.system(size: 12))
                                                .foregroundStyle(
                                                    ColorContrast.contrastingForeground(on: segment.color)
                                                )
                                                .lineLimit(1)
                                                .fixedSize()
                                                .padding(.horizontal, DesignSystem.Spaces.half)
                                        }
                                    }
                                    .frame(
                                        width: proxy.size.width * fractionalWidth(of: segment),
                                        alignment: .leading
                                    )
                                    .clipped()
                                    .offset(x: proxy.size.width * fractionalOffset(of: segment))
                                    .accessibilityLabel(Text(segment.label))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: rowHeight)
                    .background(showsTrack ? Color.haDisabled.opacity(0.2) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    if showsNames, namesBelowBars {
                        Text(row.name)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(uiColor: .label))
                            .lineLimit(1)
                            .padding(.leading, 2)
                    }
                }
                // `rows × 64`: the band centred in its row, the name under it.
                .frame(height: namesBelowBars ? Self.labelledRowHeight : nil, alignment: .center)
            }
            if showsAxis, let timelineStart, totalDuration > 0 {
                GeometryReader { proxy in
                    ForEach(
                        HATimeAxisTicks.dates(
                            from: timelineStart,
                            to: timelineStart.addingTimeInterval(totalDuration),
                            timeZone: timeZone,
                            approximateCount: approximateTickCount
                        ),
                        id: \.self
                    ) { mark in
                        AxisMark(
                            text: label(forAxisDate: mark),
                            isEmphasized: isAxisLabelEmphasized?(mark) == true,
                            x: proxy.size.width * mark.timeIntervalSince(timelineStart) / totalDuration,
                            width: proxy.size.width
                        )
                    }
                }
                .frame(height: Self.axisHeight)
                // The marks start where the bands end.
                .padding(.top, -DesignSystem.Spaces.one)
                .accessibilityHidden(true)
            }
        }
    }
}

fileprivate extension HAHistoryTimeline {
    /// A mark of the axis and its time. A time that would cross an edge of the axis is left out,
    /// as the frontend's chart hides a label that does not fit, rather than cut in half or pushed
    /// into its neighbour; its mark stays.
    struct AxisMark: View {
        let text: String
        let isEmphasized: Bool
        let x: CGFloat
        let width: CGFloat
        @State private var labelWidth: CGFloat = .zero

        var body: some View {
            VStack(spacing: HAHistoryTimeline.axisMarkSpacing) {
                Rectangle()
                    .fill(Color.haDivider)
                    .frame(width: 1, height: HAHistoryTimeline.axisMarkHeight)
                Text(text)
                    .font(.system(size: 12, weight: isEmphasized ? .bold : .regular))
                    .foregroundStyle(Color(uiColor: .label))
                    .lineLimit(1)
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self, of: \.size.width) { labelWidth = $0 }
                    .opacity(fits ? 1 : 0)
            }
            .position(x: x, y: HAHistoryTimeline.axisHeight / 2)
        }

        private var fits: Bool {
            x - labelWidth / 2 >= .zero && x + labelWidth / 2 <= width
        }
    }
}

/// 2026-08-29 00:00 UTC, pinned so the bands land in the same places every run.
private let sampleTimelineStart = Date(timeIntervalSince1970: 1_787_961_600)

private func sampleSegment(_ startHour: Double, _ endHour: Double, _ label: String, _ color: Color)
    -> HATimelineSegment {
    HATimelineSegment(
        start: sampleTimelineStart.addingTimeInterval(startHour * 3600),
        end: sampleTimelineStart.addingTimeInterval(endHour * 3600),
        label: label,
        color: color
    )
}

#Preview {
    HAHistoryTimeline(rows: [
        .init(id: "door", name: "Front door", segments: [
            sampleSegment(0, 6, "Closed", .haDisabled),
            sampleSegment(6, 7, "Open", .haWarningColor),
            sampleSegment(7, 12, "Closed", .haDisabled),
        ]),
        .init(id: "light", name: "Porch light", segments: [
            sampleSegment(0, 5, "Off", .haDisabled),
            sampleSegment(5, 9, "On", .haSuccessColor),
            sampleSegment(9, 12, "Off", .haDisabled),
        ]),
    ])
    .padding()
}

extension HAHistoryTimeline: FrontendComponent {
    public static var frontendComponentName: String {
        "state-history-chart-timeline"
    }

    public static var frontendComponentVersion: String {
        "2026-08-28"
    }
}

#endif
