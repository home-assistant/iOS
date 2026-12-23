import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension RegistriesServerRequest {
    /// One of every request the registries' pages make over the WebSocket, each kind of helper and
    /// of device automation among them.
    static var webSocketSamples: [RegistriesServerRequest] {
        let named: [String: HADashboardValue] = ["name": "Name"]
        var samples: [RegistriesServerRequest] = [
            .createArea(values: named), .updateArea(areaId: "a", changes: named), .deleteArea(areaId: "a"),
            .reorderAreas(areaIds: ["a", "b"]), .createFloor(values: named),
            .updateFloor(floorId: "f", changes: named), .deleteFloor(floorId: "f"), .reorderFloors(floorIds: ["f"]),
            .createLabel(values: named), .updateLabel(labelId: "l", changes: named), .deleteLabel(labelId: "l"),
            .createCategory(scope: .automation, values: named),
            .updateCategory(scope: .scene, categoryId: "c", changes: named),
            .deleteCategory(scope: .helpers, categoryId: "c"),
            .createTag(tagId: "t", values: named), .updateTag(tagId: "t", changes: named), .deleteTag(tagId: "t"),
            .createPerson(values: named), .updatePerson(personId: "p", changes: named), .deletePerson(personId: "p"),
            .createZone(values: named), .updateZone(zoneId: "z", changes: named), .deleteZone(zoneId: "z"),
            .updateHomeZone(latitude: 52.1, longitude: 4.3, radius: 100),
            .createUser(name: "Ada", groupIds: ["system-users"], isLocalOnly: false),
            .updateUser(userId: "u", changes: named), .deleteUser(userId: "u"),
            .createCredentials(userId: "u", username: "ada", password: "hunter2-password"),
            .adminChangePassword(userId: "u", password: "hunter2-password"),
            .adminChangeUsername(userId: "u", username: "ada"),
            .updateDevice(deviceId: "d", changes: ["name_by_user": "Lamp"]), .removeDevice(deviceId: "d"),
            .linkedDevices(deviceId: "d"),
            .entity(entityId: "light.a"), .updateEntity(entityId: "light.a", changes: named),
            .removeEntity(entityId: "light.a"), .automaticEntityIds(entityIds: ["light.a"]),
            .exposeEntities(assistants: ["conversation"], entityIds: ["light.a"], shouldExpose: true),
            .configEntry(entryId: "e"), .updateConfigEntry(entryId: "e", changes: ["title": "Hue"]),
            .disableConfigEntry(entryId: "e"), .enableConfigEntry(entryId: "e"), .subentries(entryId: "e"),
            .updateSubentry(entryId: "e", subentryId: "s", changes: ["title": "Sub"]),
            .deleteSubentry(entryId: "e", subentryId: "s"), .diagnosticsHandlers, .diagnosticsHandler(domain: "hue"),
            .signPath(path: RegistriesServerRequest.diagnosticsPath(entryId: "01JENTRY", deviceId: "dev-1")),
            .manifest(integration: "hue"), .logInfo,
            .setIntegrationLogLevel(integration: "hue", level: "debug", persistence: "once"),
            .applicationCredentials, .applicationCredentialsConfig,
            .applicationCredentialsConfigEntry(entryId: "e"),
            .createApplicationCredential(domain: "nest", clientId: "id", clientSecret: "s3cret-value", name: "Nest"),
            .deleteApplicationCredential(id: "nest_id"), .deleteImage(imageId: "i"),
        ]
        samples += RegistriesDeviceAutomationKind.allCases.map { .deviceAutomations($0, deviceId: "d") }
        for domain in HelperDomain.allCases {
            samples += [
                .helpers(domain), .createHelper(domain, values: named),
                .updateHelper(domain, id: "h", changes: named), .deleteHelper(domain, id: "h"),
            ]
        }
        return samples
    }

    /// The requests that go over the server's REST API.
    static var restSamples: [RegistriesServerRequest] {
        [
            .deleteConfigEntry(entryId: "01JENTRY"), .reloadConfigEntry(entryId: "01JENTRY"),
            .uploadImage(data: Data([0x89, 0x50, 0x4E, 0x47]), fileName: "picture.png", contentType: "image/png"),
        ]
    }

    /// The requests whose fields carry a password or a client secret.
    var carriesSecret: Bool {
        switch self {
        case .createCredentials, .adminChangePassword, .createApplicationCredential: true
        default: false
        }
    }
}
