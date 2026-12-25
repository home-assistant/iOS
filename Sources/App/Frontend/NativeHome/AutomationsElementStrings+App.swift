import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Elements

extension AutomationsElementStrings {
    /// The triggers', conditions' and actions' words in the user's language, from the app's translations.
    static var app: AutomationsElementStrings {
        var strings = AutomationsElementStrings()
        strings.triggerTypes = [
            "calendar": Words.TriggerTypes.calendar,
            "device": Words.TriggerTypes.device,
            "event": Words.TriggerTypes.event,
            "geo_location": Words.TriggerTypes.geoLocation,
            "state": Words.TriggerTypes.state,
            "homeassistant": Words.TriggerTypes.homeassistant,
            "mqtt": Words.TriggerTypes.mqtt,
            "numeric_state": Words.TriggerTypes.numericState,
            "persistent_notification": Words.TriggerTypes.persistentNotification,
            "sun": Words.TriggerTypes.sun,
            "conversation": Words.TriggerTypes.conversation,
            "tag": Words.TriggerTypes.tag,
            "template": Words.TriggerTypes.template,
            "time": Words.TriggerTypes.time,
            "time_pattern": Words.TriggerTypes.timePattern,
            "webhook": Words.TriggerTypes.webhook,
            "zone": Words.TriggerTypes.zone,
            "list": Words.TriggerTypes.list,
        ]
        strings.conditionTypes = [
            "and": Words.ConditionTypes.and,
            "device": Words.ConditionTypes.device,
            "not": Words.ConditionTypes.not,
            "numeric_state": Words.ConditionTypes.numericState,
            "or": Words.ConditionTypes.or,
            "state": Words.ConditionTypes.state,
            "sun": Words.ConditionTypes.sun,
            "template": Words.ConditionTypes.template,
            "time": Words.ConditionTypes.time,
            "trigger": Words.ConditionTypes.trigger,
            "zone": Words.ConditionTypes.zone,
        ]
        strings.actionTypes = [
            "service": Words.ActionTypes.service,
            "delay": Words.ActionTypes.delay,
            "wait_template": Words.ActionTypes.waitTemplate,
            "wait_for_trigger": Words.ActionTypes.waitForTrigger,
            "condition": Words.ActionTypes.condition,
            "event": Words.ActionTypes.event,
            "device_id": Words.ActionTypes.deviceId,
            "repeat": Words.ActionTypes.repeat,
            "choose": Words.ActionTypes.choose,
            "if": Words.ActionTypes.if,
            "stop": Words.ActionTypes.stop,
            "sequence": Words.ActionTypes.sequence,
            "parallel": Words.ActionTypes.parallel,
            "variables": Words.ActionTypes.variables,
            "set_conversation_response": Words.ActionTypes.setConversationResponse,
            "unknown": Words.ActionTypes.unknown,
        ]
        strings.fieldLabels = [
            "*.entity_id": Words.FieldLabels.commonEntityId,
            "*.attribute": Words.FieldLabels.commonAttribute,
            "*.for": Words.FieldLabels.commonFor,
            "*.value_template": Words.FieldLabels.commonValueTemplate,
            "*.above": Words.FieldLabels.commonAbove,
            "*.below": Words.FieldLabels.commonBelow,
            "*.offset": Words.FieldLabels.commonOffset,
            "*.event": Words.FieldLabels.commonEvent,
            "*.zone": Words.FieldLabels.commonZone,
            "*.weekday": Words.FieldLabels.commonWeekday,
            "*.timeout": Words.FieldLabels.commonTimeout,
            "*.continue_on_timeout": Words.FieldLabels.commonContinueOnTimeout,
            "*.device_id": Words.FieldLabels.commonDeviceId,
            "trigger.state.from": Words.FieldLabels.triggerStateFrom,
            "trigger.state.to": Words.FieldLabels.triggerStateTo,
            "trigger.time.at": Words.FieldLabels.triggerTimeAt,
            "trigger.time_pattern.hours": Words.FieldLabels.triggerTimePatternHours,
            "trigger.time_pattern.minutes": Words.FieldLabels.triggerTimePatternMinutes,
            "trigger.time_pattern.seconds": Words.FieldLabels.triggerTimePatternSeconds,
            "trigger.zone.entity_id": Words.FieldLabels.triggerZoneEntityId,
            "trigger.event.event_type": Words.FieldLabels.triggerEventEventType,
            "trigger.event.event_data": Words.FieldLabels.triggerEventEventData,
            "trigger.webhook.webhook_id": Words.FieldLabels.triggerWebhookWebhookId,
            "trigger.webhook.allowed_methods": Words.FieldLabels.triggerWebhookAllowedMethods,
            "trigger.webhook.local_only": Words.FieldLabels.triggerWebhookLocalOnly,
            "trigger.mqtt.topic": Words.FieldLabels.triggerMqttTopic,
            "trigger.mqtt.payload": Words.FieldLabels.triggerMqttPayload,
            "trigger.geo_location.source": Words.FieldLabels.triggerGeoLocationSource,
            "trigger.tag.tag_id": Words.FieldLabels.triggerTagTagId,
            "trigger.calendar.entity_id": Words.FieldLabels.triggerCalendarEntityId,
            "trigger.conversation.command": Words.FieldLabels.triggerConversationCommand,
            "trigger.persistent_notification.notification_id": Words.FieldLabels
                .triggerPersistentNotificationNotificationId,
            "trigger.persistent_notification.update_type": Words.FieldLabels.triggerPersistentNotificationUpdateType,
            "condition.state.state": Words.FieldLabels.conditionStateState,
            "condition.state.for": Words.FieldLabels.conditionStateFor,
            "condition.time.after": Words.FieldLabels.conditionTimeAfter,
            "condition.time.before": Words.FieldLabels.conditionTimeBefore,
            "condition.sun.after": Words.FieldLabels.conditionSunAfter,
            "condition.sun.before": Words.FieldLabels.conditionSunBefore,
            "condition.sun.after_offset": Words.FieldLabels.conditionSunAfterOffset,
            "condition.sun.before_offset": Words.FieldLabels.conditionSunBeforeOffset,
            "condition.zone.entity_id": Words.FieldLabels.conditionZoneEntityId,
            "condition.trigger.id": Words.FieldLabels.conditionTriggerId,
            "action.delay.delay": Words.FieldLabels.actionDelayDelay,
            "action.wait_template.wait_template": Words.FieldLabels.actionWaitTemplateWaitTemplate,
            "action.event.event": Words.FieldLabels.actionEventEvent,
            "action.event.event_data": Words.FieldLabels.actionEventEventData,
            "action.variables.variables": Words.FieldLabels.actionVariablesVariables,
            "action.stop.stop": Words.FieldLabels.actionStopStop,
            "action.stop.response_variable": Words.FieldLabels.actionStopResponseVariable,
            "action.stop.error": Words.FieldLabels.actionStopError,
            "action.set_conversation_response.set_conversation_response": Words.FieldLabels
                .actionSetConversationResponseSetConversationResponse,
            "action.service.action": Words.FieldLabels.actionServiceAction,
            "action.service.target": Words.FieldLabels.actionServiceTarget,
            "action.service.data": Words.FieldLabels.actionServiceData,
            "action.service.response_variable": Words.FieldLabels.actionServiceResponseVariable,
            "action.repeat.type": Words.FieldLabels.actionRepeatType,
            "action.repeat.count": Words.FieldLabels.actionRepeatCount,
            "action.repeat.for_each": Words.FieldLabels.actionRepeatForEach,
        ]
        strings.optionLabels = [
            "weekday.mon": Words.OptionLabels.weekdayMon,
            "weekday.tue": Words.OptionLabels.weekdayTue,
            "weekday.wed": Words.OptionLabels.weekdayWed,
            "weekday.thu": Words.OptionLabels.weekdayThu,
            "weekday.fri": Words.OptionLabels.weekdayFri,
            "weekday.sat": Words.OptionLabels.weekdaySat,
            "weekday.sun": Words.OptionLabels.weekdaySun,
            "sun_event.sunrise": Words.OptionLabels.sunEventSunrise,
            "sun_event.sunset": Words.OptionLabels.sunEventSunset,
            "zone_event.enter": Words.OptionLabels.zoneEventEnter,
            "zone_event.leave": Words.OptionLabels.zoneEventLeave,
            "homeassistant_event.start": Words.OptionLabels.homeassistantEventStart,
            "homeassistant_event.shutdown": Words.OptionLabels.homeassistantEventShutdown,
            "calendar_event.start": Words.OptionLabels.calendarEventStart,
            "calendar_event.end": Words.OptionLabels.calendarEventEnd,
            "update_type.added": Words.OptionLabels.updateTypeAdded,
            "update_type.removed": Words.OptionLabels.updateTypeRemoved,
            "update_type.current": Words.OptionLabels.updateTypeCurrent,
            "update_type.updated": Words.OptionLabels.updateTypeUpdated,
            "repeat.count": Words.OptionLabels.repeatCount,
            "repeat.while": Words.OptionLabels.repeatWhile,
            "repeat.until": Words.OptionLabels.repeatUntil,
            "repeat.for_each": Words.OptionLabels.repeatForEach,
            "behavior_trigger.each": Words.OptionLabels.behaviorTriggerEach,
            "behavior_trigger.first": Words.OptionLabels.behaviorTriggerFirst,
            "behavior_trigger.all": Words.OptionLabels.behaviorTriggerAll,
            "behavior_condition.any": Words.OptionLabels.behaviorConditionAny,
            "behavior_condition.all": Words.OptionLabels.behaviorConditionAll,
        ]
        strings.timePatternHelp = Words.timePatternHelp
        strings.webhookIdHelp = Words.webhookIdHelp
        strings.responseVariableHelp = Words.responseVariableHelp
        strings.fromIntegrations = Words.fromIntegrations
        strings.platformTarget = Words.platformTarget
        strings.chooseOption = { Words.chooseOption($0) }
        strings.addOption = Words.addOption
        strings.removeOption = Words.removeOption
        strings.chooseConditions = Words.chooseConditions
        strings.chooseSequence = Words.chooseSequence
        strings.chooseDefault = Words.chooseDefault
        strings.ifHeader = Words.ifHeader
        strings.thenHeader = Words.thenHeader
        strings.elseHeader = Words.elseHeader
        strings.repeatSequence = Words.repeatSequence
        strings.repeatConditions = Words.repeatConditions
        strings.triggers = Words.triggers
        strings.conditions = Words.conditions
        strings.actions = Words.actions
        strings.onComplete = Words.onComplete
        strings.onTimeout = Words.onTimeout
        strings.deviceTrigger = Words.deviceTrigger
        strings.deviceCondition = Words.deviceCondition
        strings.deviceAction = Words.deviceAction
        strings.deviceOffersNone = Words.deviceOffersNone
        strings.deviceRequired = Words.deviceRequired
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
            weekdays.map { Words.TimeIs.weekdays(Words.TimeIs.base(time), $0) } ?? Words.TimeIs.base(time)
        }
        strings.timePattern = Words.timePattern
        strings.sunRises = { offset in
            offset.map { Words.SunRises.offset($0) } ?? Words.SunRises.base
        }
        strings.sunSets = { offset in
            offset.map { Words.SunSets.offset($0) } ?? Words.SunSets.base
        }
        strings.zoneEntered = { Words.zoneEntered($0, $1) }
        strings.zoneLeft = { Words.zoneLeft($0, $1) }
        strings.eventFired = { Words.eventFired($0) }
        strings.templateTrue = Words.templateTrue
        strings.homeAssistantStarted = Words.homeAssistantStarted
        strings.homeAssistantShutDown = Words.homeAssistantShutDown
        strings.webhookReceived = Words.webhookReceived
        strings.mqttReceived = Words.mqttReceived
        strings.tagScanned = Words.tagScanned
        strings.calendarEvent = { $0 ? Words.CalendarEvent.starts : Words.CalendarEvent.ends }
        strings.sentenceSaid = { sentence in
            sentence.map { Words.SentenceSaid.single($0) } ?? Words.SentenceSaid.any
        }
        strings.notificationUpdated = Words.notificationUpdated
        strings.geoLocation = { source, enters, zone in
            enters ? Words.GeoLocation.enters(source, zone) : Words.GeoLocation.leaves(source, zone)
        }
        strings.anyTrigger = { count in
            count == 0 ? Words.AnyTrigger.zero : count == 1 ? Words.AnyTrigger.one(count) : Words.AnyTrigger
                .other(count)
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
            let text = after.map { Words.SunBetween.after(Words.SunBetween.base, $0) } ?? Words.SunBetween.base
            return before.map { Words.SunBetween.before(text, $0) } ?? text
        }
        strings.inZone = { Words.inZone($0, $1) }
        strings.templateRendersTrue = Words.templateRendersTrue
        strings.triggeredBy = { Words.triggeredBy($0) }
        strings.allMatch = { count in
            count == 0 ? Words.AllMatch.zero : count == 1 ? Words.AllMatch.one(count) : Words.AllMatch.other(count)
        }
        strings.anyMatch = { count in
            count == 0 ? Words.AnyMatch.zero : count == 1 ? Words.AnyMatch.one(count) : Words.AnyMatch.other(count)
        }
        strings.noneMatch = { count in
            count == 0 ? Words.NoneMatch.zero : count == 1 ? Words.NoneMatch.one(count) : Words.NoneMatch.other(count)
        }
        strings.performAction = Words.performAction
        strings.performNamed = { action, targets in
            targets.map { Words.performNamed(action, $0) } ?? action
        }
        strings.delayFor = { Words.delayFor($0) }
        strings.waitForTemplate = Words.waitForTemplate
        strings.waitForTriggers = { $0 <= 1 ? Words.WaitForTriggers.one : Words.WaitForTriggers.other }
        strings.fireEvent = { Words.fireEvent($0) }
        strings.repeatCount = { Words.repeatCount($0) }
        strings.repeatWhile = Words.repeatWhile
        strings.repeatUntil = Words.repeatUntil
        strings.repeatForEach = Words.repeatForEach
        strings.chooseBetween = { $0 <= 1 ? Words.ChooseBetween.one : Words.ChooseBetween.other($0) }
        strings.ifThen = Words.ifThen
        strings.ifThenElse = Words.ifThenElse
        strings.stop = { reason in
            reason.map { Words.Stop.reason($0) } ?? Words.Stop.base
        }
        strings.runInSequence = { count in
            count == 1 ? Words.RunInSequence.one(count) : Words.RunInSequence.other(count)
        }
        strings.runInParallel = { count in
            count == 1 ? Words.RunInParallel.one(count) : Words.RunInParallel.other(count)
        }
        strings.defineVariables = { Words.defineVariables($0) }
        strings.test = { Words.test($0) }
        strings.setResponse = { Words.setResponse($0) }
        strings.everyEntity = Words.everyEntity
        return strings
    }
}
