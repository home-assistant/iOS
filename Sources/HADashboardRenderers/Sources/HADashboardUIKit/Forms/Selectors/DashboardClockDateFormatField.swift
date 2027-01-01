import SwiftUI

/// How a clock writes the date: `ha-clock-date-format-picker`. One of the frontend's formats, or
/// parts of the user's own put in order.
struct DashboardClockDateFormatField: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.locale) private var locale
    let request: DashboardSelectorRequest

    private static let none = ""
    private static let custom = "custom"
    private static let sections = ["day", "month", "year", "weekday", "separator"]

    private var parts: [String]? {
        request.value?.arrayValue?.compactMap(\.stringValue)
    }

    var body: some View {
        let words = context.strings.form.words
        let base = "card.clock.date"
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
                HASelect(
                    label: request.markedLabel,
                    options: (
                        request.isRequired
                            ? []
                            : [HASelectOption(id: Self.none, title: words.text("ui.common.none"))]
                    )
                        + (DashboardClockDateParts.presets + [Self.custom]).map {
                            HASelectOption(id: $0, title: words.text("\(base).presets.\($0)"))
                        },
                    selection: Binding(
                        get: { parts == nil ? request.value?.stringValue ?? Self.none : Self.custom },
                        set: pick
                    )
                )
                if let helper = request.helper {
                    HAInputHelperText(helper)
                }
            }
            if let parts {
                HAMultiPickerField(
                    label: nil,
                    values: Self.numbered(parts),
                    items: choices(parts, words: words, base: base),
                    allowsReordering: true,
                    onChange: { picked in
                        let parts = picked.map { HADashboardValue.string(Self.part($0)) }
                        request.$value.wrappedValue = parts.isEmpty ? nil : .array(parts)
                    }
                )
            }
        }
        .disabled(request.isDisabled)
    }

    private func pick(_ id: String) {
        switch id {
        case Self.none:
            request.$value.wrappedValue = nil
        case Self.custom:
            guard parts == nil else {
                return
            }
            let preset = request.value?.stringValue ?? DashboardClockDateParts.presets[0]
            let start = DashboardClockDateParts.parts(of: preset, locale: locale)
            request.$value.wrappedValue = .array(start.map { .string($0.rawValue) })
        default:
            request.$value.wrappedValue = .string(id)
        }
    }

    /// The parts by an id each: a separator may be there several times, so it is counted.
    private static func numbered(_ parts: [String]) -> [String] {
        var counts: [String: Int] = [:]
        return parts.map { part in
            let count = counts[part, default: 0]
            counts[part] = count + 1
            return "\(part)#\(count)"
        }
    }

    private static func part(_ id: String) -> String {
        id.split(separator: "#").first.map(String.init) ?? id
    }

    private static func section(_ part: String) -> String {
        part.split(separator: "-").first.map(String.init) ?? part
    }

    /// The parts there are and those that can be added: one for the day, the month, the year and
    /// the weekday, and any number of separators.
    private func choices(_ parts: [String], words: DashboardFrontendWords, base: String) -> [HAPickerItem] {
        let used = Set(parts.map(Self.section))
        let known = HADashboardDatePart.allCases.map(\.rawValue).filter { $0 != HADashboardDatePart.unknown.rawValue }
        let addable = Self.sections.flatMap { section in
            section == "separator" || !used.contains(section) ? known.filter { Self.section($0) == section } : []
        }
        let ids = Self.numbered(parts) + addable.map { part in "\(part)#\(parts.filter { $0 == part }.count)" }
        return ids.map { id in
            let part = Self.part(id)
            let section = words.text("\(base).sections.\(Self.section(part))")
            let name = known.contains(part) ? words.text("\(base).parts.\(part)") : part
            return HAPickerItem(
                id: id,
                primary: Self.section(part) == "separator" || !known.contains(part) ? name : "\(section) · \(name)",
                section: section
            )
        }
    }
}

#Preview {
    DashboardClockDateFormatField(request: DashboardSelectorRequest(
        selector: .uiClockDateFormat,
        value: .constant(["weekday-long", "separator-comma", "day-numeric", "month-long"]),
        label: "Date format"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
