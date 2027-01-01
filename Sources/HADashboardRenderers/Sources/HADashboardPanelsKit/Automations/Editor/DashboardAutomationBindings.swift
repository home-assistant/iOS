import HADashboardUIKit
import SwiftUI

/// Bindings into a configuration's tree, for the editors' rows and forms: a part of a value is
/// read from it and written back into it, so the whole is what the model holds.
enum DashboardAutomationBindings {
    /// The elements under a key of an element: a single one reads as a list of one.
    static func list(_ value: Binding<HADashboardValue>, _ key: String) -> Binding<[HADashboardValue]> {
        Binding(
            get: {
                guard let nested = value.wrappedValue.objectValue?[key], !nested.isNull else {
                    return []
                }
                return nested.arrayValue ?? [nested]
            },
            set: { newValue in
                var object = value.wrappedValue.objectValue ?? [:]
                object[key] = .array(newValue)
                value.wrappedValue = .object(object)
            }
        )
    }

    /// The mapping under a key of an element.
    static func object(_ value: Binding<HADashboardValue>, _ key: String) -> Binding<HADashboardValue> {
        Binding(
            get: { value.wrappedValue.objectValue?[key] ?? .object([:]) },
            set: { newValue in
                var object = value.wrappedValue.objectValue ?? [:]
                object[key] = newValue
                value.wrappedValue = .object(object)
            }
        )
    }

    /// What is under a key of an element, `nil` when nothing is; setting `nil` removes the key.
    static func field(_ value: Binding<HADashboardValue>, _ key: String) -> Binding<HADashboardValue?> {
        Binding(
            get: { value.wrappedValue.objectValue?[key] },
            set: { newValue in
                var object = value.wrappedValue.objectValue ?? [:]
                object[key] = newValue
                value.wrappedValue = .object(object)
            }
        )
    }

    /// One element of a list, by where it is. A place the list no longer has reads as `null` and
    /// takes nothing.
    static func element(_ list: Binding<[HADashboardValue]>, at index: Int) -> Binding<HADashboardValue> {
        Binding(
            get: { list.wrappedValue.indices.contains(index) ? list.wrappedValue[index] : .null },
            set: { newValue in
                if list.wrappedValue.indices.contains(index) {
                    list.wrappedValue[index] = newValue
                }
            }
        )
    }

    /// A condition with its shorthand written out (a template written as text, `and:` with a list),
    /// which is what its form edits; it is only written that way once the form changes it.
    static func condition(_ value: Binding<HADashboardValue>) -> Binding<HADashboardValue> {
        Binding(
            get: { AutomationConditionType.expanded(value.wrappedValue) },
            set: { value.wrappedValue = $0 }
        )
    }

    /// One block of a list as its editor edits it: a condition, with its shorthand written out.
    static func block(
        _ list: Binding<[HADashboardValue]>,
        at index: Int,
        kind: AutomationElementKind
    ) -> Binding<HADashboardValue> {
        let element = element(list, at: index)
        return kind == .condition ? condition(element) : element
    }

    /// An element's own keys as a form edits them: durations written as text shown as their parts,
    /// and only what the form changed written back.
    static func form(_ value: Binding<HADashboardValue>) -> Binding<[String: HADashboardValue]> {
        Binding(
            get: { AutomationDuration.formData(value.wrappedValue.objectValue ?? [:]) },
            set: { value.wrappedValue = .object(AutomationDuration.merge(
                $0,
                into: value.wrappedValue.objectValue ?? [:]
            )) }
        )
    }
}
