import Shared
import SwiftUI

/// Changes a date, a time or both with the system's picker.
@available(watchOS 10.0, *)
struct WatchEntityDatePage: View {
    private let edit: WatchEntityDateEdit
    private let onSubmit: (WatchEntityCommand) -> Void
    @State private var date: Date

    init(edit: WatchEntityDateEdit, onSubmit: @escaping (WatchEntityCommand) -> Void) {
        self.edit = edit
        self.onSubmit = onSubmit
        self._date = State(initialValue: edit.date)
    }

    private var components: DatePickerComponents {
        var components: DatePickerComponents = []
        if edit.hasDate {
            components.insert(.date)
        }
        if edit.hasTime {
            components.insert(.hourAndMinute)
        }
        return components
    }

    var body: some View {
        DatePicker(selection: $date, displayedComponents: components) {
            EmptyView()
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    onSubmit(edit.command(for: date))
                } label: {
                    Image(systemSymbol: .checkmark)
                }
                .accessibilityLabel(Text(verbatim: L10n.doneLabel))
            }
        }
    }
}

@available(watchOS 10.0, *)
#Preview {
    NavigationStack {
        WatchEntityDatePage(
            edit: .init(date: Date(), hasDate: false, hasTime: true, domain: "time"),
            onSubmit: { _ in }
        )
    }
}
