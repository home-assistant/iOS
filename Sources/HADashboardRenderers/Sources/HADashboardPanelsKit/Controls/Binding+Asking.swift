import SwiftUI

extension Binding where Value == Bool {
    /// Whether the question a list asks about one of its items is about this one, for a
    /// `.confirmationDialog` that sits on the item's own row or menu, which is what the dialog points
    /// at. Closing the dialog drops the question.
    static func asking<Item: Identifiable>(_ asked: Binding<Item?>, about item: Item) -> Binding<Bool> {
        Binding(
            get: { asked.wrappedValue?.id == item.id },
            set: { isAsking in
                if !isAsking, asked.wrappedValue?.id == item.id {
                    asked.wrappedValue = nil
                }
            }
        )
    }
}
