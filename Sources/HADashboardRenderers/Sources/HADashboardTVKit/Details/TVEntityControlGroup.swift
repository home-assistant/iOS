#if os(tvOS)
/// Controls that are drawn together: the buttons that follow one another make one row, and anything else
/// has a row of its own.
struct TVEntityControlGroup: Identifiable, Equatable {
    var controls: [TVEntityControl]

    var id: String {
        controls.first?.id ?? ""
    }

    var isButtons: Bool {
        if case .button = controls.first?.kind {
            return true
        }
        return false
    }

    static func groups(of controls: [TVEntityControl]) -> [TVEntityControlGroup] {
        controls.reduce(into: []) { groups, control in
            let next = TVEntityControlGroup(controls: [control])
            if next.isButtons, let last = groups.indices.last, groups[last].isButtons {
                groups[last].controls.append(control)
            } else {
                groups.append(next)
            }
        }
    }
}
#endif
