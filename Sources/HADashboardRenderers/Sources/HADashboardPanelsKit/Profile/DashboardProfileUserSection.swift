import HADashboardUIKit
import SwiftUI

/// Who is signed in, with the ways to change their name and picture and to log out.
struct DashboardProfileUserSection<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var model: DashboardProfileModel<Host>
    let user: ProfileUser
    @State private var isConfirmingLogOut = false
    @State private var isEditingProfile = false

    var body: some View {
        let logOutRole: ButtonRole? = model.host.isLogOutDestructive ? .destructive : nil
        Section {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(user.name)
                    .haFont(.headline)
                if user.isOwner {
                    Text(strings.profileIsOwner)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            if model.canEditProfile {
                Button(strings.profileEditProfile) {
                    // A host that uploads pictures gets the native editor.
                    if DashboardProfileSheets.editsProfile(on: model.host) {
                        isEditingProfile = true
                    } else {
                        model.host.presentUnavailable(strings.profileEditProfile)
                    }
                }
                .sheet(isPresented: $isEditingProfile) {
                    DashboardProfileSheets.profileEditor(on: model.host, user: user) {
                        await model.loadUser()
                    }
                }
            }
            Button(strings.profileLogOut, role: logOutRole) {
                isConfirmingLogOut = true
            }
            .confirmationDialog(
                strings.profileLogOutTitle,
                isPresented: $isConfirmingLogOut,
                titleVisibility: .visible
            ) {
                Button(strings.profileLogOut, role: logOutRole) {
                    model.host.logOut()
                }
                Button(strings.cancelLabel, role: .cancel) {}
            } message: {
                Text(strings.profileLogOutText)
            }
        }
    }
}

#Preview {
    List {
        DashboardProfileUserSection(
            model: DashboardProfileModel(host: DashboardPanelsPreviewHost()),
            user: ProfileUser(id: "preview", name: "Alex Johnson", isOwner: true, isAdmin: true)
        )
    }
}
