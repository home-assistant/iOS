import Foundation

/// The traces the preview host answers with: runs of the "Morning lights" automation of
/// ``DashboardConfigPreviewFixtures``, as a server answered `trace/list` and `trace/get` (Home
/// Assistant 2026.12.3), one that finished and one its condition stopped.
public enum DashboardTracePreviewFixtures {
    /// The run that went through to its action.
    public static let finishedRunId = "24436a231004663058c052c58d0aac08"
    /// The run its condition stopped.
    public static let failedRunId = "6d369d2987cb74c0e77375297c3d600e"

    /// `trace/list`.
    public static func list(domain: AutomationsItemDomain, itemId: String) -> HADashboardValue {
        domain == .automation && itemId == "1700000000001" ? value(runsJSON) : []
    }

    /// `trace/get`.
    public static func trace(domain: AutomationsItemDomain, itemId: String, runId: String) -> HADashboardValue? {
        guard domain == .automation, itemId == "1700000000001" else {
            return nil
        }
        switch runId {
        case finishedRunId: return value(finishedJSON)
        case failedRunId: return value(failedJSON)
        default: return nil
        }
    }

    /// `trace/contexts`.
    public static let contexts: HADashboardValue = value(contextsJSON)

    private static func value(_ json: String) -> HADashboardValue {
        (try? HADashboardValue(json: Data(json.utf8))) ?? .null
    }

    private static let runsJSON = #"""
    [
     {
      "last_step": "action/0",
      "run_id": "56e988fe4a93394b0b38202935bd5365",
      "state": "stopped",
      "script_execution": "finished",
      "timestamp": {
       "start": "2026-12-22T00:00:00.132429+00:00",
       "finish": "2026-12-22T00:00:00.133418+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "time pattern"
     },
     {
      "last_step": "action/0",
      "run_id": "24436a231004663058c052c58d0aac08",
      "state": "stopped",
      "script_execution": "finished",
      "timestamp": {
       "start": "2026-12-22T00:15:00.134970+00:00",
       "finish": "2026-12-22T00:15:00.136197+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "time pattern"
     },
     {
      "last_step": "condition/0/entity_id/0",
      "run_id": "6d369d2987cb74c0e77375297c3d600e",
      "state": "stopped",
      "script_execution": "failed_conditions",
      "timestamp": {
       "start": "2026-12-22T00:20:00.451171+00:00",
       "finish": "2026-12-22T00:20:00.451451+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "state of binary_sensor.front_door"
     }
    ]
    """#

    private static let finishedJSON = #"""
    {
     "last_step": "action/0",
     "run_id": "24436a231004663058c052c58d0aac08",
     "state": "stopped",
     "script_execution": "finished",
     "timestamp": {
      "start": "2026-12-22T00:15:00.134970+00:00",
      "finish": "2026-12-22T00:15:00.136197+00:00"
     },
     "domain": "automation",
     "item_id": "1700000000001",
     "trigger": "time pattern",
     "trace": {
      "trigger/0": [
       {
        "path": "trigger/0",
        "timestamp": "2026-12-22T00:15:00.135043+00:00",
        "changed_variables": {
         "this": {
          "entity_id": "automation.morning_lights",
          "state": "on",
          "attributes": {
           "id": "1700000000001",
           "last_triggered": "2026-12-22T00:00:00.132540+00:00",
           "mode": "single",
           "current": 0,
           "friendly_name": "Morning lights"
          },
          "last_changed": "2026-12-21T23:49:56.923099+00:00",
          "last_reported": "2026-12-22T00:00:00.133400+00:00",
          "last_updated": "2026-12-22T00:00:00.133400+00:00",
          "context": {
           "id": "01MADGRF44QNR8JFYX4X3Q5A5B",
           "parent_id": null,
           "user_id": null
          }
         },
         "trigger": {
          "id": "0",
          "idx": "0",
          "alias": null,
          "platform": "time_pattern",
          "now": "2026-12-22T01:15:00.134610+01:00",
          "description": "time pattern"
         }
        }
       }
      ],
      "action/0": [
       {
        "path": "action/0",
        "timestamp": "2026-12-22T00:15:00.135483+00:00",
        "changed_variables": {
         "context": {
          "id": "01MADHKY16HBA5ABJKX93DC8WA",
          "parent_id": null,
          "user_id": null
         }
        },
        "result": {
         "params": {
          "domain": "switch",
          "service": "toggle",
          "service_data": {},
          "target": {
           "entity_id": [
            "switch.decorative_lights"
           ]
          }
         },
         "running_script": false
        }
       }
      ]
     },
     "config": {
      "id": "1700000000001",
      "alias": "Morning lights",
      "description": "Toggles the decorative lights every 15 minutes so the logbook and history have activity.",
      "triggers": [
       {
        "trigger": "time_pattern",
        "minutes": "/15"
       }
      ],
      "actions": [
       {
        "action": "switch.toggle",
        "target": {
         "entity_id": "switch.decorative_lights"
        }
       }
      ],
      "mode": "single"
     },
     "blueprint_inputs": null,
     "context": {
      "id": "01MADHKY16HBA5ABJKX93DC8WA",
      "parent_id": null,
      "user_id": null
     }
    }
    """#

    private static let failedJSON = #"""
    {
     "last_step": "condition/0/entity_id/0",
     "run_id": "6d369d2987cb74c0e77375297c3d600e",
     "state": "stopped",
     "script_execution": "failed_conditions",
     "timestamp": {
      "start": "2026-12-22T00:20:00.451171+00:00",
      "finish": "2026-12-22T00:20:00.451451+00:00"
     },
     "domain": "automation",
     "item_id": "1700000000001",
     "trigger": "state of binary_sensor.front_door",
     "trace": {
      "trigger/0": [
       {
        "path": "trigger/0",
        "timestamp": "2026-12-22T00:20:00.451242+00:00",
        "changed_variables": {
         "this": {
          "entity_id": "automation.morning_lights",
          "state": "on",
          "attributes": {
           "id": "1700000000001",
           "last_triggered": null,
           "mode": "single",
           "current": 0,
           "friendly_name": "Morning lights"
          },
          "last_changed": "2026-12-21T23:49:56.923236+00:00",
          "last_reported": "2026-12-21T23:49:56.923236+00:00",
          "last_updated": "2026-12-21T23:49:56.923236+00:00",
          "context": {
           "id": "01MADG621VC04F9MHZSWVR5B10",
           "parent_id": null,
           "user_id": null
          }
         },
         "trigger": {
          "id": "0",
          "idx": "0",
          "alias": null,
          "platform": "state",
          "entity_id": "binary_sensor.front_door",
          "from_state": {
           "entity_id": "binary_sensor.front_door",
           "state": "off",
           "attributes": {
            "device_class": "door",
            "friendly_name": "Front door"
           },
           "last_changed": "2026-12-22T00:12:00.451421+00:00",
           "last_reported": "2026-12-22T00:12:00.451421+00:00",
           "last_updated": "2026-12-22T00:12:00.451421+00:00",
           "context": {
            "id": "01MADHEEJ3FSTC8ZKD1PXEZ6VG",
            "parent_id": null,
            "user_id": null
           }
          },
          "to_state": {
           "entity_id": "binary_sensor.front_door",
           "state": "on",
           "attributes": {
            "device_class": "door",
            "friendly_name": "Front door"
           },
           "last_changed": "2026-12-22T00:20:00.450727+00:00",
           "last_reported": "2026-12-22T00:20:00.450727+00:00",
           "last_updated": "2026-12-22T00:20:00.450727+00:00",
           "context": {
            "id": "01MADHX3A29CZFKA6A1Q8HNHDV",
            "parent_id": null,
            "user_id": null
           }
          },
          "for": null,
          "attribute": null,
          "description": "state of binary_sensor.front_door"
         }
        }
       }
      ],
      "condition/0": [
       {
        "path": "condition/0",
        "timestamp": "2026-12-22T00:20:00.451319+00:00",
        "result": {
         "result": false
        }
       }
      ],
      "condition/0/entity_id/0": [
       {
        "path": "condition/0/entity_id/0",
        "timestamp": "2026-12-22T00:20:00.451395+00:00",
        "result": {
         "result": false,
         "state": "off",
         "wanted_state": "on"
        }
       }
      ]
     },
     "config": {
      "id": "1700000000001",
      "alias": "Morning lights",
      "triggers": [
       {
        "trigger": "state",
        "entity_id": "binary_sensor.front_door",
        "to": "on"
       }
      ],
      "conditions": [
       {
        "condition": "state",
        "entity_id": "input_boolean.vacation_mode",
        "state": "on"
       }
      ],
      "actions": [
       {
        "action": "persistent_notification.create",
        "data": {
         "title": "Front door",
         "message": "The front door opened while in vacation mode."
        }
       }
      ]
     },
     "blueprint_inputs": null,
     "context": {
      "id": "01MADHX3A3S9QBVJ2XNHYGV6N1",
      "parent_id": "01MADHX3A29CZFKA6A1Q8HNHDV",
      "user_id": null
     }
    }
    """#

    private static let contextsJSON = #"""
    {
     "01MADHKY16HBA5ABJKX93DC8WA": {
      "domain": "automation",
      "item_id": "1700000000001",
      "run_id": "24436a231004663058c052c58d0aac08"
     }
    }
    """#
}
