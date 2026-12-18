/// One bit of an entity's `supported_features`, and the package's own check of it.
struct FeatureFlag: Identifiable {
    let name: String
    let bit: Int
    /// Whether an entity whose `supported_features` is the argument has this flag.
    let isSupported: (Int) -> Bool

    var id: Int {
        bit
    }
}
