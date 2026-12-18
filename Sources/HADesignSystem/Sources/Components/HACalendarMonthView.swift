#if !os(watchOS)
import SwiftUI
import UIKit

/// A month of days to pick one from, as the system's calendar draws it, with a dot under each
/// day for each calendar that has something on it: the month view of the calendar page, Apple's
/// way. The month shown is followed, for its events to be read.
public struct HACalendarMonthView: UIViewRepresentable {
    @Binding private var selection: DateComponents
    @Binding private var visibleMonth: DateComponents
    /// The colours of the dots under a day, by its year, month and day.
    private let dots: [DateComponents: [Color]]
    private let calendar: Calendar
    private let locale: Locale

    /// - Parameters:
    ///   - selection: the day picked, as its year, month and day.
    ///   - visibleMonth: the month on screen, as its year and month.
    public init(
        selection: Binding<DateComponents>,
        visibleMonth: Binding<DateComponents>,
        dots: [DateComponents: [Color]],
        calendar: Calendar,
        locale: Locale = .current
    ) {
        self._selection = selection
        self._visibleMonth = visibleMonth
        self.dots = dots
        self.calendar = calendar
        self.locale = locale
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    public func makeUIView(context: Context) -> UICalendarView {
        let view = UICalendarView()
        view.calendar = calendar
        view.locale = locale
        view.timeZone = calendar.timeZone
        view.delegate = context.coordinator
        view.wantsDateDecorations = true
        // The theme's colour for today and the day picked, which the system's view does not inherit.
        view.tintColor = UIColor(Color.haPrimary)
        let selectionBehavior = UICalendarSelectionSingleDate(delegate: context.coordinator)
        selectionBehavior.selectedDate = selection
        view.selectionBehavior = selectionBehavior
        view.setContentHuggingPriority(.required, for: .vertical)
        // Narrower than its intrinsic width when the container is, rather than spilling past it.
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }

    public func updateUIView(_ view: UICalendarView, context: Context) {
        let coordinator = context.coordinator
        let previous = coordinator.parent.dots
        coordinator.parent = self
        if let behavior = view.selectionBehavior as? UICalendarSelectionSingleDate,
           behavior.selectedDate != selection {
            behavior.setSelected(selection, animated: true)
            if Self.month(of: selection) != Self.month(of: view.visibleDateComponents) {
                view.setVisibleDateComponents(selection, animated: true)
            }
        }
        // Only the days whose dots changed are drawn again.
        let changed = Set(previous.keys).union(dots.keys).filter { previous[$0] != dots[$0] }
        if !changed.isEmpty {
            view.reloadDecorations(forDateComponents: Array(changed), animated: false)
        }
    }

    /// As wide as offered and as tall as the system's view needs at that width. Left to its
    /// intrinsic size, the view asks for a fixed width wider than a grouped list's row, and for a
    /// height worked out for that width rather than the one it is given.
    public func sizeThatFits(_ proposal: ProposedViewSize, uiView: UICalendarView, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite, width > .zero else {
            return nil
        }
        let fitting = uiView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return CGSize(width: width, height: fitting.height)
    }

    private static func month(of components: DateComponents) -> DateComponents {
        DateComponents(year: components.year, month: components.month)
    }

    public final class Coordinator: NSObject, UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {
        var parent: HACalendarMonthView

        init(parent: HACalendarMonthView) {
            self.parent = parent
        }

        public func calendarView(
            _ calendarView: UICalendarView,
            decorationFor dateComponents: DateComponents
        ) -> UICalendarView.Decoration? {
            let key = DateComponents(year: dateComponents.year, month: dateComponents.month, day: dateComponents.day)
            guard let colors = parent.dots[key], !colors.isEmpty else {
                return nil
            }
            let shown = Array(colors.prefix(3))
            return .customView {
                let stack = UIStackView(arrangedSubviews: shown.map { color in
                    let dot = UIView()
                    dot.backgroundColor = UIColor(color)
                    dot.layer.cornerRadius = 2.5
                    dot.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        dot.widthAnchor.constraint(equalToConstant: 5),
                        dot.heightAnchor.constraint(equalToConstant: 5),
                    ])
                    return dot
                })
                stack.axis = .horizontal
                stack.spacing = 2
                return stack
            }
        }

        public func calendarView(
            _ calendarView: UICalendarView,
            didChangeVisibleDateComponentsFrom previousDateComponents: DateComponents
        ) {
            let visible = calendarView.visibleDateComponents
            parent.visibleMonth = DateComponents(year: visible.year, month: visible.month)
        }

        public func dateSelection(
            _ selection: UICalendarSelectionSingleDate,
            didSelectDate dateComponents: DateComponents?
        ) {
            guard let dateComponents else {
                return
            }
            parent.selection = DateComponents(
                year: dateComponents.year,
                month: dateComponents.month,
                day: dateComponents.day
            )
        }
    }
}

#Preview {
    let today = Calendar.current.dateComponents([.year, .month, .day], from: Date())
    List {
        HACalendarMonthView(
            selection: .constant(today),
            visibleMonth: .constant(DateComponents(year: today.year, month: today.month)),
            dots: [today: [.blue, .orange]],
            calendar: .current
        )
        .listRowInsets(EdgeInsets(
            top: .zero,
            leading: DesignSystem.Spaces.oneAndHalf,
            bottom: .zero,
            trailing: DesignSystem.Spaces.oneAndHalf
        ))
    }
    .listStyle(.insetGrouped)
}

extension HACalendarMonthView: FrontendComponent {
    public static var frontendComponentName: String { "ha-full-calendar" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
