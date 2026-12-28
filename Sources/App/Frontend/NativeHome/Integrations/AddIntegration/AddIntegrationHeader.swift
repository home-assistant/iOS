import Shared
import SwiftUI

/// The header of the first section of a page of "Add integration": what the page asks, over the
/// section's own title.
struct AddIntegrationHeader: View {
    var heading: String?
    var title: String?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            if let heading {
                Text(heading)
                    .haFont(.headline)
                    .haTextStyle(.primary)
                    .textCase(nil)
            }
            if let title {
                Text(title)
            }
        }
    }
}

#Preview {
    List {
        Section {
            Text("Hue Bridge")
        } header: {
            AddIntegrationHeader(heading: "What do you want to add?", title: "Discovered")
        }
    }
}
