import HADashboardStrategies

/// The `mockHass` of the frontend's `test/common/entity/entity_filter.test.ts`.
enum EntityFilterFixture {
    static var hass: HomeAssistantSnapshot {
        HomeAssistantSnapshot(
            states: [
                DashboardEntityState(entityId: "light.living_room", state: "on", attributes: ["device_class": "light"]),
                DashboardEntityState(entityId: "switch.kitchen", state: "off", attributes: ["device_class": "switch"]),
                DashboardEntityState(
                    entityId: "sensor.temperature",
                    state: "22.5",
                    attributes: ["device_class": "temperature"]
                ),
                DashboardEntityState(
                    entityId: "binary_sensor.motion",
                    state: "off",
                    attributes: ["device_class": "motion"]
                ),
                DashboardEntityState(entityId: "climate.thermostat", state: "heat"),
                DashboardEntityState(entityId: "media_player.tv", state: "off"),
                DashboardEntityState(entityId: "light.bedroom", state: "off", attributes: ["device_class": "light"]),
                DashboardEntityState(entityId: "switch.basement", state: "on", attributes: ["device_class": "switch"]),
                DashboardEntityState(
                    entityId: "sensor.humidity",
                    state: "45",
                    attributes: ["device_class": "humidity", "entity_category": "diagnostic"]
                ),
                DashboardEntityState(entityId: "light.no_area", state: "off", attributes: ["device_class": "light"]),
                DashboardEntityState(
                    entityId: "binary_sensor.unregistered_battery",
                    state: "off",
                    attributes: ["device_class": "battery"]
                ),
            ],
            entities: [
                DashboardEntityRegistryEntry(entityId: "light.living_room", deviceId: "device1", areaId: "living_room"),
                DashboardEntityRegistryEntry(entityId: "switch.kitchen", deviceId: "device2", areaId: "kitchen"),
                DashboardEntityRegistryEntry(
                    entityId: "sensor.temperature",
                    deviceId: "device3",
                    areaId: "living_room"
                ),
                DashboardEntityRegistryEntry(entityId: "binary_sensor.motion", deviceId: "device4", areaId: "hallway"),
                DashboardEntityRegistryEntry(
                    entityId: "climate.thermostat",
                    deviceId: "device5",
                    areaId: "living_room"
                ),
                DashboardEntityRegistryEntry(entityId: "media_player.tv", deviceId: "device6", areaId: "living_room"),
                DashboardEntityRegistryEntry(entityId: "light.bedroom", deviceId: "device7", areaId: "bedroom"),
                DashboardEntityRegistryEntry(entityId: "switch.basement", deviceId: "device8", areaId: "basement"),
                DashboardEntityRegistryEntry(
                    entityId: "sensor.humidity",
                    deviceId: "device9",
                    areaId: "living_room",
                    entityCategory: "diagnostic",
                    labels: ["climate", "monitoring"]
                ),
                DashboardEntityRegistryEntry(entityId: "light.no_area", deviceId: "device10"),
            ],
            devices: [
                DashboardDevice(id: "device1", areaId: "living_room"),
                DashboardDevice(id: "device2", areaId: "kitchen"),
                DashboardDevice(id: "device3", areaId: "living_room"),
                DashboardDevice(id: "device4", areaId: "hallway"),
                DashboardDevice(id: "device5", areaId: "living_room"),
                DashboardDevice(id: "device6", areaId: "living_room"),
                DashboardDevice(id: "device7", areaId: "bedroom"),
                DashboardDevice(id: "device8", areaId: "basement"),
                DashboardDevice(id: "device9", areaId: "living_room"),
                DashboardDevice(id: "device10"),
            ],
            areas: [
                DashboardArea(areaId: "living_room", name: "Living Room", floorId: "main_floor"),
                DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "main_floor"),
                DashboardArea(areaId: "bedroom", name: "Bedroom", floorId: "upper_floor"),
                DashboardArea(areaId: "basement", name: "Basement", floorId: "basement_floor"),
                DashboardArea(areaId: "hallway", name: "Hallway", floorId: "main_floor"),
            ],
            floors: [
                DashboardFloor(floorId: "main_floor", name: "Main Floor"),
                DashboardFloor(floorId: "upper_floor", name: "Upper Floor"),
                DashboardFloor(floorId: "basement_floor", name: "Basement Floor"),
            ]
        )
    }
}
