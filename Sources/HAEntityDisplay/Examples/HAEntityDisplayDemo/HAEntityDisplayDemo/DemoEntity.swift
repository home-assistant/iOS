/// An entity the demo can start from: its id, state and attributes as the JSON a server sends.
struct DemoEntity: Identifiable, Hashable {
    let entityId: String
    let state: String
    let attributesJSON: String

    var id: String {
        entityId
    }
}
