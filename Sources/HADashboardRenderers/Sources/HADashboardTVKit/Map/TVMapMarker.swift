#if os(tvOS)
import SwiftUI

/// Who or what is at a place: the picture of a person, the icon of a zone, or its initials.
struct TVMapMarker: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var picture: UIImage?

    let place: TVMapPlace
    let size: CGFloat

    var body: some View {
        ZStack {
            if place.isZone, let icon = place.icon {
                MaterialIcon(icon: icon, size: size * 0.7)
                    .foregroundStyle(place.color)
            } else {
                Circle()
                    .fill(place.color)
                if let picture {
                    Image(uiImage: picture)
                        .resizable()
                        .scaledToFill()
                        .clipShape(Circle())
                } else {
                    Text(place.label)
                        .font(.system(size: size * 0.4, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(6)
                }
                Circle()
                    .strokeBorder(.white, lineWidth: size * 0.07)
            }
        }
        .frame(width: size, height: size)
        .serverPicture(source, into: $picture)
        .accessibilityLabel(place.name)
    }

    private var source: DashboardImageSource? {
        guard !place.isZone else {
            return nil
        }
        return (context.states.entity(place.id)?.attributes.dictionary["entity_picture"] as? String)
            .map(DashboardImageSource.serverPath)
    }
}
#endif
