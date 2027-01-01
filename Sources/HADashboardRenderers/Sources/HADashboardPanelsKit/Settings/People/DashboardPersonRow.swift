import HADashboardUIKit
import SwiftUI

/// A person as the people page lists them: their picture, or the first letters of their name on a
/// disc, and their name.
struct DashboardPersonRow: View {
    @EnvironmentObject private var context: DashboardContext
    let person: ConfigPerson
    @State private var picture: UIImage?

    private var initials: String {
        person.name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }

    var body: some View {
        DashboardConfigRow(title: person.name) {
            Group {
                if let picture {
                    Image(uiImage: picture)
                        .resizable()
                        .scaledToFill()
                } else {
                    Text(initials)
                        .haFont(.footnote.weight(.semibold))
                        .haTextStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(uiColor: .tertiarySystemFill))
                }
            }
            .clipShape(Circle())
        }
        .task(id: person.picture) {
            guard let path = person.picture, !path.isEmpty else {
                picture = nil
                return
            }
            picture = await context.loadImageData(.serverPath(path)).flatMap(UIImage.init(data:))
        }
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardPersonRow(person: ConfigPerson(id: "bruno", name: "Bruno Pantaleão"))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
