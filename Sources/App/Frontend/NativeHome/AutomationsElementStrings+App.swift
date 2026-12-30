import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Elements

extension AutomationsElementStrings {
    /// The triggers', conditions' and actions' words in the user's language, from the app's translations.
    static var app: AutomationsElementStrings {
        var strings = AutomationsElementStrings()
        strings.triggerTypes = [
            "calendar": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeCalendarLabel,
            "device": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeDeviceLabel,
            "event": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeEventLabel,
            "geo_location": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationLabel,
            "state": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeStateLabel,
            "homeassistant": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeHomeassistantLabel,
            "mqtt": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeMqttLabel,
            "numeric_state": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeNumericStateLabel,
            "persistent_notification": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationLabel,
            "sun": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeSunLabel,
            "conversation": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeConversationLabel,
            "tag": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTagLabel,
            "template": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeNumericStateForTypeChoicesTemplate,
            "time": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimeLabel,
            "time_pattern": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimePatternLabel,
            "webhook": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeWebhookLabel,
            "zone": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationZone,
            "list": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeListLabel,
        ]
        strings.conditionTypes = [
            "and": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeAndLabel,
            "device": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeDeviceLabel,
            "not": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeNotLabel,
            "numeric_state": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeNumericStateLabel,
            "or": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeOrLabel,
            "state": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeStateLabel,
            "sun": FrontendStrings.uiPanelConfigAutomationEditorConditionsGroupsSunLabel,
            "template": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeNumericStateForTypeChoicesTemplate,
            "time": FrontendStrings.uiPanelConfigAutomationEditorConditionsGroupsTimeLabel,
            "trigger": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeTriggerLabel,
            "zone": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationZone,
        ]
        strings.actionTypes = [
            "service": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeServiceLabel,
            "delay": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeDelayLabel,
            "wait_template": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitTemplateLabel,
            "wait_for_trigger": FrontendStrings
                .uiPanelConfigAutomationEditorActionsTypeWaitForTriggerDescriptionWaitForATrigger,
            "condition": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeConditionLabel,
            "event": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeEventLabel,
            "device_id": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeDeviceIdLabel,
            "repeat": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatLabel,
            "choose": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseLabel,
            "if": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfLabel,
            "stop": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeStopLabel,
            "sequence": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeSequenceLabel,
            "parallel": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeParallelLabel,
            "variables": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeVariablesLabel,
            "set_conversation_response": FrontendStrings
                .uiPanelConfigAutomationEditorActionsTypeSetConversationResponseLabel,
            "unknown": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeUnknownLabel,
        ]
        strings.fieldLabels = [
            "*.entity_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersGroupsEntityLabel,
            "*.attribute": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeStateAttribute,
            "*.for": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeStateFor,
            "*.value_template": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTemplateValueTemplate,
            "*.above": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeNumericStateAbove,
            "*.below": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeNumericStateBelow,
            "*.offset": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeSunOffset,
            "*.event": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationEvent,
            "*.zone": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationZone,
            "*.weekday": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimeWeekday,
            "*.timeout": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitTemplateTimeout,
            "*.continue_on_timeout": FrontendStrings
                .uiPanelConfigAutomationEditorActionsTypeWaitTemplateContinueTimeout,
            "*.device_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeDeviceLabel,
            "trigger.state.from": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeStateFrom,
            "trigger.state.to": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeStateTo,
            "trigger.time.at": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimeAt,
            "trigger.time_pattern.hours": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimePatternHours,
            "trigger.time_pattern.minutes": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimePatternMinutes,
            "trigger.time_pattern.seconds": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimePatternSeconds,
            "trigger.zone.entity_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneEntity,
            "trigger.event.event_type": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeEventEventType,
            "trigger.event.event_data": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeEventEventData,
            "trigger.webhook.webhook_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeWebhookWebhookId,
            "trigger.webhook.allowed_methods": Words.FieldLabels.triggerWebhookAllowedMethods,
            "trigger.webhook.local_only": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeWebhookLocalOnly,
            "trigger.mqtt.topic": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeMqttTopic,
            "trigger.mqtt.payload": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeMqttPayload,
            "trigger.geo_location.source": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationSource,
            "trigger.tag.tag_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTagLabel,
            "trigger.calendar.entity_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeCalendarLabel,
            "trigger.conversation.command": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeConversationLabel,
            "trigger.persistent_notification.notification_id": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationNotificationId,
            "trigger.persistent_notification.update_type": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationUpdateType,
            "condition.state.state": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeStateLabel,
            "condition.state.for": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypeNumericStateForTypeChoicesDuration,
            "condition.time.after": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeSunAfter,
            "condition.time.before": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeSunBefore,
            "condition.sun.after": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeSunAfter,
            "condition.sun.before": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeSunBefore,
            "condition.sun.after_offset": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeSunAfterOffset,
            "condition.sun.before_offset": FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeSunBeforeOffset,
            "condition.zone.entity_id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneEntity,
            "condition.trigger.id": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeDeviceTrigger,
            "action.delay.delay": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypeNumericStateForTypeChoicesDuration,
            "action.wait_template.wait_template": FrontendStrings
                .uiPanelConfigAutomationEditorActionsTypeWaitTemplateWaitTemplate,
            "action.event.event": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeGeoLocationEvent,
            "action.event.event_data": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeEventEventData,
            "action.variables.variables": Words.FieldLabels.actionVariablesVariables,
            "action.stop.stop": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeStopStop,
            "action.stop.response_variable": FrontendStrings
                .uiPanelConfigAutomationEditorActionsTypeServiceResponseVariable,
            "action.stop.error": Words.FieldLabels.actionStopError,
            "action.set_conversation_response.set_conversation_response": FrontendStrings
                .uiPanelConfigToolsTabsActionsResponse,
            "action.service.action": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeDeviceIdAction,
            "action.service.target": FrontendStrings.uiPanelConfigAutomationEditorTargets,
            "action.service.data": FrontendStrings.uiComponentsServiceControlActionData,
            "action.service.response_variable": FrontendStrings
                .uiPanelConfigAutomationEditorActionsTypeServiceResponseVariable,
            "action.repeat.type": Words.FieldLabels.actionRepeatType,
            "action.repeat.count": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatTypeCountLabel,
            "action.repeat.for_each": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatTypeForEachLabel,
        ]
        strings.optionLabels = [
            "weekday.mon": FrontendStrings.uiWeekdaysMonday,
            "weekday.tue": FrontendStrings.uiWeekdaysTuesday,
            "weekday.wed": FrontendStrings.uiWeekdaysWednesday,
            "weekday.thu": FrontendStrings.uiWeekdaysThursday,
            "weekday.fri": FrontendStrings.uiWeekdaysFriday,
            "weekday.sat": FrontendStrings.uiWeekdaysSaturday,
            "weekday.sun": FrontendStrings.uiWeekdaysSunday,
            "sun_event.sunrise": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeSunSunrise,
            "sun_event.sunset": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeSunSunset,
            "zone_event.enter": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneEnter,
            "zone_event.leave": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneLeave,
            "homeassistant_event.start": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeHomeassistantStart,
            "homeassistant_event.shutdown": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypeHomeassistantShutdown,
            "calendar_event.start": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeCalendarStart,
            "calendar_event.end": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeCalendarEnd,
            "update_type.added": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationUpdateTypesAdded,
            "update_type.removed": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationUpdateTypesRemoved,
            "update_type.current": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationUpdateTypesCurrent,
            "update_type.updated": FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationUpdateTypesUpdated,
            "repeat.count": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatCountLabel,
            "repeat.while": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatWhileLabel,
            "repeat.until": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatUntilLabel,
            "repeat.for_each": FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatForEachLabel,
            "behavior_trigger.each": FrontendStrings.uiComponentsSelectorsAutomationBehaviorTriggerOptionsEachLabel,
            "behavior_trigger.first": FrontendStrings.uiComponentsSelectorsAutomationBehaviorTriggerOptionsFirstLabel,
            "behavior_trigger.all": FrontendStrings.uiPanelConfigIntegrationsConnectionAll,
            "behavior_condition.any": FrontendStrings.uiComponentsSelectorsAutomationBehaviorConditionOptionsAnyLabel,
            "behavior_condition.all": FrontendStrings.uiPanelConfigIntegrationsConnectionAll,
        ]
        strings.timePatternHelp = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimePatternHelp
        strings.webhookIdHelp = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeWebhookWebhookIdHelper
        strings.responseVariableHelp = FrontendStrings
            .uiPanelConfigAutomationEditorActionsTypeServiceHasOptionalResponse
        strings.fromIntegrations = Words.fromIntegrations
        strings.platformTarget = FrontendStrings.uiPanelConfigAutomationEditorTargets
        strings.chooseOption = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseOption,
            ["number": $0]
        ) }
        strings.addOption = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseAddOption
        strings.removeOption = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseRemoveOption
        strings.chooseConditions = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseConditions
        strings.chooseSequence = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseSequence
        strings.chooseDefault = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseDefault
        strings.ifHeader = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfIf
        strings.thenHeader = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfThen
        strings.elseHeader = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfElse
        strings.repeatSequence = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeRepeatSequence
        strings.repeatConditions = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseConditions
        strings.triggers = FrontendStrings.uiPanelConfigAutomationEditorTriggersName
        strings.conditions = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseConditions
        strings.actions = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseSequence
        strings.onComplete = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitForTriggerOnComplete
        strings.onTimeout = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitForTriggerOnTimeout
        strings.deviceTrigger = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeDeviceTrigger
        strings.deviceCondition = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeConditionLabel
        strings.deviceAction = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeDeviceIdAction
        strings.deviceOffersNone = Words.deviceOffersNone
        strings.deviceRequired = FrontendStrings.uiPanelConfigAutomationEditorErrorsDeviceRequired
        strings.stateChanged = { entity, from, to, period in
            var text = Words.StateChanged.base(entity)
            text = from.map { Words.StateChanged.from(text, $0) } ?? text
            text = to.map { Words.StateChanged.to(text, $0) } ?? text
            return period.map { Words.StateChanged.period(text, $0) } ?? text
        }
        strings.numericStateCrossed = { entity, above, below in
            switch (above, below) {
            case let (above?, below?): Words.NumericStateCrossed.aboveBelow(entity, above, below)
            case let (above?, nil): Words.NumericStateCrossed.above(entity, above)
            case let (nil, below?): Words.NumericStateCrossed.below(entity, below)
            case (nil, nil): Words.NumericStateCrossed.neither(entity)
            }
        }
        strings.timeIs = { time, weekdays in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimeDescriptionFull,
                ["time": time, "hasWeekdays": weekdays != nil, "weekdays": weekdays ?? ""]
            )
        }
        strings.timePattern = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimePatternDescriptionInitial
        strings.sunRises = { offset in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeSunDescriptionRises,
                ["hasDuration": offset != nil, "duration": offset ?? ""]
            )
        }
        strings.sunSets = { offset in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeSunDescriptionSets,
                ["hasDuration": offset != nil, "duration": offset ?? ""]
            )
        }
        strings.zoneEntered = { Words.zoneEntered($0, $1) }
        strings.zoneLeft = { Words.zoneLeft($0, $1) }
        strings.eventFired = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeEventDescriptionFull,
            ["eventTypes": $0]
        ) }
        strings.templateTrue = FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTemplateDescriptionFull,
            ["hasDuration": false, "duration": ""]
        )
        strings.homeAssistantStarted = FrontendStrings
            .uiPanelConfigAutomationEditorTriggersTypeHomeassistantDescriptionStarted
        strings.homeAssistantShutDown = FrontendStrings
            .uiPanelConfigAutomationEditorTriggersTypeHomeassistantDescriptionShutdown
        strings.webhookReceived = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeWebhookDescriptionFull
        strings.mqttReceived = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeMqttDescriptionFull
        strings.tagScanned = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTagDescriptionFull
        strings.calendarEvent = { $0 ? Words.CalendarEvent.starts : Words.CalendarEvent.ends }
        strings.sentenceSaid = { sentence in
            sentence.map { FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeConversationDescriptionSingle,
                ["sentence": $0]
            ) } ?? FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypeConversationDescriptionEmpty
        }
        strings.notificationUpdated = FrontendStrings
            .uiPanelConfigAutomationEditorTriggersTypePersistentNotificationDescriptionFull
        strings.geoLocation = { source, enters, zone in
            enters ? Words.GeoLocation.enters(source, zone) : Words.GeoLocation.leaves(source, zone)
        }
        strings.anyTrigger = { count in
            count == 0 ? FrontendStrings
                .uiPanelConfigAutomationEditorTriggersTypeListDescriptionNoTrigger : FrontendStrings.format(
                    FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeListDescriptionFull,
                    ["count": count]
                )
        }
        strings.deviceElement = { type, subject in
            Words.deviceElement(type, subject).trimmingCharacters(in: .whitespaces)
        }
        strings.stateIs = { entity, state, period in
            period.map { Words.StateIs.period(Words.StateIs.base(entity, state), $0) } ?? Words.StateIs.base(
                entity,
                state
            )
        }
        strings.numericStateIs = { entity, above, below in
            switch (above, below) {
            case let (above?, below?): Words.NumericStateIs.aboveBelow(entity, above, below)
            case let (above?, nil): Words.NumericStateIs.above(entity, above)
            case let (nil, below?): Words.NumericStateIs.below(entity, below)
            case (nil, nil): Words.NumericStateIs.neither(entity)
            }
        }
        strings.timeBetween = { after, before, weekdays in
            let time: String? = switch (after, before) {
            case let (after?, before?): Words.TimeBetween.afterBefore(after, before)
            case let (after?, nil): Words.TimeBetween.after(after)
            case let (nil, before?): Words.TimeBetween.before(before)
            case (nil, nil): nil
            }
            let day = weekdays.map { Words.TimeBetween.day($0) }
            return switch (time, day) {
            case let (time?, day?): Words.TimeBetween.condition(Words.TimeBetween.both(time, day))
            case let (time?, nil): Words.TimeBetween.condition(time)
            case let (nil, day?): Words.TimeBetween.condition(day)
            case (nil, nil): Words.TimeBetween.condition("")
            }
        }
        strings.timeOffset = { Words.timeOffset($0, $1) }
        strings.timeOutside = { after, before, weekdays in
            let time = Words.TimeBetween.afterBeforeOr(after, before)
            let day = weekdays.map { Words.TimeBetween.day($0) }
            return Words.TimeBetween.condition(day.map { Words.TimeBetween.both(time, $0) } ?? time)
        }
        strings.sunBetween = { after, before in
            let text = after.map { Words.SunBetween.after(
                FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfIf,
                $0
            ) } ?? FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfIf
            return before.map { Words.SunBetween.before(text, $0) } ?? text
        }
        strings.inZone = { Words.inZone($0, $1) }
        strings.templateRendersTrue = FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeTemplateDescriptionFull
        strings
            .triggeredBy = {
                "\(FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeTriggerDescriptionSummary) \($0)"
            }
        strings.allMatch = { count in
            count == 0 ? FrontendStrings
                .uiPanelConfigAutomationEditorConditionsTypeAndDescriptionNoConditions : FrontendStrings.format(
                    FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeAndDescriptionFull,
                    ["count": count]
                )
        }
        strings.anyMatch = { count in
            count == 0 ? FrontendStrings
                .uiPanelConfigAutomationEditorConditionsTypeOrDescriptionNoConditions : FrontendStrings.format(
                    FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeOrDescriptionFull,
                    ["count": count]
                )
        }
        strings.noneMatch = { count in
            count == 0 ? FrontendStrings
                .uiPanelConfigAutomationEditorConditionsTypeNotDescriptionNoConditions : count == 1 ? Words.NoneMatch
                .one(count) : FrontendStrings.format(
                    FrontendStrings.uiPanelConfigAutomationEditorConditionsTypeNotDescriptionFull,
                    ["count": count]
                )
        }
        strings.performAction = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeServiceDescriptionService
        strings.performNamed = { action, targets in
            targets.map { Words.performNamed(action, $0) } ?? action
        }
        strings.delayFor = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeDelayDescriptionFull,
            ["duration": $0]
        ) }
        strings.waitForTemplate = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitTemplateDescriptionFull
        strings
            .waitForTriggers = {
                $0 <= 1 ? FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitForTriggerLabel : Words
                    .WaitForTriggers.other
            }
        strings.fireEvent = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeEventDescriptionFull,
            ["name": $0]
        ) }
        strings.repeatCount = { Words.repeatCount($0) }
        strings.repeatWhile = Words.repeatWhile
        strings.repeatUntil = Words.repeatUntil
        strings.repeatForEach = Words.repeatForEach
        strings
            .chooseBetween = {
                $0 <= 1 ? FrontendStrings
                    .uiPanelConfigAutomationEditorActionsTypeChooseDescriptionNoAction : FrontendStrings.format(
                        FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseDescriptionFull,
                        ["number": $0]
                    )
            }
        strings.ifThen = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfDescriptionIf
        strings.ifThenElse = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeIfDescriptionIfElse
        strings.stop = { reason in
            reason.map { FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorActionsTypeStopDescriptionFull,
                ["hasReason": true, "reason": $0]
            ) } ?? FrontendStrings.uiPanelConfigAutomationEditorActionsTypeStopLabel
        }
        strings.runInSequence = { count in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorActionsTypeSequenceDescriptionFull,
                ["number": count]
            )
        }
        strings.runInParallel = { count in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigAutomationEditorActionsTypeParallelDescriptionFull,
                ["number": count]
            )
        }
        strings.defineVariables = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeVariablesDescriptionFull,
            ["names": $0]
        ) }
        strings.test = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeCheckConditionDescriptionFull,
            ["condition": $0]
        ) }
        strings.setResponse = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeSetConversationResponseDescriptionFull,
            ["response": $0]
        ) }
        strings.everyEntity = FrontendStrings
            .uiPanelConfigAutomationEditorActionsTypeServiceDescriptionTargetEveryEntity
        return strings
    }
}
