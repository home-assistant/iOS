/// Writes a vocabulary out as text, one case per line, so a snapshot shows every value the package
/// knows and a change to any of them shows up in review.
enum VocabularyTable {
    static func names<Value: CaseIterable & RawRepresentable>(_: Value.Type) -> String where Value.RawValue == String {
        Value.allCases.map { "\($0) = \($0.rawValue)" }.joined(separator: "\n")
    }

    static func bits<Value: CaseIterable & RawRepresentable>(_: Value.Type) -> String where Value.RawValue == Int {
        let name = String(describing: Value.self)
        return Value.allCases.map { "\(name).\($0) = \($0.rawValue)" }.joined(separator: "\n")
    }
}
