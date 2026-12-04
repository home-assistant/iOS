import Foundation
import Shared

extension LiveActivityPayloadField {
    static let tag = LiveActivityPayloadField(
        name: "tag",
        key: "tag",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.Tag.summary,
        discussion: L10n.LiveActivity.Reference.Field.Tag.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          message: "Rinsing"
          title: "Washing Machine"
          data:
            tag: washing-machine
            live_update: true
        """
    )

    static let liveUpdate = LiveActivityPayloadField(
        name: "live_update",
        key: "live_update",
        valueType: "boolean",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.LiveUpdate.summary,
        discussion: L10n.LiveActivity.Reference.Field.LiveUpdate.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          message: "Dishwasher started"
          title: "Dishwasher"
          data:
            tag: dishwasher
            live_update: true
        """
    )

    static let title = LiveActivityPayloadField(
        name: "title",
        key: "title",
        valueType: "string",
        placement: .notification,
        summary: L10n.LiveActivity.Reference.Field.Title.summary,
        discussion: L10n.LiveActivity.Reference.Field.Title.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Front Door"
          message: "Unlocked by Alex"
          data:
            tag: front-door
            live_update: true
        """
    )

    static let message = LiveActivityPayloadField(
        name: "message",
        key: "message",
        valueType: "string",
        placement: .notification,
        summary: L10n.LiveActivity.Reference.Field.Message.summary,
        discussion: L10n.LiveActivity.Reference.Field.Message.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Package Delivery"
          message: "Out for delivery, arriving by 5 PM"
          data:
            tag: package
            live_update: true
        """
    )

    static let criticalText = LiveActivityPayloadField(
        name: "critical_text",
        key: "critical_text",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.CriticalText.summary,
        discussion: L10n.LiveActivity.Reference.Field.CriticalText.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "EV Charging"
          message: "Charging at 11 kW"
          data:
            tag: ev-charging
            live_update: true
            critical_text: "62%"
        """
    )

    static let chronometer = LiveActivityPayloadField(
        name: "chronometer",
        key: "chronometer",
        valueType: "boolean",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.Chronometer.summary,
        discussion: L10n.LiveActivity.Reference.Field.Chronometer.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Oven Timer"
          message: "Pizza in the oven"
          data:
            tag: oven-timer
            live_update: true
            chronometer: true
            when: 2700
            when_relative: true
        """
    )

    static let when = LiveActivityPayloadField(
        name: "when",
        key: "when",
        valueType: "number",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.When.summary,
        discussion: L10n.LiveActivity.Reference.Field.When.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Garage Door"
          message: "Open since it was last closed"
          data:
            tag: garage-door
            live_update: true
            chronometer: true
            when: "{{ as_timestamp(states.cover.garage_door.last_changed) | int }}"
        """
    )

    static let whenRelative = LiveActivityPayloadField(
        name: "when_relative",
        key: "when_relative",
        valueType: "boolean",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.WhenRelative.summary,
        discussion: L10n.LiveActivity.Reference.Field.WhenRelative.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Washing Machine"
          message: "Running"
          data:
            tag: washing-machine
            live_update: true
            chronometer: true
            when: -600
            when_relative: true
        """
    )

    static let timerStart = LiveActivityPayloadField(
        name: "timer_start",
        key: "timer_start",
        valueType: "number",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.TimerStart.summary,
        discussion: L10n.LiveActivity.Reference.Field.TimerStart.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Workout"
          message: "Halfway there"
          data:
            tag: workout
            live_update: true
            chronometer: true
            when: 1796408400
            timer_start: 1796407200
            progress_bar_direction: increasing
        """
    )

    static let progress = LiveActivityPayloadField(
        name: "progress",
        key: "progress",
        valueType: "integer",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.Progress.summary,
        discussion: L10n.LiveActivity.Reference.Field.Progress.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Backup"
          message: "Copying files"
          data:
            tag: backup
            live_update: true
            progress: 45
            progress_max: 100
        """
    )

    static let progressMax = LiveActivityPayloadField(
        name: "progress_max",
        key: "progress_max",
        valueType: "integer",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.ProgressMax.summary,
        discussion: L10n.LiveActivity.Reference.Field.ProgressMax.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "3D Printer"
          message: "Layer 120 of 480"
          data:
            tag: printer
            live_update: true
            progress: 120
            progress_max: 480
        """
    )

    static let progressBarColor = LiveActivityPayloadField(
        name: "progress_bar_color",
        key: "progress_bar_color",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.ProgressBarColor.summary,
        discussion: L10n.LiveActivity.Reference.Field.ProgressBarColor.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Oven Timer"
          message: "Pizza in the oven"
          data:
            tag: oven-timer
            live_update: true
            chronometer: true
            when: 2700
            when_relative: true
            progress_bar_color: "#F44336"
        """
    )

    static let progressBarDirection = LiveActivityPayloadField(
        name: "progress_bar_direction",
        key: "progress_bar_direction",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.ProgressBarDirection.summary,
        discussion: L10n.LiveActivity.Reference.Field.ProgressBarDirection.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Workout"
          message: "Session in progress"
          data:
            tag: workout
            live_update: true
            chronometer: true
            when: 1200
            when_relative: true
            progress_bar_direction: increasing
        """
    )

    static let notificationIcon = LiveActivityPayloadField(
        name: "notification_icon",
        key: "notification_icon",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.NotificationIcon.summary,
        discussion: L10n.LiveActivity.Reference.Field.NotificationIcon.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Washing Machine"
          message: "Rinsing"
          data:
            tag: washing-machine
            live_update: true
            notification_icon: "mdi:washing-machine"
        """
    )

    static let notificationIconColor = LiveActivityPayloadField(
        name: "notification_icon_color",
        key: "notification_icon_color",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.NotificationIconColor.summary,
        discussion: L10n.LiveActivity.Reference.Field.NotificationIconColor.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Washing Machine"
          message: "Rinsing"
          data:
            tag: washing-machine
            live_update: true
            notification_icon: "mdi:washing-machine"
            notification_icon_color: "#2196F3"
        """
    )

    static let backgroundColor = LiveActivityPayloadField(
        name: "background_color",
        key: "background_color",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.BackgroundColor.summary,
        discussion: L10n.LiveActivity.Reference.Field.BackgroundColor.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Security"
          message: "All doors locked"
          data:
            tag: security
            live_update: true
            background_color: "#101820"
            text_color: "#FFFFFF"
        """
    )

    static let textColor = LiveActivityPayloadField(
        name: "text_color",
        key: "text_color",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.TextColor.summary,
        discussion: L10n.LiveActivity.Reference.Field.TextColor.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Security"
          message: "Motion in the backyard"
          data:
            tag: security
            live_update: true
            background_color: "#FFF3E0"
            text_color: "#E65100"
        """
    )

    static let url = LiveActivityPayloadField(
        name: "url",
        key: "url",
        valueType: "string",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.Url.summary,
        discussion: L10n.LiveActivity.Reference.Field.Url.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Front Door"
          message: "Someone is at the door"
          data:
            tag: front-door
            live_update: true
            url: "/lovelace/cameras"
        """
    )

    static let silent = LiveActivityPayloadField(
        name: "silent",
        key: "silent",
        valueType: "boolean",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.Silent.summary,
        discussion: L10n.LiveActivity.Reference.Field.Silent.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Washing Machine"
          message: "Spinning"
          data:
            tag: washing-machine
            live_update: true
            silent: true
        """
    )

    static let relevanceScore = LiveActivityPayloadField(
        name: "relevance_score",
        key: "relevance_score",
        valueType: "number",
        placement: .data,
        summary: L10n.LiveActivity.Reference.Field.RelevanceScore.summary,
        discussion: L10n.LiveActivity.Reference.Field.RelevanceScore.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          title: "Security Alarm"
          message: "Arming in 60 seconds"
          data:
            tag: alarm
            live_update: true
            relevance_score: 1.0
        """
    )

    static let clearNotification = LiveActivityPayloadField(
        name: "clear_notification",
        key: "message",
        valueType: "clear_notification",
        placement: .notification,
        summary: L10n.LiveActivity.Reference.Field.ClearNotification.summary,
        discussion: L10n.LiveActivity.Reference.Field.ClearNotification.discussion,
        example: """
        action: notify.mobile_app_<your_device>
        data:
          message: clear_notification
          data:
            tag: washing-machine
        """
    )
}
