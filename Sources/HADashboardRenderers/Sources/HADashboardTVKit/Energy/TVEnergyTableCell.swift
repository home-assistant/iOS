#if os(tvOS)
import SwiftUI

/// The place of the sources table on its page, which is wider while two periods are compared: the one before
/// has columns of its own, and four columns of figures need more than half of the screen.
struct TVEnergyTableCell<Content: View>: View {
    @ObservedObject var collection: TVEnergyCollection
    @ViewBuilder let content: (_ isComparing: Bool) -> Content

    var body: some View {
        content(collection.isComparing)
    }
}
#endif
