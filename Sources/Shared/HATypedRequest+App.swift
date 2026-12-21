import Foundation
import HAKit

public extension HATypedRequest {
    /// Executes the domain's main action (e.g., toggle for lights, turn_on for scenes).
    /// Returns nil if the domain doesn't have a main action.
    static func executeMainAction(
        domain: Domain,
        entityId: String,
        state: String = ""
    ) -> HATypedRequest<HAResponseVoid>? {
        guard let action = domain.mainAction(state: state) else { return nil }
        return HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": domain.serviceDomain,
                "service": action.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    /// Performs a `call_service` over the websocket, optionally requesting the action's response.
    ///
    /// `returnResponse` must only be `true` for actions that support a response, otherwise Home
    /// Assistant rejects the call.
    static func callService(
        domain: String,
        service: String,
        serviceData: [String: Any],
        returnResponse: Bool
    ) -> HATypedRequest<CallServiceResponse> {
        HATypedRequest<CallServiceResponse>(request: .init(
            type: "call_service",
            data: [
                "domain": domain,
                "service": service,
                "service_data": serviceData,
                "return_response": returnResponse,
            ]
        ))
    }

    /// Calls a service on `domain` targeting one entity (e.g. `climate.set_temperature`,
    /// `vacuum.start`) with the given service data.
    static func callEntityService(
        domain: Domain,
        _ service: Service,
        entityId: String,
        data: [String: Any] = [:]
    ) -> HATypedRequest<HAResponseVoid> {
        var serviceData = data
        serviceData["entity_id"] = entityId
        return HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": domain.rawValue,
                "service": service.rawValue,
                "service_data": serviceData,
            ]
        ))
    }

    static func toggleDomain(
        domain: Domain,
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": domain.rawValue,
                "service": Service.toggle.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    /// Runs the domain's main action outright — press a button, activate a scene, run a script,
    /// trigger an automation — the way a magic item's main-action behavior does from a widget tile
    /// or an app icon shortcut. `nil` for a domain whose main action is its toggle, or that has
    /// none; see `Domain.explicitMainAction`.
    ///
    /// Sent over REST, like `callServiceOverREST(domain:service:entityId:)`, because both callers
    /// usually start without a connected websocket.
    static func mainAction(domain: Domain, entityId: String) -> HATypedRequest<HAResponseVoid>? {
        guard domain.explicitMainAction != nil, let service = domain.mainAction(state: "") else { return nil }
        return callServiceOverREST(domain: domain.serviceDomain, service: service.rawValue, entityId: entityId)
    }

    /// `POST /api/services/<domain>/<service>` for one entity, which, like the websocket's
    /// `call_service`, answers once the action has run.
    ///
    /// A REST request goes out as soon as it is made, while a websocket command first waits for the
    /// socket to connect and authenticate: about a second for a widget extension woken up by a tap,
    /// and iOS ignores every other tap on that widget until the tap's intent is done.
    static func callServiceOverREST(
        domain: String,
        service: String,
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: .rest(.post, "services/\(domain)/\(service)"),
            data: ["entity_id": entityId]
        ))
    }

    static func runScript(
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": Domain.script.rawValue,
                "service": Service.turnOn.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    static func applyScene(
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": Domain.scene.rawValue,
                "service": Service.turnOn.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    static func trigger(
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": Domain.automation.rawValue,
                "service": Service.trigger.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    static func pressButton(
        domain: Domain,
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": domain.rawValue,
                "service": Service.press.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    static func lockLock(
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": Domain.lock.rawValue,
                "service": Service.lock.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    static func unlockLock(
        entityId: String
    ) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(request: .init(
            type: "call_service",
            data: [
                "domain": Domain.lock.rawValue,
                "service": Service.unlock.rawValue,
                "target": [
                    "entity_id": entityId,
                ],
            ]
        ))
    }

    static func configAreasRegistry() -> HATypedRequest<[HAAreasRegistryResponse]> {
        HATypedRequest<[HAAreasRegistryResponse]>(request: .init(
            type: "config/area_registry/list"
        ))
    }

    static func configFloorRegistry() -> HATypedRequest<[HAFloorRegistryResponse]> {
        HATypedRequest<[HAFloorRegistryResponse]>(request: .init(
            type: "config/floor_registry/list"
        ))
    }

    static func configDeviceRegistryList() -> HATypedRequest<[DeviceRegistryEntry]> {
        HATypedRequest<[DeviceRegistryEntry]>(request: .init(
            type: "config/device_registry/list"
        ))
    }

    static func fetchCurrentUser() -> HATypedRequest<HAResponseCurrentUser> {
        HATypedRequest<HAResponseCurrentUser>.currentUser()
    }

    static func fetchStates() -> HATypedRequest<[HAEntity]> {
        HATypedRequest<[HAEntity]>(request: .init(
            type: .rest(.get, "states")
        ))
    }

    static func configEntityRegistryListForDisplay() -> HATypedRequest<EntityRegistryListForDisplay> {
        HATypedRequest<EntityRegistryListForDisplay>(request: .init(
            type: .webSocket("config/entity_registry/list_for_display")
        ))
    }

    static func calendarRegistryColors(entityIds: [String]) -> HATypedRequest<HACalendarRegistryColors> {
        HATypedRequest<HACalendarRegistryColors>(request: .init(
            type: .webSocket("config/entity_registry/get_entries"),
            data: ["entity_ids": entityIds]
        ))
    }

    /// The areas a vacuum has segments mapped to, read from its entity registry entry — the
    /// display listing omits the per-domain `options` this lives in. WebSocket only.
    static func vacuumAreaMapping(entityId: String) -> HATypedRequest<VacuumAreaMapping> {
        HATypedRequest<VacuumAreaMapping>(request: .init(
            type: .webSocket("config/entity_registry/get"),
            data: ["entity_id": entityId]
        ))
    }

    /// Without a `limit` core returns its default of 8 entities. Only send one to servers at
    /// `Version.usagePredictionCommonControlLimit` or later; older ones reject the key.
    static func usagePredictionCommonControl(limit: Int? = nil) -> HATypedRequest<HAUsagePredictionCommonControl> {
        HATypedRequest<HAUsagePredictionCommonControl>(request: .init(
            type: .webSocket("usage_prediction/common_control"),
            data: limit.map { ["limit": $0] } ?? [:]
        ))
    }

    static func frontendGetIcons(category: String) -> HATypedRequest<EntityComponentIconsResponse> {
        HATypedRequest<EntityComponentIconsResponse>(request: .init(
            type: .webSocket("frontend/get_icons"),
            data: ["category": category]
        ))
    }

    static func getItemFromTodoList(listId: String) -> HATypedRequest<TodoListRawResponse> {
        HATypedRequest<TodoListRawResponse>(
            request:
            .init(
                type: .rest(
                    .post, "services/todo/get_items"
                ), data: [
                    "entity_id": listId,
                ],
                queryItems: [
                    .init(name: "return_response", value: "true"),
                ],
                shouldRetry: true
            )
        )
    }

    /// Adds an item to a todo list. `dueDate` is `yyyy-MM-dd`, `dueDateTime` is an ISO8601
    /// datetime; pass at most one of them.
    static func addTodoItem(
        listId: String,
        summary: String,
        description: String? = nil,
        dueDate: String? = nil,
        dueDateTime: String? = nil
    ) -> HATypedRequest<HAResponseVoid> {
        var data: [String: Any] = [
            "entity_id": listId,
            "item": summary,
        ]
        if let description {
            data["description"] = description
        }
        if let dueDate {
            data["due_date"] = dueDate
        } else if let dueDateTime {
            data["due_datetime"] = dueDateTime
        }
        return HATypedRequest<HAResponseVoid>(
            request: .init(
                type: .rest(.post, "services/todo/add_item"),
                data: data
            )
        )
    }

    /// Updates a todo item identified by its `uid`. Only the provided fields are sent; a nil due
    /// date is left untouched (the todo services offer no way to clear it).
    static func updateTodoItem(
        listId: String,
        itemId: String,
        rename: String,
        status: String,
        description: String? = nil,
        dueDate: String? = nil,
        dueDateTime: String? = nil
    ) -> HATypedRequest<HAResponseVoid> {
        var data: [String: Any] = [
            "entity_id": listId,
            "item": itemId,
            "rename": rename,
            "status": status,
        ]
        if let description {
            data["description"] = description
        }
        if let dueDate {
            data["due_date"] = dueDate
        } else if let dueDateTime {
            data["due_datetime"] = dueDateTime
        }
        return HATypedRequest<HAResponseVoid>(
            request: .init(
                type: .rest(.post, "services/todo/update_item"),
                data: data
            )
        )
    }

    static func removeTodoItem(listId: String, itemId: String) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(
            request: .init(
                type: .rest(.post, "services/todo/remove_item"),
                data: [
                    "entity_id": listId,
                    "item": itemId,
                ]
            )
        )
    }

    static func completeTodoItem(listId: String, itemId: String) -> HATypedRequest<HAResponseVoid> {
        HATypedRequest<HAResponseVoid>(
            request:
            .init(
                type: .rest(
                    .post, "services/todo/update_item"
                ), data: [
                    "entity_id": listId,
                    "item": itemId,
                    "status": "completed",
                ]
            )
        )
    }
}
