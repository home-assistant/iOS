import SFSafeSymbols
import Shared
import SwiftUI

struct AppLabsView: View {
    @ObservedObject private var appLabs = Current.appLabs
    @StateObject private var viewModel = AppLabsViewModel()
    private let injectedFeatures: [AppLabsFeature]?

    private var features: [AppLabsFeature] {
        injectedFeatures ?? AppLabsFeature.availableFeatures(in: appLabs.enabledFeatureIds)
    }

    /// Injectable so previews and tests can render the list for a device with no experimental
    /// features on offer, or with all of them, regardless of the device running them.
    init(features: [AppLabsFeature]? = nil) {
        self.injectedFeatures = features
    }

    var body: some View {
        SettingsList {
            AppleLikeListTopRowHeader(
                image: .flaskOutlineIcon,
                title: L10n.Settings.AppLabs.title,
                subtitle: L10n.Settings.AppLabs.Header.subtitle
            )

            Section {
                Label {
                    Text(L10n.Settings.AppLabs.TestflightOnly.body)
                        .font(.callout)
                        .foregroundColor(.secondary)
                } icon: {
                    Image(systemSymbol: .infoCircle)
                        .foregroundColor(.haPrimary)
                }
            }

            if features.isEmpty {
                Section {
                    Text(L10n.Settings.AppLabs.emptyState)
                        .font(.callout)
                        .foregroundColor(.secondary)
                } header: {
                    Text(L10n.Settings.AppLabs.FeaturesSection.header)
                }
            }
            ForEach(features) { feature in
                Section {
                    Toggle(isOn: .init(get: {
                        feature.isEnabled(in: appLabs.enabledFeatureIds)
                            || feature.isImplied(in: appLabs.enabledFeatureIds)
                    }, set: { newValue in
                        viewModel.setEnabled(newValue, for: feature)
                    })) {
                        Text(feature.title)
                    }
                    // A feature another one brings along is on whatever its own switch says, so
                    // the switch shows that and cannot be turned.
                    .disabled(feature.isImplied(in: appLabs.enabledFeatureIds))
                    // The alternatives the experiment is trying, for whoever has it on.
                    #if os(iOS)
                    if feature == .nativeHome, feature.isEnabled(in: appLabs.enabledFeatureIds) {
                        NavigationLink(L10n.Settings.AppLabs.NativeHome.configure) {
                            NativeHomeConfigurationView()
                        }
                    }
                    #endif
                } header: {
                    if feature == features.first {
                        Text(L10n.Settings.AppLabs.FeaturesSection.header)
                    }
                } footer: {
                    Text(feature.footer)
                }
            }
        }
        .listTopContentMargin()
        // Swiping the warning away counts as cancelling: only its confirm button turns Native Home on.
        .sheet(isPresented: $viewModel.isShowingNativeHomeWarning) {
            NativeHomeWarningView(
                onConfirm: { viewModel.confirmNativeHome() },
                onCancel: { viewModel.cancelNativeHome() }
            )
        }
    }
}

extension AppLabsView: SettingsScreenSearchable {
    static var settingsSearchEntries: [SettingsSearchEntry] {
        // Only what this device offers: a feature it does not have is not something to find.
        AppLabsFeature.availableFeatures(in: Current.appLabs.enabledFeatureIds).map { SettingsSearchEntry($0.title) }
    }
}

#Preview("Features") {
    NavigationView {
        AppLabsView(features: AppLabsFeature.allCases)
    }
}

#Preview("Empty") {
    NavigationView {
        AppLabsView(features: [])
    }
}
