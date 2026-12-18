import HAIconic
import SwiftUI
import UIKit

/// Every Material Design icon in the bundled font, searchable by the font's name or the frontend's
/// `mdi:` name. Touch and hold a row to copy its name.
struct IconBrowserView: View {
    @Binding var style: IconStyle
    @State private var search = ""

    private var matchingIcons: [MaterialDesignIcons] {
        MaterialDesignIcons.allCases.filter { IconSearch.matches(name: $0.name, query: search) }
    }

    var body: some View {
        let icons = matchingIcons
        List {
            Section {
                ForEach(icons, id: \.name) { icon in
                    NavigationLink(value: icon) {
                        HStack(spacing: 16) {
                            Image(uiImage: icon.image(ofSize: style.size, color: style.uiColor))
                                .frame(minWidth: 32)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(icon.name)
                                    .font(.body.monospaced())
                                Text(IconSearch.frontendName(of: icon.name))
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .contextMenu {
                        Button("Copy name") {
                            UIPasteboard.general.string = icon.name
                        }
                        Button("Copy \(IconSearch.frontendName(of: icon.name))") {
                            UIPasteboard.general.string = IconSearch.frontendName(of: icon.name)
                        }
                    }
                }
            } header: {
                Text(search.isEmpty ? "\(icons.count) icons" : "\(icons.count) of \(MaterialDesignIcons.count) icons")
            }
        }
        .listStyle(.plain)
        .overlay {
            if icons.isEmpty {
                VStack(spacing: 8) {
                    Image(uiImage: MaterialDesignIcons.emoticonSadIcon.image(
                        ofSize: CGSize(width: 48, height: 48),
                        color: .secondaryLabel
                    ))
                    .accessibilityHidden(true)
                    Text("No icon is called “\(IconSearch.normalized(search))”")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .searchable(text: $search, prompt: "lightbulb or mdi:weather-sunny")
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .navigationTitle("Icons")
        .navigationDestination(for: MaterialDesignIcons.self) { icon in
            IconDetailView(icon: icon, style: style)
        }
        .toolbar {
            IconStyleButton(style: $style)
        }
    }
}

#Preview {
    MaterialDesignIcons.register()
    return NavigationStack {
        IconBrowserView(style: .constant(IconStyle()))
    }
}
