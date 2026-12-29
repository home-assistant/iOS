import Shared
import SwiftUI

/// What the TV is signed in to, and the way out. Laid out as the system's settings: what they are about
/// on the left, the rows on the right.
struct TVSettingsView: View {
    @EnvironmentObject private var session: TVSession
    @ObservedObject var model: TVHomeModel
    @State private var isConfirming = false
    @State private var isChoosingArea = false
    @AppStorage(Self.showsCustomCardsKey) private var showsCustomCards = false
    @AppStorage(TVAppearance.key) private var appearance = TVAppearance.auto

    /// Whether a custom card, which the TV cannot draw, says so in its place on a dashboard.
    static let showsCustomCardsKey = "showsCustomCardPlaceholders"

    var body: some View {
        HStack(spacing: 100) {
            TVSettingsBranding()
            VStack(alignment: .leading, spacing: 14) {
                Text(L10n.TvApp.Settings.server)
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 32)
                    .accessibilityAddTraits(.isHeader)
                TVSettingsRow(title: L10n.TvApp.Settings.name, value: model.server.info.name)
                TVSettingsRow(title: L10n.TvApp.Settings.address, value: model.server.activeURL?.host ?? "")
                if let certificate = model.server.http.certificate {
                    TVSettingsRow(
                        title: L10n.Settings.ConnectionSection.ClientCertificate.header,
                        value: certificate.displayName
                    )
                }
                if let user = model.context.hass.user?.name {
                    TVSettingsRow(title: L10n.TvApp.Settings.user, value: user)
                }
                TVSettingsRow(title: L10n.TvApp.Settings.area, value: model.area?.name ?? L10n.TvApp.Area.none) {
                    isChoosingArea = true
                }
                .padding(.top, 34)
                .fullScreenCover(isPresented: $isChoosingArea) {
                    TVAreaPickerView(groups: model.areaGroups, selection: model.currentAreaChoice) { areaId in
                        model.chooseArea(areaId)
                        isChoosingArea = false
                    }
                }
                TVSettingsRow(title: L10n.TvApp.Settings.Appearance.title, value: appearance.title) {
                    appearance = appearance.next
                }
                TVSettingsRow(
                    title: L10n.TvApp.Settings.customCards,
                    value: showsCustomCards ? L10n.TvApp.Settings.on : L10n.TvApp.Settings.off
                ) {
                    showsCustomCards.toggle()
                }
                TVSettingsRow(title: L10n.Settings.StatusSection.VersionRow.title, value: Self.version)
                TVSettingsRow(title: L10n.TvApp.Settings.signOut) {
                    isConfirming = true
                }
                .padding(.top, 34)
                .confirmationDialog(
                    L10n.TvApp.Settings.signOutConfirmation(model.server.info.name),
                    isPresented: $isConfirming,
                    titleVisibility: .visible
                ) {
                    Button(L10n.TvApp.Settings.signOut, role: .destructive) {
                        session.signOut()
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .focusSection()
        }
        .padding(.horizontal, 80)
        .padding(.vertical, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// The app's version, with its build.
    private static let version: String = {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "\(version) (\(build))"
    }()
}

#Preview {
    TVSettingsView(model: .preview)
        .environmentObject(TVSession())
}
