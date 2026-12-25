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
        #expect(strings.editItem("Kitchen") == Words.editItem("Kitchen"))
        #expect(strings.areaDeleteTitle("Kitchen").contains("Kitchen"))
        #expect(strings.labelDeleteText("Night").contains("Night"))
        #expect(strings.tagDeleteText("Door").contains("Door"))
        #expect(strings.tagQRCode("Door") == Words.tagQrCode("Door"))
        #expect(strings.personDeleteTitle("Anna").contains("Anna"))
        #expect(strings.personDeleteUserText("Anna").contains("Anna"))
        #expect(strings.userDeleteTitle("Anna").contains("Anna"))
        #expect(strings.cancel == Words.cancel)
        #expect(strings.areasTitle == Words.areasTitle)
        #expect(strings.pictureTooLarge("picture.png") == Words.pictureTooLarge("picture.png"))
        #expect(strings.pictureTooLarge("picture.png").contains("picture.png"))
    }

    @Test func everyColourScopeAndGroupHasItsName() {
        for color in RegistriesThemeColor.palette {
            #expect(!strings.colorName(color).isEmpty, "\(color)")
        }
        #expect(strings.colorName(.deepPurple) == Words.ColorName.deepPurple)
        #expect(strings.colorName(.unknown).isEmpty)
        #expect(Set(RegistriesThemeColor.palette.map(strings.colorName)).count == RegistriesThemeColor.palette.count)
        #expect(ConfigCategoryScope.allCases.map(strings.categoryScope) == [
            Words.CategoryScope.automation, Words.CategoryScope.scene, Words.CategoryScope.script,
            Words.CategoryScope.helpers,
        ])
        #expect(strings.userGroup(.admin) == Words.UserGroup.admin)
        #expect(strings.userGroup(.users) == Words.UserGroup.users)
        #expect(strings.userGroup(.readOnly) == Words.UserGroup.readOnly)
        #expect(strings.userGroup(.unknown).isEmpty)
    }

    @Test func theHelpersWords() {
        let helpers = strings.helpers
        #expect(Set(HelperDomain.allCases.map(helpers.typeName)).count == HelperDomain.allCases.count)
        #expect(helpers.typeName(.inputBoolean) == Words.Helpers.TypeName.inputBoolean)
        #expect(helpers.createPlatform("Timer").contains("Timer"))
        #expect(helpers.deleteConfirmText("Away").contains("Away"))
        // The integration is named twice in the sentence, from the one name.
        #expect(helpers.platformNotLoaded("timer").components(separatedBy: "timer").count == 3)
        #expect(helpers.errorSavingEntity("boom").contains("boom"))
        #expect(helpers.confirmNew("Hue").contains("Hue"))
        #expect(
            helpers.scheduleBlockLabel("Monday", "08:00", "09:00") == Words.Helpers
                .scheduleBlockLabel("Monday", "08:00", "09:00")
        )
        #expect(helpers.scheduleBlockLabelWithData("Monday", "08:00", "09:00").contains("09:00"))
        #expect(helpers.scheduleDayOptions("Monday").contains("Monday"))
        #expect(helpers.scheduleCopyDayTitle("Monday").contains("Monday"))
        #expect(helpers.scheduleErrorOverlap("Monday").contains("Monday"))
    }

    @Test func aDevicesWords() {
        let devices = strings.devices
        #expect(devices.typeName(true) == Words.Devices.TypeName.service)
        #expect(devices.typeName(false) == Words.Devices.TypeName.device)
        #expect(devices.unnamedDevice("device").contains("device"))
        #expect(devices.relatedNone("device") == Words.Devices.relatedNone("device"))
        #expect(devices.relatedNone("device").contains("device"))
        #expect(devices.downloadDiagnosticsIntegration("Hue").contains("Hue"))
        #expect(devices.deleteDeviceIntegration("Hue").contains("Hue"))
        #expect(devices.confirmDeleteIntegration("Hue").contains("Hue"))
        #expect(devices.enabledLabel("device").contains("device"))
        #expect(devices.enabledCause("device", "User") == Words.Devices.enabledCause("device", "User"))
        #expect(devices.disabledBy(.user) == Words.Devices.DisabledBy.user)
        #expect(devices.disabledBy(.integration) == Words.Devices.DisabledBy.integration)
        #expect(devices.disabledBy(.configEntry) == Words.Devices.DisabledBy.configEntry)
        #expect(devices.disabledBy(.device) == Words.Devices.DisabledBy.device)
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
        #expect(entries.action(.reload) == Words.Entries.Action.reload)
        #expect(entries.disableConfirmTitle("Hue").contains("Hue"))
        #expect(entries.deleteConfirmTitle("Hue").contains("Hue"))
        #expect(entries.systemOptionsTitle("Hue").contains("Hue"))
        #expect(entries.enableNewEntitiesDescription("Hue").contains("Hue"))
        #expect(entries.enablePollingDescription("Hue").contains("Hue"))
    }

    @Test func anEntitysWords() {
        let entities = strings.entities
        #expect(entities.noUniqueId("light.a", "FAQ") == Words.Entities.noUniqueId("light.a", "FAQ"))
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
        #expect(entities.disabledByName(.user) == Words.Entities.DisabledByName.user)
        #expect(entities.disabledByName(.integration) == Words.Entities.DisabledByName.integration)
        #expect(entities.disabledByName(.configEntry) == Words.Entities.DisabledByName.configEntry)
        #expect(entities.disabledByName(.device) == Words.Entities.DisabledByName.device)
        #expect(entities.disabledByName(.unknown) == RegistryDisabler.unknown.rawValue)
        #expect(entities.hiddenByName(.user) == Words.Entities.HiddenByName.user)
        #expect(entities.hiddenByName(.integration) == Words.Entities.HiddenByName.integration)
        #expect(entities.hiddenByName(.device) == Words.Entities.HiddenByName.device)
        #expect(entities.hiddenByName(.unknown) == RegistriesEntityHider.unknown.rawValue)
        #expect(entities.assistantName(.assist) == Words.Entities.AssistantName.assist)
        #expect(entities.assistantName(.alexa) == Words.Entities.AssistantName.alexa)
        #expect(entities.assistantName(.googleAssistant) == Words.Entities.AssistantName.googleAssistant)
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
        #expect(count(.automation, 1) == Words.Entities.ConfirmDeleteCount.Automation.one(1))
        #expect(count(.scene, 3) == Words.Entities.ConfirmDeleteCount.Scene.other(3))
        #expect(count(.unknown, 3).isEmpty)
    }
}
