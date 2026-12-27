import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the registries' pages say in the app's language, where they name something, count
/// something or are one of a fixed set.
struct RegistriesStringsAppTests {
    private let strings = RegistriesStrings.app
    private typealias Words = L10n.NativeHome.Registries

    @Test func whatIsNamedIsInTheSentence() {
        #expect(
            strings.editItem("Kitchen") == FrontendStrings
                .format(FrontendStrings.uiCommonEditItem, ["name": "Kitchen"])
        )
        #expect(strings.areaDeleteTitle("Kitchen").contains("Kitchen"))
        #expect(strings.labelDeleteText("Night").contains("Night"))
        #expect(strings.tagDeleteText("Door").contains("Door"))
        #expect(
            strings.tagQRCode("Door") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigTagQrCodeImage, ["name": "Door"])
        )
        #expect(strings.personDeleteTitle("Anna").contains("Anna"))
        #expect(strings.personDeleteUserText("Anna").contains("Anna"))
        #expect(strings.userDeleteTitle("Anna").contains("Anna"))
        #expect(strings.cancel == FrontendStrings.uiPanelConfigCloudLoginCancel)
        #expect(strings.areasTitle == FrontendStrings.uiPanelConfigFloorsEditorAreasSection)
        #expect(
            strings.pictureTooLarge("picture.png") == FrontendStrings
                .format(FrontendStrings.uiCommonUploadImageTooLarge, ["name": "picture.png"])
        )
        #expect(strings.pictureTooLarge("picture.png").contains("picture.png"))
    }

    @Test func everyColourScopeAndGroupHasItsName() {
        for color in RegistriesThemeColor.palette {
            #expect(!strings.colorName(color).isEmpty, "\(color)")
        }
        #expect(strings.colorName(.deepPurple) == FrontendStrings.uiComponentsColorPickerColorsDeepPurple)
        #expect(strings.colorName(.unknown).isEmpty)
        #expect(Set(RegistriesThemeColor.palette.map(strings.colorName)).count == RegistriesThemeColor.palette.count)
        #expect(ConfigCategoryScope.allCases.map(strings.categoryScope) == [
            FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingAutomation,
            FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingScene,
            FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingScript,
            FrontendStrings.uiPanelConfigAutomationEditorHelpers,
        ])
        #expect(strings.userGroup(.admin) == FrontendStrings.groupsSystemAdmin)
        #expect(strings.userGroup(.users) == FrontendStrings.uiPanelConfigUsersCaption)
        #expect(strings.userGroup(.readOnly) == FrontendStrings.groupsSystemReadOnly)
        #expect(strings.userGroup(.unknown).isEmpty)
    }

    @Test func theHelpersWords() {
        let helpers = strings.helpers
        #expect(Set(HelperDomain.allCases.map(helpers.typeName)).count == HelperDomain.allCases.count)
        #expect(helpers.typeName(.inputBoolean) == FrontendStrings.uiPanelConfigHelpersTypesInputBoolean)
        #expect(helpers.createPlatform("Timer").contains("Timer"))
        #expect(helpers.deleteConfirmText("Away").contains("Away"))
        // The integration is named twice in the sentence, from the one name.
        #expect(helpers.platformNotLoaded("timer").components(separatedBy: "timer").count == 3)
        #expect(helpers.errorSavingEntity("boom").contains("boom"))
        #expect(helpers.confirmNew("Hue").contains("Hue"))
        #expect(
            helpers.scheduleBlockLabel("Monday", "08:00", "09:00") == FrontendStrings
                .format(
                    FrontendStrings.uiDialogsHelperSettingsScheduleBlockLabel,
                    ["day": "Monday", "from": "08:00", "to": "09:00"]
                )
        )
        #expect(helpers.scheduleBlockLabelWithData("Monday", "08:00", "09:00").contains("09:00"))
        #expect(helpers.scheduleDayOptions("Monday").contains("Monday"))
        #expect(helpers.scheduleCopyDayTitle("Monday").contains("Monday"))
        #expect(helpers.scheduleErrorOverlap("Monday").contains("Monday"))
    }

    @Test func aDevicesWords() {
        let devices = strings.devices
        #expect(devices.typeName(true) == FrontendStrings.uiPanelConfigDevicesTypeService)
        #expect(devices.typeName(false) == FrontendStrings.uiPanelConfigDevicesTypeDevice)
        #expect(devices.unnamedDevice("device").contains("device"))
        #expect(devices.relatedNone("device") == Words.Devices.relatedNone("device"))
        #expect(devices.relatedNone("device").contains("device"))
        #expect(devices.downloadDiagnosticsIntegration("Hue").contains("Hue"))
        #expect(devices.deleteDeviceIntegration("Hue").contains("Hue"))
        #expect(devices.confirmDeleteIntegration("Hue").contains("Hue"))
        #expect(devices.enabledLabel("device").contains("device"))
        #expect(
            devices.enabledCause("device", "User") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigDevicesEnabledCause, ["type": "device", "cause": "User"])
        )
        #expect(devices.disabledBy(.user) == FrontendStrings.uiPanelConfigToolsTabsActionHistoryUser)
        #expect(devices.disabledBy(.integration) == FrontendStrings.uiPanelConfigDevicesDataTableIntegration)
        #expect(devices.disabledBy(.configEntry) == FrontendStrings.configEntryDisabledByConfigEntry)
        #expect(devices.disabledBy(.device) == FrontendStrings.uiPanelConfigDevicesDataTableDevice)
        #expect(devices.disabledBy(.hass) == RegistryDisabler.hass.rawValue)
        #expect(devices.confirmDisableEntryMessage("Hue").contains("Hue"))
        #expect(devices.addToTitle("Lamp").contains("Lamp"))
        #expect(devices.addToOption(.automationAction) == devices.addToOption(.scriptAction))
        #expect(Set(RegistriesDeviceAddTo.allCases.map(devices.addToOption)).count == 4)
        #expect(Set(RegistriesDeviceAutomationKind.allCases.map(devices.noAutomations)).count == 3)
    }

    @Test func anEntrysWords() {
        let entries = strings.entries
        #expect(
            Set(RegistriesConfigEntryAction.allCases.map(entries.action)).count
                == RegistriesConfigEntryAction.allCases.count
        )
        #expect(entries.action(.reload) == FrontendStrings.uiPanelConfigIntegrationsConfigEntryReload)
        #expect(entries.disableConfirmTitle("Hue").contains("Hue"))
        #expect(entries.deleteConfirmTitle("Hue").contains("Hue"))
        #expect(entries.systemOptionsTitle("Hue").contains("Hue"))
        #expect(entries.enableNewEntitiesDescription("Hue").contains("Hue"))
        #expect(entries.enablePollingDescription("Hue").contains("Hue"))
    }

    @Test func anEntitysWords() {
        let entities = strings.entities
        #expect(
            entities.noUniqueId("light.a", "FAQ") == FrontendStrings
                .format(FrontendStrings.uiDialogsEntityRegistryNoUniqueId, ["entity_id": "light.a", "faq_link": "FAQ"])
        )
        #expect(entities.mainEntity("Lamp").contains("Lamp"))
        #expect(entities.precisionDefault("0.1").contains("0.1"))
        #expect(entities.typeDefault("Door").contains("Door"))
        #expect(entities.domainName("binary_sensor") == Words.Entities.DomainName.binarySensor)
        #expect(entities.domainName("cover") == Words.Entities.DomainName.cover)
        #expect(entities.domainName("switch") == Words.Entities.DomainName.switch)
        #expect(entities.domainName("made_up") == "made_up")
        #expect(entities.enabledCause("User").contains("User"))
        #expect(entities.hiddenCause("User").contains("User"))
        #expect(entities.enabledDelayConfirm(30).contains("30"))
        #expect(entities.confirmDelete("Lamp").contains("Lamp"))
        #expect(entities.confirmDeleteRelated("1 scene").contains("1 scene"))
        #expect(entities.useDeviceAreaConfirmText("Kitchen").contains("Kitchen"))
        #expect(entities.useDeviceAreaRequired("change it").contains("change it"))
        #expect(entities.changeDeviceSettings("change it").contains("change it"))
        #expect(entities.configureState("Hue").contains("Hue"))
        #expect(entities.configureStateSecondary("Hue").contains("Hue"))
        #expect(entities.aliasesNoUniqueId("FAQ").contains("FAQ"))
        #expect(entities.disabledByName(.user) == FrontendStrings.uiPanelConfigToolsTabsActionHistoryUser)
        #expect(entities.disabledByName(.integration) == FrontendStrings.uiPanelConfigEntitiesPickerHeadersIntegration)
        #expect(entities.disabledByName(.configEntry) == FrontendStrings.configEntryDisabledByConfigEntry)
        #expect(entities.disabledByName(.device) == FrontendStrings.uiPanelConfigEntitiesPickerHeadersDevice)
        #expect(entities.disabledByName(.unknown) == RegistryDisabler.unknown.rawValue)
        #expect(entities.hiddenByName(.user) == FrontendStrings.uiPanelConfigToolsTabsActionHistoryUser)
        #expect(entities.hiddenByName(.integration) == FrontendStrings.uiPanelConfigEntitiesPickerHeadersIntegration)
        #expect(entities.hiddenByName(.device) == FrontendStrings.uiPanelConfigEntitiesPickerHeadersDevice)
        #expect(entities.hiddenByName(.unknown) == RegistriesEntityHider.unknown.rawValue)
        #expect(entities.assistantName(.assist) == FrontendStrings.uiPanelConfigCloudAccountAssistCardTitle)
        #expect(entities.assistantName(.alexa) == FrontendStrings.uiPanelConfigCloudAccountOnboardingAlexaName)
        #expect(
            entities.assistantName(.googleAssistant) == FrontendStrings
                .uiPanelConfigCloudAccountOnboardingGoogleName
        )
        #expect(entities.assistantName(.unknown) == VoiceAssistant.unknown.rawValue)
        // The app has no words for the classes: `NativeHomeWords` takes the server's.
        #expect(entities.deviceClassName("cover", "garage") == "Garage door")
    }

    @Test func whatAnEntityIsPartOfIsCounted() {
        let count = strings.entities.confirmDeleteCount
        for domain in [RegistriesEntityRelatedDomain.automation, .script, .group, .scene] {
            #expect(count(domain, 1) != count(domain, 2))
            #expect(count(domain, 2).contains("2"))
        }
        #expect(count(.automation, 1) == FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteCountAutomation,
            ["count": 1]
        ))
        #expect(count(.scene, 3) == FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteCountScene,
            ["count": 3]
        ))
        #expect(count(.unknown, 3).isEmpty)
    }
}
