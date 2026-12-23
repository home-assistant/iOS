// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum L10n {
  /// Add
  public static var addButtonLabel: String { return L10n.tr("Localizable", "addButtonLabel") }
  /// Always Open
  public static var alwaysOpenLabel: String { return L10n.tr("Localizable", "always_open_label") }
  /// Cancel
  public static var cancelLabel: String { return L10n.tr("Localizable", "cancel_label") }
  /// Close
  public static var closeLabel: String { return L10n.tr("Localizable", "close_label") }
  /// Continue
  public static var continueLabel: String { return L10n.tr("Localizable", "continue_label") }
  /// Copy
  public static var copyLabel: String { return L10n.tr("Localizable", "copy_label") }
  /// Delete
  public static var delete: String { return L10n.tr("Localizable", "delete") }
  /// Done
  public static var doneLabel: String { return L10n.tr("Localizable", "done_label") }
  /// Edit
  public static var editLabel: String { return L10n.tr("Localizable", "edit_label") }
  /// Error
  public static var errorLabel: String { return L10n.tr("Localizable", "error_label") }
  /// Help
  public static var helpLabel: String { return L10n.tr("Localizable", "help_label") }
  /// No
  public static var noLabel: String { return L10n.tr("Localizable", "no_label") }
  /// OK
  public static var okLabel: String { return L10n.tr("Localizable", "ok_label") }
  /// Open
  public static var openLabel: String { return L10n.tr("Localizable", "open_label") }
  /// Preview Output
  public static var previewOutput: String { return L10n.tr("Localizable", "preview_output") }
  /// Privacy
  public static var privacyLabel: String { return L10n.tr("Localizable", "privacyLabel") }
  /// Requires %@ or later.
  public static func requiresVersion(_ p1: Any) -> String {
    return L10n.tr("Localizable", "requires_version", String(describing: p1))
  }
  /// Retry
  public static var retryLabel: String { return L10n.tr("Localizable", "retry_label") }
  /// Save
  public static var saveLabel: String { return L10n.tr("Localizable", "save_label") }
  /// Unknown
  public static var unknownLabel: String { return L10n.tr("Localizable", "unknownLabel") }
  /// URL
  public static var urlLabel: String { return L10n.tr("Localizable", "url_label") }
  /// Yes
  public static var yesLabel: String { return L10n.tr("Localizable", "yes_label") }

  public enum About {
    /// About
    public static var title: String { return L10n.tr("Localizable", "about.title") }
    public enum Acknowledgements {
      /// Acknowledgements
      public static var title: String { return L10n.tr("Localizable", "about.acknowledgements.title") }
    }
    public enum Beta {
      /// Join Beta
      public static var title: String { return L10n.tr("Localizable", "about.beta.title") }
    }
    public enum Chat {
      /// Chat
      public static var title: String { return L10n.tr("Localizable", "about.chat.title") }
    }
    public enum Documentation {
      /// Documentation
      public static var title: String { return L10n.tr("Localizable", "about.documentation.title") }
    }
    public enum EasterEgg {
      /// i love you
      public static var message: String { return L10n.tr("Localizable", "about.easter_egg.message") }
      /// You found me!
      public static var title: String { return L10n.tr("Localizable", "about.easter_egg.title") }
    }
    public enum Forums {
      /// Forums
      public static var title: String { return L10n.tr("Localizable", "about.forums.title") }
    }
    public enum Github {
      /// GitHub
      public static var title: String { return L10n.tr("Localizable", "about.github.title") }
    }
    public enum GithubIssueTracker {
      /// GitHub Issue Tracker
      public static var title: String { return L10n.tr("Localizable", "about.github_issue_tracker.title") }
    }
    public enum HelpLocalize {
      /// Help localize the app!
      public static var title: String { return L10n.tr("Localizable", "about.help_localize.title") }
    }
    public enum HomeAssistantOnFacebook {
      /// Home Assistant on Facebook
      public static var title: String { return L10n.tr("Localizable", "about.home_assistant_on_facebook.title") }
    }
    public enum HomeAssistantOnTwitter {
      /// Home Assistant on Twitter
      public static var title: String { return L10n.tr("Localizable", "about.home_assistant_on_twitter.title") }
    }
    public enum Logo {
      /// Home Assistant Companion
      public static var appTitle: String { return L10n.tr("Localizable", "about.logo.app_title") }
      /// Home Assistant
      public static var title: String { return L10n.tr("Localizable", "about.logo.title") }
    }
    public enum Review {
      /// Leave a review
      public static var title: String { return L10n.tr("Localizable", "about.review.title") }
    }
    public enum Website {
      /// Website
      public static var title: String { return L10n.tr("Localizable", "about.website.title") }
    }
  }

  public enum ActionsConfigurator {
    /// New Action
    public static var title: String { return L10n.tr("Localizable", "actions_configurator.title") }
    public enum Action {
      /// Define what will be executed when Action is performed, alternatively you can use the example trigger below manually.
      public static var footer: String { return L10n.tr("Localizable", "actions_configurator.action.footer") }
      /// Execute
      public static var title: String { return L10n.tr("Localizable", "actions_configurator.action.title") }
    }
    public enum Rows {
      public enum BackgroundColor {
        /// Background Color
        public static var title: String { return L10n.tr("Localizable", "actions_configurator.rows.background_color.title") }
      }
      public enum Icon {
        /// Icon
        public static var title: String { return L10n.tr("Localizable", "actions_configurator.rows.icon.title") }
      }
      public enum IconColor {
        /// Icon Color
        public static var title: String { return L10n.tr("Localizable", "actions_configurator.rows.icon_color.title") }
      }
      public enum Name {
        /// Name
        public static var title: String { return L10n.tr("Localizable", "actions_configurator.rows.name.title") }
      }
      public enum Text {
        /// Text
        public static var title: String { return L10n.tr("Localizable", "actions_configurator.rows.text.title") }
      }
      public enum TextColor {
        /// Text Color
        public static var title: String { return L10n.tr("Localizable", "actions_configurator.rows.text_color.title") }
      }
    }
    public enum TriggerExample {
      /// Share Contents
      public static var share: String { return L10n.tr("Localizable", "actions_configurator.trigger_example.share") }
      /// Example Trigger
      public static var title: String { return L10n.tr("Localizable", "actions_configurator.trigger_example.title") }
    }
    public enum VisualSection {
      /// You can also change these by customizing the Scene attributes: %@
      public static func sceneHintFooter(_ p1: Any) -> String {
        return L10n.tr("Localizable", "actions_configurator.visual_section.scene_hint_footer", String(describing: p1))
      }
    }
  }

  public enum Alert {
    public enum Confirmation {
      public enum DeleteEntities {
        /// This will clean your entities from database and it will only reload the next time you open the app from zero.
        public static var message: String { return L10n.tr("Localizable", "alert.confirmation.delete_entities.message") }
      }
      public enum Generic {
        /// Are you sure?
        public static var title: String { return L10n.tr("Localizable", "alert.confirmation.generic.title") }
      }
    }
  }

  public enum Alerts {
    public enum ActionAutomationEditor {
      public enum Unavailable {
        /// To automatically create an automation for an Action please update your Home Assistant to at least version 2024.2
        public static var body: String { return L10n.tr("Localizable", "alerts.action_automation_editor.unavailable.body") }
        /// Please update Home Assistant
        public static var title: String { return L10n.tr("Localizable", "alerts.action_automation_editor.unavailable.title") }
      }
    }
    public enum Alert {
      /// OK
      public static var ok: String { return L10n.tr("Localizable", "alerts.alert.ok") }
    }
    public enum AuthRequired {
      /// The server has rejected your credentials, and you must sign in again to continue.
      public static var message: String { return L10n.tr("Localizable", "alerts.auth_required.message") }
      /// You must sign in to continue
      public static var title: String { return L10n.tr("Localizable", "alerts.auth_required.title") }
    }
    public enum Confirm {
      /// Cancel
      public static var cancel: String { return L10n.tr("Localizable", "alerts.confirm.cancel") }
      /// Confirm
      public static var confirm: String { return L10n.tr("Localizable", "alerts.confirm.confirm") }
      /// OK
      public static var ok: String { return L10n.tr("Localizable", "alerts.confirm.ok") }
    }
    public enum Deprecations {
      public enum NotificationCategory {
        /// You must migrate to actions defined in the notification itself before %1$@.
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "alerts.deprecations.notification_category.message", String(describing: p1))
        }
        /// Notification Categories are deprecated
        public static var title: String { return L10n.tr("Localizable", "alerts.deprecations.notification_category.title") }
      }
    }
    public enum NavigationError {
      /// This page cannot be displayed because it's outside your Home Assistant server or the page was not found.
      public static var message: String { return L10n.tr("Localizable", "alerts.navigation_error.message") }
      /// Navigation Error
      public static var title: String { return L10n.tr("Localizable", "alerts.navigation_error.title") }
    }
    public enum OpenUrlFromDeepLink {
      /// Tap server to open (%@) deep link URL?
      public static func message(_ p1: Any) -> String {
        return L10n.tr("Localizable", "alerts.open_url_from_deep_link.message", String(describing: p1))
      }
      /// Choose which server should open this link
      public static var selectServer: String { return L10n.tr("Localizable", "alerts.open_url_from_deep_link.select_server") }
    }
    public enum OpenUrlFromNotification {
      /// Open URL (%@) found in notification?
      public static func message(_ p1: Any) -> String {
        return L10n.tr("Localizable", "alerts.open_url_from_notification.message", String(describing: p1))
      }
      /// Choose which server should open this notification link
      public static var selectServer: String { return L10n.tr("Localizable", "alerts.open_url_from_notification.select_server") }
      /// Open URL?
      public static var title: String { return L10n.tr("Localizable", "alerts.open_url_from_notification.title") }
    }
    public enum Prompt {
      /// Cancel
      public static var cancel: String { return L10n.tr("Localizable", "alerts.prompt.cancel") }
      /// OK
      public static var ok: String { return L10n.tr("Localizable", "alerts.prompt.ok") }
    }
    public enum ServerAlert {
      /// (%1$@) %2$@
      public static func bodyWithServers(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "alerts.server_alert.body_with_servers", String(describing: p1), String(describing: p2))
      }
      /// Security alert
      public static var title: String { return L10n.tr("Localizable", "alerts.server_alert.title") }
    }
  }

  public enum Announcement {
    public enum DropSupport {
      /// Continue
      public static var button: String { return L10n.tr("Localizable", "announcement.drop_support.button") }
      /// After careful consideration, we will be discontinuing support for iOS 12, 13 and 14 in our upcoming updates.
      public static var subtitle: String { return L10n.tr("Localizable", "announcement.drop_support.subtitle") }
      /// Important update
      public static var title: String { return L10n.tr("Localizable", "announcement.drop_support.title") }
    }
  }

  public enum AppIntents {
    public enum ActiveEntities {
      /// Lists the entities of a kind that are currently on or open
      public static var description: String { return L10n.tr("Localizable", "app_intents.active_entities.description") }
      /// %1$@ on %2$@
      public static func nameWithServer(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "app_intents.active_entities.name_with_server", String(describing: p1), String(describing: p2))
      }
      /// Get what is on
      public static var title: String { return L10n.tr("Localizable", "app_intents.active_entities.title") }
      public enum Dialog {
        /// No %@ are on
        public static func noneOn(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.active_entities.dialog.none_on", String(describing: p1))
        }
        /// No %@ are open
        public static func noneOpen(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.active_entities.dialog.none_open", String(describing: p1))
        }
        /// These %1$@ are on: %2$@
        public static func someOn(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.active_entities.dialog.some_on", String(describing: p1), String(describing: p2))
        }
        /// These %1$@ are open: %2$@
        public static func someOpen(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.active_entities.dialog.some_open", String(describing: p1), String(describing: p2))
        }
      }
      public enum Filter {
        /// entities
        public static var all: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.all") }
        /// covers
        public static var covers: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.covers") }
        /// fans
        public static var fans: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.fans") }
        /// lights
        public static var lights: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.lights") }
        /// media players
        public static var mediaPlayers: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.media_players") }
        /// Kind
        public static var name: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.name") }
        /// switches
        public static var switches: String { return L10n.tr("Localizable", "app_intents.active_entities.filter.switches") }
      }
    }
    public enum AddTo {
      /// Adds a Home Assistant entity to the Apple Watch, CarPlay quick access or the Mac toolbar
      public static var description: String { return L10n.tr("Localizable", "app_intents.add_to.description") }
      /// Add entity to
      public static var title: String { return L10n.tr("Localizable", "app_intents.add_to.title") }
      public enum Destination {
        /// Where to add it: the Apple Watch, CarPlay quick access or the Mac toolbar
        public static var description: String { return L10n.tr("Localizable", "app_intents.add_to.destination.description") }
        /// Destination
        public static var name: String { return L10n.tr("Localizable", "app_intents.add_to.destination.name") }
      }
      public enum Dialog {
        /// Added %1$@ to %2$@
        public static func added(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.add_to.dialog.added", String(describing: p1), String(describing: p2))
        }
        /// %1$@ is already in %2$@
        public static func alreadyAdded(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.add_to.dialog.already_added", String(describing: p1), String(describing: p2))
        }
      }
      public enum Entity {
        /// The device or sensor to add, such as a light, a switch or a scene
        public static var description: String { return L10n.tr("Localizable", "app_intents.add_to.entity.description") }
        /// Entity
        public static var name: String { return L10n.tr("Localizable", "app_intents.add_to.entity.name") }
      }
      public enum Error {
        /// %@ isn't available on this device
        public static func unavailable(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.add_to.error.unavailable", String(describing: p1))
        }
        /// %1$@ can't be added to %2$@
        public static func unsupported(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.add_to.error.unsupported", String(describing: p1), String(describing: p2))
        }
      }
    }
    public enum AreaTarget {
      /// %@ areas
      public static func areasSection(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.areas_section", String(describing: p1))
      }
      /// %@ blinds
      public static func blinds(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.blinds", String(describing: p1))
      }
      /// %@ covers
      public static func covers(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.covers", String(describing: p1))
      }
      /// %@ curtains
      public static func curtains(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.curtains", String(describing: p1))
      }
      /// %@ doors
      public static func doors(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.doors", String(describing: p1))
      }
      /// %@ fans
      public static func fans(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.fans", String(describing: p1))
      }
      /// %@ garage doors
      public static func garageDoors(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.garage_doors", String(describing: p1))
      }
      /// %@ humidifiers
      public static func humidifiers(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.humidifiers", String(describing: p1))
      }
      /// %@ lights
      public static func lights(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.lights", String(describing: p1))
      }
      /// %@ media players
      public static func mediaPlayers(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.media_players", String(describing: p1))
      }
      /// %@ shades
      public static func shades(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.shades", String(describing: p1))
      }
      /// %@ shutters
      public static func shutters(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.shutters", String(describing: p1))
      }
      /// %@ switches
      public static func switches(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.switches", String(describing: p1))
      }
      /// %@ thermostats
      public static func thermostats(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.thermostats", String(describing: p1))
      }
      /// %@ toggles
      public static func toggles(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.toggles", String(describing: p1))
      }
      /// %@ valves
      public static func valves(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.valves", String(describing: p1))
      }
      /// %@ windows
      public static func windows(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.area_target.windows", String(describing: p1))
      }
    }
    public enum Assist {
      public enum Pipeline {
        /// Pipeline
        public static var title: String { return L10n.tr("Localizable", "app_intents.assist.pipeline.title") }
        public enum Default {
          /// Default
          public static var title: String { return L10n.tr("Localizable", "app_intents.assist.pipeline.default.title") }
        }
      }
      public enum Pipelines {
        /// Pipelines
        public static var title: String { return L10n.tr("Localizable", "app_intents.assist.pipelines.title") }
      }
      public enum PreferredPipeline {
        /// Preferred
        public static var title: String { return L10n.tr("Localizable", "app_intents.assist.preferred_pipeline.title") }
      }
      public enum RefreshWarning {
        /// Can't find your Assist pipeline? Open Assist in the app to refresh pipelines list.
        public static var title: String { return L10n.tr("Localizable", "app_intents.assist.refresh_warning.title") }
      }
    }
    public enum AssistPrompt {
      /// Send a text prompt to Assist
      public static var description: String { return L10n.tr("Localizable", "app_intents.assist_prompt.description") }
      /// Assist prompt
      public static var title: String { return L10n.tr("Localizable", "app_intents.assist_prompt.title") }
      public enum Description {
        /// Sends a request in plain words to Assist, the assistant built into Home Assistant, and returns its answer
        public static var v2: String { return L10n.tr("Localizable", "app_intents.assist_prompt.description.v2") }
      }
      public enum Pipeline {
        /// Leave empty to use the preferred pipeline of your first server
        public static var description: String { return L10n.tr("Localizable", "app_intents.assist_prompt.pipeline.description") }
      }
      public enum Prompt {
        /// What to ask or tell Assist, in plain words
        public static var description: String { return L10n.tr("Localizable", "app_intents.assist_prompt.prompt.description") }
        /// Prompt
        public static var title: String { return L10n.tr("Localizable", "app_intents.assist_prompt.prompt.title") }
      }
    }
    public enum Automation {
      /// Automation
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.automation.type_name") }
    }
    public enum Automations {
      /// Runs the actions of a Home Assistant automation now
      public static var description: String { return L10n.tr("Localizable", "app_intents.automations.description") }
      public enum Automation {
        /// Automation
        public static var title: String { return L10n.tr("Localizable", "app_intents.automations.automation.title") }
      }
      public enum FailureMessage {
        /// Automation "%@" failed to execute, please check your logs.
        public static func content(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.automations.failure_message.content", String(describing: p1))
        }
      }
      public enum Icon {
        /// Icon
        public static var title: String { return L10n.tr("Localizable", "app_intents.automations.icon.title") }
      }
      public enum Parameter {
        public enum Automation {
          /// The automation to trigger, by the name it has in Home Assistant
          public static var description: String { return L10n.tr("Localizable", "app_intents.automations.parameter.automation.description") }
          /// Automation
          public static var title: String { return L10n.tr("Localizable", "app_intents.automations.parameter.automation.title") }
        }
      }
      public enum SuccessMessage {
        /// Automation "%@" executed.
        public static func content(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.automations.success_message.content", String(describing: p1))
        }
      }
    }
    public enum Calendar {
      public enum Attendee {
        /// Attendee
        public static var name: String { return L10n.tr("Localizable", "app_intents.calendar.attendee.name") }
      }
      public enum AttendeeStatus {
        /// Accepted
        public static var accepted: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_status.accepted") }
        /// Declined
        public static var declined: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_status.declined") }
        /// Pending
        public static var pending: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_status.pending") }
        /// Tentative
        public static var tentative: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_status.tentative") }
      }
      public enum AttendeeType {
        /// Person
        public static var person: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_type.person") }
        /// Resource
        public static var resource: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_type.resource") }
        /// Room
        public static var room: String { return L10n.tr("Localizable", "app_intents.calendar.attendee_type.room") }
      }
      public enum CreateEvent {
        /// Add an event to a Home Assistant calendar
        public static var description: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.description") }
        /// Added %@ to %@
        public static func responseSuccess(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.create_event.response_success", String(describing: p1), String(describing: p2))
        }
        /// Add calendar event
        public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.title") }
        public enum AllDay {
          /// All-day
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.all_day.title") }
        }
        public enum End {
          /// Ends
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.end.title") }
        }
        public enum EventDescription {
          /// Description
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.event_description.title") }
        }
        public enum Location {
          /// Location
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.location.title") }
        }
        public enum Repeat {
          /// Repeat
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.repeat.title") }
        }
        public enum Start {
          /// Starts
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.start.title") }
        }
        public enum Summary {
          /// Title
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.create_event.summary.title") }
        }
      }
      public enum DeleteEvent {
        /// Delete an event from a Home Assistant calendar
        public static var description: String { return L10n.tr("Localizable", "app_intents.calendar.delete_event.description") }
        /// Deleted %@ from %@
        public static func responseSuccess(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.delete_event.response_success", String(describing: p1), String(describing: p2))
        }
        /// Delete calendar event
        public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.delete_event.title") }
        public enum Scope {
          /// This and all future events
          public static var thisAndFuture: String { return L10n.tr("Localizable", "app_intents.calendar.delete_event.scope.this_and_future") }
          /// This event only
          public static var thisEvent: String { return L10n.tr("Localizable", "app_intents.calendar.delete_event.scope.this_event") }
          /// Delete
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.delete_event.scope.title") }
        }
      }
      public enum Entity {
        /// Calendar
        public static var name: String { return L10n.tr("Localizable", "app_intents.calendar.entity.name") }
      }
      public enum Error {
        /// %@ does not allow adding events
        public static func createUnsupported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.error.create_unsupported", String(describing: p1))
        }
        /// %@ does not allow deleting events
        public static func deleteUnsupported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.error.delete_unsupported", String(describing: p1))
        }
        /// %@ cannot be deleted because Home Assistant did not give it an identifier
        public static func eventNotDeletable(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.error.event_not_deletable", String(describing: p1))
        }
        /// %@ cannot be edited because Home Assistant did not give it an identifier
        public static func eventNotEditable(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.error.event_not_editable", String(describing: p1))
        }
        /// %1$@ is not an event on %2$@
        public static func eventNotInCalendar(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.error.event_not_in_calendar", String(describing: p1), String(describing: p2))
        }
        /// The end must not be before the start
        public static var invalidDuration: String { return L10n.tr("Localizable", "app_intents.calendar.error.invalid_duration") }
        /// Home Assistant did not answer in time, check your connection and try again
        public static var timeout: String { return L10n.tr("Localizable", "app_intents.calendar.error.timeout") }
        /// That calendar is no longer available
        public static var unknownCalendar: String { return L10n.tr("Localizable", "app_intents.calendar.error.unknown_calendar") }
        /// %@ does not allow editing events
        public static func updateUnsupported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.calendar.error.update_unsupported", String(describing: p1))
        }
        /// The end must be after the start
        public static var zeroDuration: String { return L10n.tr("Localizable", "app_intents.calendar.error.zero_duration") }
      }
      public enum Event {
        public enum Entity {
          /// Calendar event
          public static var name: String { return L10n.tr("Localizable", "app_intents.calendar.event.entity.name") }
        }
      }
      public enum EventStatus {
        /// Cancelled
        public static var cancelled: String { return L10n.tr("Localizable", "app_intents.calendar.event_status.cancelled") }
        /// Confirmed
        public static var confirmed: String { return L10n.tr("Localizable", "app_intents.calendar.event_status.confirmed") }
        /// Tentative
        public static var tentative: String { return L10n.tr("Localizable", "app_intents.calendar.event_status.tentative") }
      }
      public enum GetEvents {
        /// Get the events on a Home Assistant calendar between two dates
        public static var description: String { return L10n.tr("Localizable", "app_intents.calendar.get_events.description") }
        /// Get calendar events
        public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.get_events.title") }
        public enum End {
          /// To
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.get_events.end.title") }
        }
        public enum Start {
          /// From
          public static var title: String { return L10n.tr("Localizable", "app_intents.calendar.get_events.start.title") }
        }
      }
      public enum Repeat {
        /// Daily
        public static var daily: String { return L10n.tr("Localizable", "app_intents.calendar.repeat.daily") }
        /// Monthly
        public static var monthly: String { return L10n.tr("Localizable", "app_intents.calendar.repeat.monthly") }
        /// No repeat
        public static var `none`: String { return L10n.tr("Localizable", "app_intents.calendar.repeat.none") }
        /// Weekly
        public static var weekly: String { return L10n.tr("Localizable", "app_intents.calendar.repeat.weekly") }
        /// Yearly
        public static var yearly: String { return L10n.tr("Localizable", "app_intents.calendar.repeat.yearly") }
      }
    }
    public enum Camera {
      /// Camera
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.camera.type_name") }
    }
    public enum ClosedStateIcon {
      /// Icon for closed state
      public static var title: String { return L10n.tr("Localizable", "app_intents.closed_state_icon.title") }
    }
    public enum Control {
      public enum Error {
        /// %@ can only be turned on
        public static func onlyTurnsOn(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.control.error.only_turns_on", String(describing: p1))
        }
        /// %@ can't be turned on or off
        public static func unsupported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.control.error.unsupported", String(describing: p1))
        }
      }
    }
    public enum ControllableEntity {
      /// Entity to turn on or off
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.controllable_entity.type_name") }
      public enum Entity {
        /// Controllable Entity
        public static var name: String { return L10n.tr("Localizable", "app_intents.controllable_entity.entity.name") }
      }
      public enum Parameter {
        /// Entity
        public static var entity: String { return L10n.tr("Localizable", "app_intents.controllable_entity.parameter.entity") }
        public enum Entity {
          /// The device to switch, such as a light, a switch or a fan
          public static var description: String { return L10n.tr("Localizable", "app_intents.controllable_entity.parameter.entity.description") }
        }
      }
    }
    public enum Controls {
      public enum Assist {
        /// Assist in app
        public static var title: String { return L10n.tr("Localizable", "app_intents.controls.assist.title") }
        public enum Parameter {
          /// With voice
          public static var withVoice: String { return L10n.tr("Localizable", "app_intents.controls.assist.parameter.with_voice") }
        }
      }
    }
    public enum Cover {
      /// Cover
      public static var title: String { return L10n.tr("Localizable", "app_intents.cover.title") }
    }
    public enum Dialog {
      /// Closed %@
      public static func closed(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.closed", String(describing: p1))
      }
      /// Locked %@
      public static func locked(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.locked", String(describing: p1))
      }
      /// Opened %@
      public static func opened(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.opened", String(describing: p1))
      }
      /// Pressed %@
      public static func pressed(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.pressed", String(describing: p1))
      }
      /// Set %1$@ to %2$li%%
      public static func setBrightness(_ p1: Any, _ p2: Int) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.set_brightness", String(describing: p1), p2)
      }
      /// Set %1$@ to %2$@
      public static func setTemperature(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.set_temperature", String(describing: p1), String(describing: p2))
      }
      /// Toggled %@
      public static func toggled(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.toggled", String(describing: p1))
      }
      /// Turned off %@
      public static func turnedOff(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.turned_off", String(describing: p1))
      }
      /// Turned on %@
      public static func turnedOn(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.dialog.turned_on", String(describing: p1))
      }
    }
    public enum DimmableLight {
      /// Dimmable light
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.dimmable_light.type_name") }
      public enum Entity {
        /// Light
        public static var name: String { return L10n.tr("Localizable", "app_intents.dimmable_light.entity.name") }
      }
    }
    public enum Entity {
      public enum Property {
        /// Area
        public static var area: String { return L10n.tr("Localizable", "app_intents.entity.property.area") }
        /// Device
        public static var device: String { return L10n.tr("Localizable", "app_intents.entity.property.device") }
        /// Entity ID
        public static var entityId: String { return L10n.tr("Localizable", "app_intents.entity.property.entity_id") }
        /// Floor
        public static var floor: String { return L10n.tr("Localizable", "app_intents.entity.property.floor") }
        /// Name
        public static var name: String { return L10n.tr("Localizable", "app_intents.entity.property.name") }
        /// Server
        public static var server: String { return L10n.tr("Localizable", "app_intents.entity.property.server") }
      }
    }
    public enum EntityState {
      /// Reads the current state of a Home Assistant entity
      public static var description: String { return L10n.tr("Localizable", "app_intents.entity_state.description") }
      /// Get entity state
      public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.title") }
      /// Entity with a state
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.entity_state.type_name") }
      public enum Attributes {
        /// Attributes (JSON)
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.attributes.title") }
      }
      public enum Description {
        /// Tells whether a light, switch, fan, blind, door or other device in the home is on or off, open or closed, or what a sensor reads
        public static var v2: String { return L10n.tr("Localizable", "app_intents.entity_state.description.v2") }
      }
      public enum DeviceClass {
        /// Device class
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.device_class.title") }
      }
      public enum Dialog {
        /// %1$@ is %2$@
        public static func content(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "app_intents.entity_state.dialog.content", String(describing: p1), String(describing: p2))
        }
      }
      public enum Domain {
        /// Domain
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.domain.title") }
      }
      public enum Entity {
        /// Entity State
        public static var name: String { return L10n.tr("Localizable", "app_intents.entity_state.entity.name") }
      }
      public enum FormattedState {
        /// Formatted state
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.formatted_state.title") }
      }
      public enum IsActive {
        /// Is active
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.is_active.title") }
      }
      public enum LastChanged {
        /// Last changed
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.last_changed.title") }
      }
      public enum LastUpdated {
        /// Last updated
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.last_updated.title") }
      }
      public enum Parameter {
        /// Entity
        public static var entity: String { return L10n.tr("Localizable", "app_intents.entity_state.parameter.entity") }
        public enum Entity {
          /// The device or sensor to read, such as a light, a door, a thermostat or a temperature sensor
          public static var description: String { return L10n.tr("Localizable", "app_intents.entity_state.parameter.entity.description") }
        }
      }
      public enum State {
        /// State
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.state.title") }
      }
      public enum Unit {
        /// Unit of measurement
        public static var title: String { return L10n.tr("Localizable", "app_intents.entity_state.unit.title") }
      }
    }
    public enum Error {
      /// Failed servers: %@
      public static func failedServers(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.error.failed_servers", String(describing: p1))
      }
      /// Home Assistant returned HTTP %li
      public static func httpStatus(_ p1: Int) -> String {
        return L10n.tr("Localizable", "app_intents.error.http_status", p1)
      }
      /// Unexpected response from Home Assistant
      public static var invalidResponse: String { return L10n.tr("Localizable", "app_intents.error.invalid_response") }
      /// No server provided
      public static var noServer: String { return L10n.tr("Localizable", "app_intents.error.no_server") }
      /// Timed out after %li seconds
      public static func timedOut(_ p1: Int) -> String {
        return L10n.tr("Localizable", "app_intents.error.timed_out", p1)
      }
      /// Could not get an access token for this server
      public static var tokenUnavailable: String { return L10n.tr("Localizable", "app_intents.error.token_unavailable") }
    }
    public enum Fan {
      /// Fan
      public static var title: String { return L10n.tr("Localizable", "app_intents.fan.title") }
      public enum OffStateIcon {
        /// Icon for off state
        public static var title: String { return L10n.tr("Localizable", "app_intents.fan.off_state_icon.title") }
      }
      public enum OnStateIcon {
        /// Icon for on state
        public static var title: String { return L10n.tr("Localizable", "app_intents.fan.on_state_icon.title") }
      }
    }
    public enum Find {
      public enum Automation {
        /// Finds your automations by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.automation.description") }
      }
      public enum Camera {
        /// Finds your cameras by name or entity ID
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.camera.description") }
      }
      public enum Cover {
        /// Finds your covers, such as blinds, curtains and garage doors, and whole areas of them, by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.cover.description") }
      }
      public enum DimmableLight {
        /// Finds the lights you can set the brightness of, by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.dimmable_light.description") }
      }
      public enum EntityWithState {
        /// Finds the entities you can read the state of, such as sensors, lights and switches, by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.entity_with_state.description") }
      }
      public enum Lock {
        /// Finds your locks by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.lock.description") }
      }
      public enum Page {
        /// Finds the dashboards and pages in your Home Assistant sidebar
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.page.description") }
      }
      public enum Scene {
        /// Finds your scenes by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.scene.description") }
      }
      public enum Script {
        /// Finds your scripts by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.script.description") }
      }
      public enum Server {
        /// Finds the Home Assistant servers you set up in the app
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.server.description") }
      }
      public enum SwitchableEntity {
        /// Finds the lights, switches, fans and other entities you can turn on or off, and whole areas of them, by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.switchable_entity.description") }
      }
      public enum Thermostat {
        /// Finds your thermostats by name, area, device, floor or server
        public static var description: String { return L10n.tr("Localizable", "app_intents.find.thermostat.description") }
      }
    }
    public enum FireEvent {
      /// Fire an event on a Home Assistant server
      public static var description: String { return L10n.tr("Localizable", "app_intents.fire_event.description") }
      /// Fired event %@
      public static func responseSuccess(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.fire_event.response_success", String(describing: p1))
      }
      /// Fire event
      public static var title: String { return L10n.tr("Localizable", "app_intents.fire_event.title") }
      public enum Error {
        /// Unable to parse event data
        public static var invalidPayload: String { return L10n.tr("Localizable", "app_intents.fire_event.error.invalid_payload") }
      }
      public enum EventData {
        /// JSON data to send with the event
        public static var description: String { return L10n.tr("Localizable", "app_intents.fire_event.event_data.description") }
        /// Event data
        public static var title: String { return L10n.tr("Localizable", "app_intents.fire_event.event_data.title") }
      }
      public enum EventName {
        /// Event name
        public static var title: String { return L10n.tr("Localizable", "app_intents.fire_event.event_name.title") }
      }
    }
    public enum FocusFilter {
      /// Reports the Focus name you pick to Home Assistant while this Focus is on.
      public static var description: String { return L10n.tr("Localizable", "app_intents.focus_filter.description") }
      /// Report Focus name
      public static var title: String { return L10n.tr("Localizable", "app_intents.focus_filter.title") }
      public enum Display {
        /// No Focus name picked
        public static var `none`: String { return L10n.tr("Localizable", "app_intents.focus_filter.display.none") }
      }
      public enum Entity {
        /// Focus name
        public static var name: String { return L10n.tr("Localizable", "app_intents.focus_filter.entity.name") }
      }
      public enum FocusName {
        /// Focus name
        public static var title: String { return L10n.tr("Localizable", "app_intents.focus_filter.focus_name.title") }
      }
    }
    public enum GetCameraSnapshot {
      /// Get a single still frame from a camera
      public static var description: String { return L10n.tr("Localizable", "app_intents.get_camera_snapshot.description") }
      /// Get camera snapshot
      public static var title: String { return L10n.tr("Localizable", "app_intents.get_camera_snapshot.title") }
      public enum Camera {
        /// The camera to take the picture from
        public static var description: String { return L10n.tr("Localizable", "app_intents.get_camera_snapshot.camera.description") }
        /// Camera
        public static var title: String { return L10n.tr("Localizable", "app_intents.get_camera_snapshot.camera.title") }
      }
      public enum Error {
        /// Image could not be converted to PNG
        public static var pngConversion: String { return L10n.tr("Localizable", "app_intents.get_camera_snapshot.error.png_conversion") }
      }
      public enum Server {
        /// The Home Assistant server the camera belongs to
        public static var description: String { return L10n.tr("Localizable", "app_intents.get_camera_snapshot.server.description") }
      }
    }
    public enum HapticConfirmation {
      /// Whether the device plays a haptic tap once it has run
      public static var description: String { return L10n.tr("Localizable", "app_intents.haptic_confirmation.description") }
      /// Haptic confirmation
      public static var title: String { return L10n.tr("Localizable", "app_intents.haptic_confirmation.title") }
    }
    public enum Icon {
      /// Icon
      public static var title: String { return L10n.tr("Localizable", "app_intents.icon.title") }
    }
    public enum Intent {
      public enum Cover {
        /// Control cover
        public static var title: String { return L10n.tr("Localizable", "app_intents.intent.cover.title") }
      }
      public enum Fan {
        /// Control fan
        public static var title: String { return L10n.tr("Localizable", "app_intents.intent.fan.title") }
      }
      public enum Light {
        /// Control light
        public static var title: String { return L10n.tr("Localizable", "app_intents.intent.light.title") }
      }
      public enum Switch {
        /// Control switch
        public static var title: String { return L10n.tr("Localizable", "app_intents.intent.switch.title") }
      }
    }
    public enum Lights {
      public enum Light {
        /// Target state
        public static var target: String { return L10n.tr("Localizable", "app_intents.lights.light.target") }
        /// Light
        public static var title: String { return L10n.tr("Localizable", "app_intents.lights.light.title") }
      }
      public enum OffStateIcon {
        /// Icon for off state
        public static var title: String { return L10n.tr("Localizable", "app_intents.lights.off_state_icon.title") }
      }
      public enum OnStateIcon {
        /// Icon for on state
        public static var title: String { return L10n.tr("Localizable", "app_intents.lights.on_state_icon.title") }
      }
    }
    public enum Lock {
      /// Locks a lock. Unlocking is not available by voice.
      public static var description: String { return L10n.tr("Localizable", "app_intents.lock.description") }
      /// Lock
      public static var title: String { return L10n.tr("Localizable", "app_intents.lock.title") }
      public enum Entity {
        /// Lock
        public static var name: String { return L10n.tr("Localizable", "app_intents.lock.entity.name") }
      }
      public enum Parameter {
        /// Lock
        public static var entity: String { return L10n.tr("Localizable", "app_intents.lock.parameter.entity") }
        public enum Entity {
          /// The lock to lock, such as a door lock
          public static var description: String { return L10n.tr("Localizable", "app_intents.lock.parameter.entity.description") }
        }
      }
    }
    public enum NotifyWhenRun {
      /// Shows notification after executed
      public static var description: String { return L10n.tr("Localizable", "app_intents.notify_when_run.description") }
      /// Notify when run
      public static var title: String { return L10n.tr("Localizable", "app_intents.notify_when_run.title") }
    }
    public enum OpenAppSettings {
      /// Opens the companion app directly in its settings
      public static var description: String { return L10n.tr("Localizable", "app_intents.open_app_settings.description") }
      /// Open app settings
      public static var title: String { return L10n.tr("Localizable", "app_intents.open_app_settings.title") }
      public enum Description {
        /// Opens the settings of the Home Assistant app
        public static var v2: String { return L10n.tr("Localizable", "app_intents.open_app_settings.description.v2") }
      }
    }
    public enum OpenClose {
      /// Opens or closes a Home Assistant cover
      public static var description: String { return L10n.tr("Localizable", "app_intents.open_close.description") }
      /// Open or close
      public static var title: String { return L10n.tr("Localizable", "app_intents.open_close.title") }
      public enum Action {
        /// Close
        public static var close: String { return L10n.tr("Localizable", "app_intents.open_close.action.close") }
        /// Whether to open it or close it
        public static var description: String { return L10n.tr("Localizable", "app_intents.open_close.action.description") }
        /// Action
        public static var name: String { return L10n.tr("Localizable", "app_intents.open_close.action.name") }
        /// Open
        public static var `open`: String { return L10n.tr("Localizable", "app_intents.open_close.action.open") }
      }
      public enum Dialog {
        /// Closed %@
        public static func closed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.open_close.dialog.closed", String(describing: p1))
        }
        /// Opened %@
        public static func opened(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.open_close.dialog.opened", String(describing: p1))
        }
      }
      public enum Entity {
        /// The cover to move, such as a blind, a curtain, a garage door or a gate
        public static var description: String { return L10n.tr("Localizable", "app_intents.open_close.entity.description") }
        /// Cover
        public static var name: String { return L10n.tr("Localizable", "app_intents.open_close.entity.name") }
      }
    }
    public enum OpenExperimentalDashboard {
      /// Opens the experimental dashboard
      public static var description: String { return L10n.tr("Localizable", "app_intents.open_experimental_dashboard.description") }
      /// Open Experimental Dashboard
      public static var title: String { return L10n.tr("Localizable", "app_intents.open_experimental_dashboard.title") }
    }
    public enum OpenHomeAssistant {
      /// Opens the Home Assistant app
      public static var description: String { return L10n.tr("Localizable", "app_intents.open_home_assistant.description") }
      /// Open Home Assistant
      public static var title: String { return L10n.tr("Localizable", "app_intents.open_home_assistant.title") }
    }
    public enum OpenPage {
      /// Opens a Home Assistant dashboard or page in the app
      public static var description: String { return L10n.tr("Localizable", "app_intents.open_page.description") }
      public enum Parameter {
        public enum Page {
          /// The dashboard or page to open, by its name in the Home Assistant sidebar
          public static var description: String { return L10n.tr("Localizable", "app_intents.open_page.parameter.page.description") }
        }
      }
    }
    public enum OpenStateIcon {
      /// Icon for open state
      public static var title: String { return L10n.tr("Localizable", "app_intents.open_state_icon.title") }
    }
    public enum Page {
      /// Page
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.page.type_name") }
    }
    public enum PerformAction {
      /// Which action?
      public static var actionParameterConfiguration: String { return L10n.tr("Localizable", "app_intents.perform_action.action_parameter_configuration") }
      /// Just to confirm, you wanted ‘%@’?
      public static func actionParameterConfirmation(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.perform_action.action_parameter_confirmation", String(describing: p1))
      }
      /// There are %@ options matching ‘%@’.
      public static func actionParameterDisambiguationIntro(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "app_intents.perform_action.action_parameter_disambiguation_intro", String(describing: p1), String(describing: p2))
      }
      /// Perform an action on a Home Assistant server
      public static var description: String { return L10n.tr("Localizable", "app_intents.perform_action.description") }
      /// Failed: %@
      public static func responseFailure(_ p1: Any) -> String {
        return L10n.tr("Localizable", "app_intents.perform_action.response_failure", String(describing: p1))
      }
      /// Done
      public static var responseSuccess: String { return L10n.tr("Localizable", "app_intents.perform_action.response_success") }
      /// Perform action
      public static var title: String { return L10n.tr("Localizable", "app_intents.perform_action.title") }
      public enum Action {
        /// Action
        public static var title: String { return L10n.tr("Localizable", "app_intents.perform_action.action.title") }
      }
      public enum Error {
        /// Invalid action name
        public static var invalidAction: String { return L10n.tr("Localizable", "app_intents.perform_action.error.invalid_action") }
        /// Unable to parse action data
        public static var invalidPayload: String { return L10n.tr("Localizable", "app_intents.perform_action.error.invalid_payload") }
      }
      public enum Payload {
        /// JSON data to send with the action
        public static var description: String { return L10n.tr("Localizable", "app_intents.perform_action.payload.description") }
        /// Action data
        public static var title: String { return L10n.tr("Localizable", "app_intents.perform_action.payload.title") }
      }
    }
    public enum ReadableEntity {
      public enum Entity {
        /// Entity
        public static var name: String { return L10n.tr("Localizable", "app_intents.readable_entity.entity.name") }
      }
    }
    public enum Reminders {
      public enum Create {
        /// Which list?
        public static var whichList: String { return L10n.tr("Localizable", "app_intents.reminders.create.which_list") }
      }
      public enum Error {
        /// That to-do list is no longer available to Siri
        public static var listHidden: String { return L10n.tr("Localizable", "app_intents.reminders.error.list_hidden") }
        /// There are no to-do lists to add this to
        public static var noList: String { return L10n.tr("Localizable", "app_intents.reminders.error.no_list") }
      }
      public enum GetItems {
        /// Get the items on a Home Assistant to-do list
        public static var description: String { return L10n.tr("Localizable", "app_intents.reminders.get_items.description") }
        /// Get to-do items
        public static var title: String { return L10n.tr("Localizable", "app_intents.reminders.get_items.title") }
        public enum IncludeCompleted {
          /// Whether to also return the items already marked as done
          public static var description: String { return L10n.tr("Localizable", "app_intents.reminders.get_items.include_completed.description") }
          /// Include completed
          public static var title: String { return L10n.tr("Localizable", "app_intents.reminders.get_items.include_completed.title") }
        }
        public enum List {
          /// The Home Assistant to-do list to read, such as a shopping list
          public static var description: String { return L10n.tr("Localizable", "app_intents.reminders.get_items.list.description") }
        }
      }
      public enum List {
        /// List
        public static var name: String { return L10n.tr("Localizable", "app_intents.reminders.list.name") }
      }
      public enum ListType {
        /// List
        public static var standard: String { return L10n.tr("Localizable", "app_intents.reminders.list_type.standard") }
      }
      public enum LocationTrigger {
        /// Arriving
        public static var arrive: String { return L10n.tr("Localizable", "app_intents.reminders.location_trigger.arrive") }
        /// Leaving
        public static var depart: String { return L10n.tr("Localizable", "app_intents.reminders.location_trigger.depart") }
        /// Location
        public static var name: String { return L10n.tr("Localizable", "app_intents.reminders.location_trigger.name") }
      }
    }
    public enum RenderTemplate {
      /// Render a Home Assistant template. Only users with the admin role can perform this action.
      public static var description: String { return L10n.tr("Localizable", "app_intents.render_template.description") }
      /// Render template
      public static var title: String { return L10n.tr("Localizable", "app_intents.render_template.title") }
      public enum Template {
        /// Template
        public static var title: String { return L10n.tr("Localizable", "app_intents.render_template.template.title") }
      }
    }
    public enum Scene {
      /// Scene
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.scene.type_name") }
    }
    public enum Scenes {
      /// Activates a Home Assistant scene, which sets several devices to a saved state at once
      public static var description: String { return L10n.tr("Localizable", "app_intents.scenes.description") }
      /// Run Scene
      public static var title: String { return L10n.tr("Localizable", "app_intents.scenes.title") }
      public enum FailureMessage {
        /// Scene "%@" failed to execute, please check your logs.
        public static func content(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.scenes.failure_message.content", String(describing: p1))
        }
      }
      public enum Icon {
        /// Icon
        public static var title: String { return L10n.tr("Localizable", "app_intents.scenes.icon.title") }
      }
      public enum Parameter {
        public enum Scene {
          /// The scene to activate, by the name it has in Home Assistant
          public static var description: String { return L10n.tr("Localizable", "app_intents.scenes.parameter.scene.description") }
          /// Scene
          public static var title: String { return L10n.tr("Localizable", "app_intents.scenes.parameter.scene.title") }
        }
      }
      public enum RequiresConfirmationBeforeRun {
        /// Requires manual confirmation before running the scene.
        public static var description: String { return L10n.tr("Localizable", "app_intents.scenes.requires_confirmation_before_run.description") }
        /// Confirm before run
        public static var title: String { return L10n.tr("Localizable", "app_intents.scenes.requires_confirmation_before_run.title") }
      }
      public enum Scene {
        /// Scene
        public static var title: String { return L10n.tr("Localizable", "app_intents.scenes.scene.title") }
      }
      public enum SuccessMessage {
        /// Scene "%@" executed.
        public static func content(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.scenes.success_message.content", String(describing: p1))
        }
      }
    }
    public enum Script {
      /// Script
      public static var typeName: String { return L10n.tr("Localizable", "app_intents.script.type_name") }
    }
    public enum Scripts {
      /// Runs a Home Assistant script, a saved sequence of actions
      public static var description: String { return L10n.tr("Localizable", "app_intents.scripts.description") }
      public enum FailureMessage {
        /// Script "%@" failed to execute, please check your logs.
        public static func content(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.scripts.failure_message.content", String(describing: p1))
        }
      }
      public enum HapticConfirmation {
        /// Haptic confirmation
        public static var title: String { return L10n.tr("Localizable", "app_intents.scripts.haptic_confirmation.title") }
      }
      public enum Icon {
        /// Icon
        public static var title: String { return L10n.tr("Localizable", "app_intents.scripts.icon.title") }
      }
      public enum RequiresConfirmationBeforeRun {
        /// Requires manual confirmation before running the script.
        public static var description: String { return L10n.tr("Localizable", "app_intents.scripts.requires_confirmation_before_run.description") }
        /// Confirm before run
        public static var title: String { return L10n.tr("Localizable", "app_intents.scripts.requires_confirmation_before_run.title") }
      }
      public enum Script {
        /// The script to run, by the name it has in Home Assistant
        public static var description: String { return L10n.tr("Localizable", "app_intents.scripts.script.description") }
        /// Run Script
        public static var title: String { return L10n.tr("Localizable", "app_intents.scripts.script.title") }
      }
      public enum ShowConfirmationDialog {
        /// Shows confirmation notification after executed
        public static var description: String { return L10n.tr("Localizable", "app_intents.scripts.show_confirmation_dialog.description") }
        /// Confirmation notification
        public static var title: String { return L10n.tr("Localizable", "app_intents.scripts.show_confirmation_dialog.title") }
      }
      public enum SuccessMessage {
        /// Script "%@" executed.
        public static func content(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_intents.scripts.success_message.content", String(describing: p1))
        }
      }
    }
    public enum Server {
      /// Server
      public static var title: String { return L10n.tr("Localizable", "app_intents.server.title") }
    }
    public enum SetBrightness {
      /// Sets a light's brightness as a percentage
      public static var description: String { return L10n.tr("Localizable", "app_intents.set_brightness.description") }
      /// Set brightness
      public static var title: String { return L10n.tr("Localizable", "app_intents.set_brightness.title") }
      public enum Parameter {
        /// Brightness
        public static var brightness: String { return L10n.tr("Localizable", "app_intents.set_brightness.parameter.brightness") }
        public enum Brightness {
          /// The brightness as a percentage, from 1 to 100
          public static var description: String { return L10n.tr("Localizable", "app_intents.set_brightness.parameter.brightness.description") }
        }
        public enum Light {
          /// The light to dim or brighten
          public static var description: String { return L10n.tr("Localizable", "app_intents.set_brightness.parameter.light.description") }
        }
      }
    }
    public enum SetTemperature {
      /// Sets a thermostat's target temperature, in the unit your server uses
      public static var description: String { return L10n.tr("Localizable", "app_intents.set_temperature.description") }
      /// Set temperature
      public static var title: String { return L10n.tr("Localizable", "app_intents.set_temperature.title") }
      public enum Parameter {
        /// Thermostat
        public static var entity: String { return L10n.tr("Localizable", "app_intents.set_temperature.parameter.entity") }
        /// Temperature
        public static var temperature: String { return L10n.tr("Localizable", "app_intents.set_temperature.parameter.temperature") }
        public enum Entity {
          /// The thermostat to adjust
          public static var description: String { return L10n.tr("Localizable", "app_intents.set_temperature.parameter.entity.description") }
        }
        public enum Temperature {
          /// The target temperature, as a number in the unit the home uses
          public static var description: String { return L10n.tr("Localizable", "app_intents.set_temperature.parameter.temperature.description") }
        }
      }
    }
    public enum ShowConfirmationDialog {
      /// Shows confirmation notification after executed
      public static var description: String { return L10n.tr("Localizable", "app_intents.show_confirmation_dialog.description") }
      /// Confirmation notification
      public static var title: String { return L10n.tr("Localizable", "app_intents.show_confirmation_dialog.title") }
    }
    public enum ShowEntityDetails {
      /// Opens a device or sensor in Home Assistant to show its details and controls, without changing it
      public static var description: String { return L10n.tr("Localizable", "app_intents.show_entity_details.description") }
      /// Show Entity Details
      public static var title: String { return L10n.tr("Localizable", "app_intents.show_entity_details.title") }
      public enum Parameter {
        /// Entity
        public static var entity: String { return L10n.tr("Localizable", "app_intents.show_entity_details.parameter.entity") }
        public enum Entity {
          /// The device or sensor to show, such as a light, a door, a thermostat or a camera
          public static var description: String { return L10n.tr("Localizable", "app_intents.show_entity_details.parameter.entity.description") }
        }
      }
    }
    public enum State {
      /// Target state
      public static var target: String { return L10n.tr("Localizable", "app_intents.state.target") }
      /// Toggle
      public static var toggle: String { return L10n.tr("Localizable", "app_intents.state.toggle") }
    }
    public enum Switch {
      /// Switch
      public static var title: String { return L10n.tr("Localizable", "app_intents.switch.title") }
    }
    public enum Thermostat {
      public enum Entity {
        /// Thermostat
        public static var name: String { return L10n.tr("Localizable", "app_intents.thermostat.entity.name") }
      }
    }
    public enum Toggle {
      /// Flips an entity to its opposite state
      public static var description: String { return L10n.tr("Localizable", "app_intents.toggle.description") }
      /// Toggle
      public static var title: String { return L10n.tr("Localizable", "app_intents.toggle.title") }
    }
    public enum TurnOff {
      /// Turns off a light, switch or fan, or closes a cover
      public static var description: String { return L10n.tr("Localizable", "app_intents.turn_off.description") }
      /// Turn off
      public static var title: String { return L10n.tr("Localizable", "app_intents.turn_off.title") }
    }
    public enum TurnOn {
      /// Turns on a light, switch or fan, or opens a cover
      public static var description: String { return L10n.tr("Localizable", "app_intents.turn_on.description") }
      /// Turn on
      public static var title: String { return L10n.tr("Localizable", "app_intents.turn_on.title") }
    }
    public enum TurnOnOff {
      /// Turns a light, switch or fan on or off, or opens and closes a cover
      public static var description: String { return L10n.tr("Localizable", "app_intents.turn_on_off.description") }
      /// Turn on or off
      public static var title: String { return L10n.tr("Localizable", "app_intents.turn_on_off.title") }
      public enum Action {
        /// Whether to turn it on, turn it off, or switch it to the opposite of what it is now
        public static var description: String { return L10n.tr("Localizable", "app_intents.turn_on_off.action.description") }
        /// Action
        public static var name: String { return L10n.tr("Localizable", "app_intents.turn_on_off.action.name") }
        /// Turn off
        public static var off: String { return L10n.tr("Localizable", "app_intents.turn_on_off.action.off") }
        /// Turn on
        public static var on: String { return L10n.tr("Localizable", "app_intents.turn_on_off.action.on") }
        /// Toggle
        public static var toggle: String { return L10n.tr("Localizable", "app_intents.turn_on_off.action.toggle") }
      }
      public enum Description {
        /// Turns a light, switch, fan or other device on or off
        public static var v2: String { return L10n.tr("Localizable", "app_intents.turn_on_off.description.v2") }
      }
    }
    public enum UpdateLocation {
      /// Send a location update to Home Assistant
      public static var description: String { return L10n.tr("Localizable", "app_intents.update_location.description") }
      /// Updated location on all servers
      public static var success: String { return L10n.tr("Localizable", "app_intents.update_location.success") }
      /// Update location
      public static var title: String { return L10n.tr("Localizable", "app_intents.update_location.title") }
      public enum Location {
        /// Location
        public static var title: String { return L10n.tr("Localizable", "app_intents.update_location.location.title") }
      }
    }
    public enum UpdateSensors {
      /// Send a sensor update to Home Assistant
      public static var description: String { return L10n.tr("Localizable", "app_intents.update_sensors.description") }
      /// Updated sensors on all servers
      public static var success: String { return L10n.tr("Localizable", "app_intents.update_sensors.success") }
      /// Update sensors
      public static var title: String { return L10n.tr("Localizable", "app_intents.update_sensors.title") }
    }
    public enum WatchAssist {
      /// Opens Assist using the pipeline configured for the watch
      public static var description: String { return L10n.tr("Localizable", "app_intents.watch_assist.description") }
      /// Assist
      public static var title: String { return L10n.tr("Localizable", "app_intents.watch_assist.title") }
    }
  }

  public enum AppMigration {
    public enum Announcement {
      /// Home Assistant is moving to the Open Home Foundation app on the App Store. Transfer your servers and settings to it in a few seconds. Everything stays on this device.
      public static var body: String { return L10n.tr("Localizable", "app_migration.announcement.body") }
      /// Not now
      public static var laterButton: String { return L10n.tr("Localizable", "app_migration.announcement.later_button") }
      /// Home Assistant has moved
      public static var title: String { return L10n.tr("Localizable", "app_migration.announcement.title") }
      /// Transfer
      public static var transferButton: String { return L10n.tr("Localizable", "app_migration.announcement.transfer_button") }
    }
    public enum Complete {
      /// Your setup is now in this app and you are signed in.
      public static var body: String { return L10n.tr("Localizable", "app_migration.complete.body") }
      /// Your settings are now in this app. Your existing app had no servers to sign in to.
      public static var bodyNoServers: String { return L10n.tr("Localizable", "app_migration.complete.body_no_servers") }
      /// Continue
      public static var continueButton: String { return L10n.tr("Localizable", "app_migration.complete.continue_button") }
      /// Erase existing app
      public static var eraseButton: String { return L10n.tr("Localizable", "app_migration.complete.erase_button") }
      /// Keep it for now
      public static var keepPreviousAppButton: String { return L10n.tr("Localizable", "app_migration.complete.keep_previous_app_button") }
      /// 1 server transferred
      public static var serverSingle: String { return L10n.tr("Localizable", "app_migration.complete.server_single") }
      /// %d servers transferred
      public static func serversTransferred(_ p1: Int) -> String {
        return L10n.tr("Localizable", "app_migration.complete.servers_transferred", p1)
      }
      /// Transfer complete
      public static var title: String { return L10n.tr("Localizable", "app_migration.complete.title") }
      public enum Erased {
        /// It holds nothing any more. Delete it from your Home Screen when you like.
        public static var body: String { return L10n.tr("Localizable", "app_migration.complete.erased.body") }
        /// Existing app erased
        public static var title: String { return L10n.tr("Localizable", "app_migration.complete.erased.title") }
      }
      public enum Section {
        /// Next steps
        public static var nextSteps: String { return L10n.tr("Localizable", "app_migration.complete.section.next_steps") }
      }
    }
    public enum Error {
      /// Your existing app cancelled the transfer.
      public static var declined: String { return L10n.tr("Localizable", "app_migration.error.declined") }
      /// The transfer could not be read. Try again.
      public static var invalidPayload: String { return L10n.tr("Localizable", "app_migration.error.invalid_payload") }
      /// The Open Home Foundation app could not be opened.
      public static var newAppUnavailable: String { return L10n.tr("Localizable", "app_migration.error.new_app_unavailable") }
      /// Nothing was received from your existing app.
      public static var noPayload: String { return L10n.tr("Localizable", "app_migration.error.no_payload") }
      /// Nothing was received from your existing app. If iOS asked to allow a paste, choose Allow Paste and try again.
      public static var noPayloadAllowPaste: String { return L10n.tr("Localizable", "app_migration.error.no_payload_allow_paste") }
      /// Your existing app has already been erased, so there is nothing left to transfer. Set this app up from scratch.
      public static var previousAppErased: String { return L10n.tr("Localizable", "app_migration.error.previous_app_erased") }
      /// Your existing Home Assistant app could not be opened.
      public static var previousAppUnavailable: String { return L10n.tr("Localizable", "app_migration.error.previous_app_unavailable") }
      /// Update your existing Home Assistant app before transferring.
      public static var unsupportedVersion: String { return L10n.tr("Localizable", "app_migration.error.unsupported_version") }
      /// The transfer did not match the request from this app.
      public static var wrongSession: String { return L10n.tr("Localizable", "app_migration.error.wrong_session") }
    }
    public enum Export {
      /// The Open Home Foundation app is asking to receive your setup. Nothing leaves this device.
      public static var body: String { return L10n.tr("Localizable", "app_migration.export.body") }
      /// Do it later
      public static var laterButton: String { return L10n.tr("Localizable", "app_migration.export.later_button") }
      /// Transfer to the Open Home Foundation app
      public static var title: String { return L10n.tr("Localizable", "app_migration.export.title") }
      /// Transfer
      public static var transferButton: String { return L10n.tr("Localizable", "app_migration.export.transfer_button") }
      public enum Erased {
        /// Your setup lives in the Open Home Foundation app now. You can delete this app from your Home Screen.
        public static var body: String { return L10n.tr("Localizable", "app_migration.export.erased.body") }
        /// Open the new app
        public static var openButton: String { return L10n.tr("Localizable", "app_migration.export.erased.open_button") }
        /// This app is now empty
        public static var title: String { return L10n.tr("Localizable", "app_migration.export.erased.title") }
      }
      public enum Failed {
        /// Try again
        public static var retryButton: String { return L10n.tr("Localizable", "app_migration.export.failed.retry_button") }
        /// The Open Home Foundation app could not receive the transfer
        public static var title: String { return L10n.tr("Localizable", "app_migration.export.failed.title") }
      }
      public enum HandedOff {
        /// Open the app
        public static var openButton: String { return L10n.tr("Localizable", "app_migration.export.handed_off.open_button") }
        /// Transfer sent
        public static var title: String { return L10n.tr("Localizable", "app_migration.export.handed_off.title") }
        /// Transfer again
        public static var transferAgainButton: String { return L10n.tr("Localizable", "app_migration.export.handed_off.transfer_again_button") }
        /// Go to the Open Home Foundation app and check that your servers and settings are there. When everything works, delete this app from your Home Screen.
        public static var verifyBody: String { return L10n.tr("Localizable", "app_migration.export.handed_off.verify_body") }
      }
      public enum Section {
        /// This transfer includes
        public static var includes: String { return L10n.tr("Localizable", "app_migration.export.section.includes") }
      }
      public enum TransferAgainConfirmation {
        /// Transfer again
        public static var confirmButton: String { return L10n.tr("Localizable", "app_migration.export.transfer_again_confirmation.confirm_button") }
        /// Everything already transferred to the Open Home Foundation app is removed there, and this app sends your setup once more.
        public static var resetBody: String { return L10n.tr("Localizable", "app_migration.export.transfer_again_confirmation.reset_body") }
        /// Transfer again?
        public static var title: String { return L10n.tr("Localizable", "app_migration.export.transfer_again_confirmation.title") }
      }
    }
    public enum FollowUp {
      public enum DeletePreviousApp {
        /// Remove it once everything works here.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.follow_up.delete_previous_app.explanation") }
        /// Delete your existing app
        public static var title: String { return L10n.tr("Localizable", "app_migration.follow_up.delete_previous_app.title") }
      }
      public enum HomeScreenWidgets {
        /// Add them to your Home Screen again. What they show comes with you.
        public static var placeExplanation: String { return L10n.tr("Localizable", "app_migration.follow_up.home_screen_widgets.place_explanation") }
        /// Home Screen widgets
        public static var title: String { return L10n.tr("Localizable", "app_migration.follow_up.home_screen_widgets.title") }
      }
      public enum Permissions {
        /// Location, notifications and camera access.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.follow_up.permissions.explanation") }
        /// Permissions
        public static var title: String { return L10n.tr("Localizable", "app_migration.follow_up.permissions.title") }
      }
      public enum Shortcuts {
        /// Recreate Shortcuts that used your existing app.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.follow_up.shortcuts.explanation") }
        /// Siri and Shortcuts
        public static var title: String { return L10n.tr("Localizable", "app_migration.follow_up.shortcuts.title") }
      }
      public enum WatchApp {
        /// Install it on your watch and add complications to your watch faces again. What they show comes with you.
        public static var reinstallExplanation: String { return L10n.tr("Localizable", "app_migration.follow_up.watch_app.reinstall_explanation") }
        /// Apple Watch app
        public static var title: String { return L10n.tr("Localizable", "app_migration.follow_up.watch_app.title") }
      }
    }
    public enum GetNewApp {
      /// Back
      public static var backButton: String { return L10n.tr("Localizable", "app_migration.get_new_app.back_button") }
      /// Install the Open Home Foundation app from the App Store, then come back here. The transfer starts as soon as it is on this device.
      public static var body: String { return L10n.tr("Localizable", "app_migration.get_new_app.body") }
      /// I have installed it
      public static var installedButton: String { return L10n.tr("Localizable", "app_migration.get_new_app.installed_button") }
      /// Get the app
      public static var storeButton: String { return L10n.tr("Localizable", "app_migration.get_new_app.store_button") }
      /// Get the Open Home Foundation app first
      public static var title: String { return L10n.tr("Localizable", "app_migration.get_new_app.title") }
      public enum NotFound {
        /// Install it from the App Store and open this screen again.
        public static var body: String { return L10n.tr("Localizable", "app_migration.get_new_app.not_found.body") }
        /// The Open Home Foundation app is not on this device yet
        public static var title: String { return L10n.tr("Localizable", "app_migration.get_new_app.not_found.title") }
      }
    }
    public enum Import {
      /// Cancel
      public static var cancelButton: String { return L10n.tr("Localizable", "app_migration.import.cancel_button") }
      public enum Failed {
        /// Set up manually
        public static var manualButton: String { return L10n.tr("Localizable", "app_migration.import.failed.manual_button") }
        /// Try again
        public static var retryButton: String { return L10n.tr("Localizable", "app_migration.import.failed.retry_button") }
        /// The transfer did not complete
        public static var title: String { return L10n.tr("Localizable", "app_migration.import.failed.title") }
        public enum ManualConfirmation {
          /// Your setup stays in your existing app and is not transferred. Once this app is set up, delete your existing app from your Home Screen.
          public static var body: String { return L10n.tr("Localizable", "app_migration.import.failed.manual_confirmation.body") }
          /// Set up manually
          public static var confirmButton: String { return L10n.tr("Localizable", "app_migration.import.failed.manual_confirmation.confirm_button") }
          /// Set up this app from scratch?
          public static var title: String { return L10n.tr("Localizable", "app_migration.import.failed.manual_confirmation.title") }
        }
      }
      public enum OpenCheck {
        /// This app asked iOS to open your existing Home Assistant app so it can send your setup. If it did not open, ask again.
        public static var body: String { return L10n.tr("Localizable", "app_migration.import.open_check.body") }
        /// Open again
        public static var retryButton: String { return L10n.tr("Localizable", "app_migration.import.open_check.retry_button") }
        /// Did the old app open?
        public static var title: String { return L10n.tr("Localizable", "app_migration.import.open_check.title") }
      }
      public enum Replace {
        /// This app is already set up with %@. The transfer your existing app sent replaces everything this app holds now.
        public static func body(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_migration.import.replace.body", String(describing: p1))
        }
        /// The transfer brings %@. Replacing cannot be undone.
        public static func incoming(_ p1: Any) -> String {
          return L10n.tr("Localizable", "app_migration.import.replace.incoming", String(describing: p1))
        }
        /// Keep this app's setup
        public static var keepButton: String { return L10n.tr("Localizable", "app_migration.import.replace.keep_button") }
        /// no servers
        public static var noServers: String { return L10n.tr("Localizable", "app_migration.import.replace.no_servers") }
        /// Replace with the transfer
        public static var replaceButton: String { return L10n.tr("Localizable", "app_migration.import.replace.replace_button") }
        /// Replace this app's setup?
        public static var title: String { return L10n.tr("Localizable", "app_migration.import.replace.title") }
      }
      public enum Waiting {
        /// Confirm the transfer in your existing Home Assistant app. You will be brought back here automatically.
        public static var body: String { return L10n.tr("Localizable", "app_migration.import.waiting.body") }
        /// Open your existing app
        public static var openButton: String { return L10n.tr("Localizable", "app_migration.import.waiting.open_button") }
        /// Waiting for your existing app
        public static var title: String { return L10n.tr("Localizable", "app_migration.import.waiting.title") }
      }
    }
    public enum Intro {
      /// Home Assistant has moved to the Open Home Foundation. Bring your servers and settings over from your existing app in a few seconds. Everything stays on this device.
      public static var body: String { return L10n.tr("Localizable", "app_migration.intro.body") }
      /// Continue
      public static var continueButton: String { return L10n.tr("Localizable", "app_migration.intro.continue_button") }
      /// Not now
      public static var skipButton: String { return L10n.tr("Localizable", "app_migration.intro.skip_button") }
      /// Transfer your setup
      public static var title: String { return L10n.tr("Localizable", "app_migration.intro.title") }
    }
    public enum Item {
      public enum AppSettings {
        /// Privacy, location, appearance, gestures.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.item.app_settings.explanation") }
        /// App settings
        public static var title: String { return L10n.tr("Localizable", "app_migration.item.app_settings.title") }
      }
      public enum CompanionChoices {
        /// Which entities and actions your Watch, CarPlay and widgets show.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.item.companion_choices.explanation") }
        /// Watch, CarPlay and widget choices
        public static var title: String { return L10n.tr("Localizable", "app_migration.item.companion_choices.title") }
      }
      public enum NfcTags {
        /// Approved tags and icon quick actions.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.item.nfc_tags.explanation") }
        /// NFC tags and quick actions
        public static var title: String { return L10n.tr("Localizable", "app_migration.item.nfc_tags.title") }
      }
      public enum Notifications {
        /// Actionable categories and snooze actions.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.item.notifications.explanation") }
        /// Notification categories
        public static var title: String { return L10n.tr("Localizable", "app_migration.item.notifications.title") }
      }
      public enum Servers {
        /// Stay signed in to every server.
        public static var explanation: String { return L10n.tr("Localizable", "app_migration.item.servers.explanation") }
        /// Servers and sign-ins
        public static var title: String { return L10n.tr("Localizable", "app_migration.item.servers.title") }
      }
    }
    public enum NoServers {
      /// The Home Assistant app is now published by the Open Home Foundation. This app no longer connects to a Home Assistant server. Install the Open Home Foundation app from the App Store and set up your home there.
      public static var movedBody: String { return L10n.tr("Localizable", "app_migration.no_servers.moved_body") }
      /// Home Assistant has moved to the Open Home Foundation
      public static var movedTitle: String { return L10n.tr("Localizable", "app_migration.no_servers.moved_title") }
    }
    public enum Overview {
      /// Start transfer
      public static var startButton: String { return L10n.tr("Localizable", "app_migration.overview.start_button") }
      /// What moves over
      public static var title: String { return L10n.tr("Localizable", "app_migration.overview.title") }
      public enum PasteNotice {
        /// Your setup is handed over through a protected paste. When the Open Home Foundation app opens, iOS asks whether it may paste from your existing app. Choose Allow Paste, otherwise nothing is transferred.
        public static var body: String { return L10n.tr("Localizable", "app_migration.overview.paste_notice.body") }
        /// Continue
        public static var continueButton: String { return L10n.tr("Localizable", "app_migration.overview.paste_notice.continue_button") }
        /// Allow the paste when iOS asks
        public static var title: String { return L10n.tr("Localizable", "app_migration.overview.paste_notice.title") }
      }
      public enum Section {
        /// Set up again manually
        public static var followUp: String { return L10n.tr("Localizable", "app_migration.overview.section.follow_up") }
        /// Comes with you
        public static var moves: String { return L10n.tr("Localizable", "app_migration.overview.section.moves") }
      }
    }
    public enum Permissions {
      /// Allow all
      public static var allowAllButton: String { return L10n.tr("Localizable", "app_migration.permissions.allow_all_button") }
      /// Allow
      public static var allowButton: String { return L10n.tr("Localizable", "app_migration.permissions.allow_button") }
      /// iOS treats this as a brand new app, so what you allowed in your existing app has to be allowed here once more.
      public static var body: String { return L10n.tr("Localizable", "app_migration.permissions.body") }
      /// Continue
      public static var continueButton: String { return L10n.tr("Localizable", "app_migration.permissions.continue_button") }
      /// Settings
      public static var settingsButton: String { return L10n.tr("Localizable", "app_migration.permissions.settings_button") }
      /// Not now
      public static var skipButton: String { return L10n.tr("Localizable", "app_migration.permissions.skip_button") }
      /// Allow permissions again
      public static var title: String { return L10n.tr("Localizable", "app_migration.permissions.title") }
      public enum Section {
        /// Allowed in your existing app
        public static var previousApp: String { return L10n.tr("Localizable", "app_migration.permissions.section.previous_app") }
      }
    }
    public enum Progress {
      /// This takes a few seconds. Nothing leaves this device.
      public static var footnote: String { return L10n.tr("Localizable", "app_migration.progress.footnote") }
      public enum Export {
        /// Copying your settings…
        public static var copying: String { return L10n.tr("Localizable", "app_migration.progress.export.copying") }
        /// Handing over to the Open Home Foundation app…
        public static var handingOver: String { return L10n.tr("Localizable", "app_migration.progress.export.handing_over") }
        /// Packaging your servers and sign-ins…
        public static var packaging: String { return L10n.tr("Localizable", "app_migration.progress.export.packaging") }
      }
      public enum Import {
        /// Applying your settings…
        public static var applying: String { return L10n.tr("Localizable", "app_migration.progress.import.applying") }
        /// Receiving your setup…
        public static var receiving: String { return L10n.tr("Localizable", "app_migration.progress.import.receiving") }
        /// Restoring servers and sign-ins…
        public static var restoring: String { return L10n.tr("Localizable", "app_migration.progress.import.restoring") }
      }
    }
  }

  public enum AppShortcuts {
    public enum ActivateScene {
      /// Activate Scene
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.activate_scene.title") }
    }
    public enum AskAssist {
      /// Ask Assist
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.ask_assist.title") }
    }
    public enum Close {
      /// Close
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.close.title") }
    }
    public enum GetEntityState {
      /// Get Entity State
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.get_entity_state.title") }
    }
    public enum Lock {
      /// Lock
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.lock.title") }
    }
    public enum Open {
      /// Open
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.open.title") }
    }
    public enum PerformAction {
      /// Perform Action
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.perform_action.title") }
    }
    public enum SetBrightness {
      /// Set Brightness
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.set_brightness.title") }
    }
    public enum SetTemperature {
      /// Set Temperature
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.set_temperature.title") }
    }
    public enum ShowEntity {
      /// Show Entity
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.show_entity.title") }
    }
    public enum TurnOff {
      /// Turn Off
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.turn_off.title") }
    }
    public enum TurnOn {
      /// Turn On
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.turn_on.title") }
    }
    public enum WhatIsOn {
      /// What Is On
      public static var title: String { return L10n.tr("Localizable", "app_shortcuts.what_is_on.title") }
    }
  }

  public enum Assist {
    public enum Button {
      public enum FinishRecording {
        /// Tap to finish recording...
        public static var title: String { return L10n.tr("Localizable", "assist.button.finish_recording.title") }
      }
      public enum Listening {
        /// Listening...
        public static var title: String { return L10n.tr("Localizable", "assist.button.listening.title") }
      }
    }
    public enum Carplay {
      public enum PlaybackHelp {
        /// If you encounter audio playback issues, open CarPlay settings in the Home Assistant Companion app, tap Advanced, open Assist, and change TTS Playback to Download and play.
        public static var message: String { return L10n.tr("Localizable", "assist.carplay.playback_help.message") }
        /// Audio Playback Help
        public static var title: String { return L10n.tr("Localizable", "assist.carplay.playback_help.title") }
        public enum ChangePlayback {
          /// Choose Download and play if Stream does not play audio in your car.
          public static var detail: String { return L10n.tr("Localizable", "assist.carplay.playback_help.change_playback.detail") }
          /// TTS Playback
          public static var title: String { return L10n.tr("Localizable", "assist.carplay.playback_help.change_playback.title") }
        }
        public enum GoToAdvanced {
          /// Open Advanced, then Assist.
          public static var detail: String { return L10n.tr("Localizable", "assist.carplay.playback_help.go_to_advanced.detail") }
          /// Advanced > Assist
          public static var title: String { return L10n.tr("Localizable", "assist.carplay.playback_help.go_to_advanced.title") }
        }
        public enum GoToTroubleshooting {
          /// Open Troubleshooting, then Assist.
          public static var detail: String { return L10n.tr("Localizable", "assist.carplay.playback_help.go_to_troubleshooting.detail") }
          /// Troubleshooting > Assist
          public static var title: String { return L10n.tr("Localizable", "assist.carplay.playback_help.go_to_troubleshooting.title") }
        }
        public enum OpenApp {
          /// Open CarPlay settings in the Home Assistant Companion app.
          public static var detail: String { return L10n.tr("Localizable", "assist.carplay.playback_help.open_app.detail") }
          /// Companion app
          public static var title: String { return L10n.tr("Localizable", "assist.carplay.playback_help.open_app.title") }
        }
      }
      public enum Processing {
        /// Processing...
        public static var title: String { return L10n.tr("Localizable", "assist.carplay.processing.title") }
      }
      public enum Responding {
        /// Responding...
        public static var title: String { return L10n.tr("Localizable", "assist.carplay.responding.title") }
      }
      public enum TapToRecord {
        /// Tap to record
        public static var title: String { return L10n.tr("Localizable", "assist.carplay.tap_to_record.title") }
      }
    }
    public enum Chat {
      public enum Menu {
        /// Edit
        public static var edit: String { return L10n.tr("Localizable", "assist.chat.menu.edit") }
        /// Replay
        public static var replay: String { return L10n.tr("Localizable", "assist.chat.menu.replay") }
      }
    }
    public enum Error {
      /// Couldn't read audio from the microphone. Try again, or use a different microphone.
      public static var audioConversion: String { return L10n.tr("Localizable", "assist.error.audio_conversion") }
      /// Failed to obtain Assist pipelines, please check your pipelines configuration.
      public static var pipelinesResponse: String { return L10n.tr("Localizable", "assist.error.pipelines_response") }
      /// This Assist pipeline has no speech-to-text engine. Choose a pipeline that has one, or enable on-device Speech-to-Text in Assist settings.
      public static var speechToTextUnsupported: String { return L10n.tr("Localizable", "assist.error.speech_to_text_unsupported") }
    }
    public enum ModernUi {
      public enum Header {
        /// Assist
        public static var title: String { return L10n.tr("Localizable", "assist.modern_ui.header.title") }
      }
      public enum Pipeline {
        /// Pipeline
        public static var label: String { return L10n.tr("Localizable", "assist.modern_ui.pipeline.label") }
      }
      public enum TextField {
        /// Ask me anything...
        public static var placeholder: String { return L10n.tr("Localizable", "assist.modern_ui.text_field.placeholder") }
      }
    }
    public enum PipelinesPicker {
      /// Assist Pipelines
      public static var title: String { return L10n.tr("Localizable", "assist.pipelines_picker.title") }
    }
    public enum Settings {
      /// Assist Settings
      public static var title: String { return L10n.tr("Localizable", "assist.settings.title") }
      public enum Labs {
        /// Labs
        public static var header: String { return L10n.tr("Localizable", "assist.settings.labs.header") }
      }
      public enum ModernUi {
        /// Enable the new modern interface design for Assist. This is a labs feature and may have limited functionality as well as it can be removed without previous notice.
        public static var footer: String { return L10n.tr("Localizable", "assist.settings.modern_ui.footer") }
        /// Labs
        public static var header: String { return L10n.tr("Localizable", "assist.settings.modern_ui.header") }
        /// Experimental UI
        public static var toggle: String { return L10n.tr("Localizable", "assist.settings.modern_ui.toggle") }
        public enum Theme {
          /// Theme
          public static var label: String { return L10n.tr("Localizable", "assist.settings.modern_ui.theme.label") }
        }
      }
      public enum OnDeviceStt {
        /// Use Apple's on-device speech recognition for improved privacy. Your voice will be processed locally and transcribed to text before being sent to your server. Not all languages are supported.
        public static var footer: String { return L10n.tr("Localizable", "assist.settings.on_device_stt.footer") }
        /// Language
        public static var language: String { return L10n.tr("Localizable", "assist.settings.on_device_stt.language") }
        /// On-device STT
        public static var title: String { return L10n.tr("Localizable", "assist.settings.on_device_stt.title") }
        /// Enable on-device Speech-to-Text
        public static var toggle: String { return L10n.tr("Localizable", "assist.settings.on_device_stt.toggle") }
      }
      public enum OnDeviceTts {
        /// Default
        public static var defaultVoice: String { return L10n.tr("Localizable", "assist.settings.on_device_tts.default_voice") }
        /// Use Apple's on-device speech synthesis for improved privacy. Text responses will be spoken locally without sending audio data to your server.
        public static var footer: String { return L10n.tr("Localizable", "assist.settings.on_device_tts.footer") }
        /// On-device TTS
        public static var title: String { return L10n.tr("Localizable", "assist.settings.on_device_tts.title") }
        /// Voice
        public static var voice: String { return L10n.tr("Localizable", "assist.settings.on_device_tts.voice") }
        public enum Quality {
          /// Enhanced
          public static var enhanced: String { return L10n.tr("Localizable", "assist.settings.on_device_tts.quality.enhanced") }
          /// Premium
          public static var premium: String { return L10n.tr("Localizable", "assist.settings.on_device_tts.quality.premium") }
        }
      }
      public enum Section {
        public enum Experimental {
          /// Experimental
          public static var title: String { return L10n.tr("Localizable", "assist.settings.section.experimental.title") }
        }
        public enum Labs {
          /// More
          public static var title: String { return L10n.tr("Localizable", "assist.settings.section.labs.title") }
        }
      }
      public enum StartMode {
        /// Auto
        public static var auto: String { return L10n.tr("Localizable", "assist.settings.start_mode.auto") }
        /// Controls how Assist starts when you trigger it from a Home Assistant dashboard. "Auto" follows what the dashboard asks for, while "Voice" and "Text" always override it. This does not apply to widgets, shortcuts or other app features.
        public static var footer: String { return L10n.tr("Localizable", "assist.settings.start_mode.footer") }
        /// Text
        public static var text: String { return L10n.tr("Localizable", "assist.settings.start_mode.text") }
        /// Assist start mode
        public static var title: String { return L10n.tr("Localizable", "assist.settings.start_mode.title") }
        /// Voice
        public static var voice: String { return L10n.tr("Localizable", "assist.settings.start_mode.voice") }
      }
      public enum TtsMute {
        /// When enabled, Assist will not play audio responses even if the pipeline has text-to-speech configured. You will still see text responses.
        public static var footer: String { return L10n.tr("Localizable", "assist.settings.tts_mute.footer") }
        /// Mute voice responses
        public static var toggle: String { return L10n.tr("Localizable", "assist.settings.tts_mute.toggle") }
      }
    }
    public enum TextField {
      /// Enter a request...
      public static var placeholder: String { return L10n.tr("Localizable", "assist.text_field.placeholder") }
    }
    public enum Watch {
      public enum AudioStream {
        /// Home Assistant never received the recording.
        public static var notReceived: String { return L10n.tr("Localizable", "assist.watch.audio_stream.not_received") }
        /// Server not found on iPhone.
        public static var serverNotFound: String { return L10n.tr("Localizable", "assist.watch.audio_stream.server_not_found") }
        /// The iPhone could not read the recording.
        public static var unreadable: String { return L10n.tr("Localizable", "assist.watch.audio_stream.unreadable") }
      }
      public enum MicButton {
        /// Tap to
        public static var title: String { return L10n.tr("Localizable", "assist.watch.mic_button.title") }
        public enum TapOrHold {
          /// Tap or hold to
          public static var title: String { return L10n.tr("Localizable", "assist.watch.mic_button.tap_or_hold.title") }
        }
      }
      public enum NotReachable {
        /// Assist requires iPhone connectivity. Your iPhone is currently unreachable.
        public static var title: String { return L10n.tr("Localizable", "assist.watch.not_reachable.title") }
      }
      public enum OnDeviceStt {
        /// No speech was recognized.
        public static var noSpeechRecognized: String { return L10n.tr("Localizable", "assist.watch.on_device_stt.no_speech_recognized") }
      }
      public enum Volume {
        /// Volume control
        public static var title: String { return L10n.tr("Localizable", "assist.watch.volume.title") }
      }
    }
  }

  public enum AssistPipelinePicker {
    /// No pipelines available
    public static var noPipelines: String { return L10n.tr("Localizable", "assist_pipeline_picker.no_pipelines") }
    /// Pick pipeline
    public static var placeholder: String { return L10n.tr("Localizable", "assist_pipeline_picker.placeholder") }
    /// Reload
    public static var reload: String { return L10n.tr("Localizable", "assist_pipeline_picker.reload") }
  }

  public enum CameraList {
    /// Cameras
    public static var title: String { return L10n.tr("Localizable", "camera_list.title") }
    public enum Edit {
      public enum Off {
        /// Edit
        public static var title: String { return L10n.tr("Localizable", "camera_list.edit.off.title") }
      }
      public enum On {
        /// Done
        public static var title: String { return L10n.tr("Localizable", "camera_list.edit.on.title") }
      }
    }
    public enum Empty {
      /// No camera entities found in your Home Assistant setup
      public static var message: String { return L10n.tr("Localizable", "camera_list.empty.message") }
      /// No Cameras
      public static var title: String { return L10n.tr("Localizable", "camera_list.empty.title") }
    }
    public enum NoResults {
      /// No cameras match your search
      public static var message: String { return L10n.tr("Localizable", "camera_list.no_results.message") }
      /// No Results
      public static var title: String { return L10n.tr("Localizable", "camera_list.no_results.title") }
    }
    public enum Reorder {
      public enum Section {
        /// Reorder sections
        public static var title: String { return L10n.tr("Localizable", "camera_list.reorder.section.title") }
      }
    }
    public enum Unavailable {
      /// Camera streaming is not available on Mac.
      public static var message: String { return L10n.tr("Localizable", "camera_list.unavailable.message") }
      /// Not Available on Mac
      public static var title: String { return L10n.tr("Localizable", "camera_list.unavailable.title") }
    }
  }

  public enum CameraMicrophone {
    public enum Errors {
      /// Unable to connect the microphone to the camera
      public static var connectionFailed: String { return L10n.tr("Localizable", "camera_microphone.errors.connection_failed") }
      /// The microphone stream was stopped
      public static var interrupted: String { return L10n.tr("Localizable", "camera_microphone.errors.interrupted") }
      /// Microphone access is needed to talk through the camera. You can allow it in Settings.
      public static var microphoneDenied: String { return L10n.tr("Localizable", "camera_microphone.errors.microphone_denied") }
      /// The camera could not start the microphone stream
      public static var signalingFailed: String { return L10n.tr("Localizable", "camera_microphone.errors.signaling_failed") }
      /// The camera took too long to respond
      public static var timedOut: String { return L10n.tr("Localizable", "camera_microphone.errors.timed_out") }
    }
  }

  public enum CameraPlayer {
    /// Camera
    public static var defaultCameraName: String { return L10n.tr("Localizable", "camera_player.default_camera_name") }
    public enum Errors {
      /// No stream available
      public static var noStreamAvailable: String { return L10n.tr("Localizable", "camera_player.errors.no_stream_available") }
      /// Unable to connect to Home Assistant
      public static var unableToConnectToServer: String { return L10n.tr("Localizable", "camera_player.errors.unable_to_connect_to_server") }
      /// Unknown error
      public static var unknown: String { return L10n.tr("Localizable", "camera_player.errors.unknown") }
    }
    public enum Notification {
      /// Tap to open camera
      public static var body: String { return L10n.tr("Localizable", "camera_player.notification.body") }
    }
    public enum Talkback {
      /// Connecting microphone
      public static var connecting: String { return L10n.tr("Localizable", "camera_player.talkback.connecting") }
      /// Start talking
      public static var start: String { return L10n.tr("Localizable", "camera_player.talkback.start") }
      /// Stop talking
      public static var stop: String { return L10n.tr("Localizable", "camera_player.talkback.stop") }
    }
  }

  public enum Cameras {
    /// No server found for camera: %@
    public static func noServerFound(_ p1: Any) -> String {
      return L10n.tr("Localizable", "cameras.no_server_found", String(describing: p1))
    }
  }

  public enum CarPlay {
    public enum Action {
      public enum Execute {
        /// Executing...
        public static var inProgress: String { return L10n.tr("Localizable", "carPlay.action.execute.in_progress") }
      }
      public enum Intro {
        public enum Item {
          /// Tap to continue on your iPhone
          public static var body: String { return L10n.tr("Localizable", "carPlay.action.intro.item.body") }
          /// Create your first action
          public static var title: String { return L10n.tr("Localizable", "carPlay.action.intro.item.title") }
        }
      }
    }
    public enum Cameras {
      public enum Requirement {
        /// Requires iOS 26.4 or later
        public static var subtitle: String { return L10n.tr("Localizable", "carPlay.cameras.requirement.subtitle") }
      }
      public enum VideoNotSupported {
        /// Video not supported
        public static var short: String { return L10n.tr("Localizable", "carPlay.cameras.video_not_supported.short") }
        /// Video is not supported in this CarPlay yet
        public static var title: String { return L10n.tr("Localizable", "carPlay.cameras.video_not_supported.title") }
      }
    }
    public enum Config {
      public enum QuickAccess {
        public enum Layout {
          public enum GridRequirement {
            /// Requires iOS 26 or later
            public static var subtitle: String { return L10n.tr("Localizable", "carPlay.config.quick_access.layout.grid_requirement.subtitle") }
          }
        }
        public enum ShowAddEditButtons {
          /// Show buttons to add and edit Quick Access items directly from the car.
          public static var footer: String { return L10n.tr("Localizable", "carPlay.config.quick_access.show_add_edit_buttons.footer") }
          /// Show Add and Edit buttons
          public static var title: String { return L10n.tr("Localizable", "carPlay.config.quick_access.show_add_edit_buttons.title") }
        }
      }
      public enum Tabs {
        /// Tabs
        public static var title: String { return L10n.tr("Localizable", "carPlay.config.tabs.title") }
        public enum Add {
          /// Add Tab
          public static var title: String { return L10n.tr("Localizable", "carPlay.config.tabs.add.title") }
        }
        public enum Dashboard {
          public enum Add {
            /// Add Dashboard
            public static var title: String { return L10n.tr("Localizable", "carPlay.config.tabs.dashboard.add.title") }
          }
          public enum Empty {
            /// No other dashboards found
            public static var title: String { return L10n.tr("Localizable", "carPlay.config.tabs.dashboard.empty.title") }
          }
        }
        public enum Maximum {
          /// CarPlay limits how many tabs are displayed in the car (up to %li, depending on the vehicle). Extra tabs won't be shown.
          public static func footer(_ p1: Int) -> String {
            return L10n.tr("Localizable", "carPlay.config.tabs.maximum.footer", p1)
          }
        }
        public enum Name {
          /// Tab Name
          public static var title: String { return L10n.tr("Localizable", "carPlay.config.tabs.name.title") }
        }
        public enum New {
          /// New Tab
          public static var title: String { return L10n.tr("Localizable", "carPlay.config.tabs.new.title") }
        }
      }
    }
    public enum Dashboard {
      public enum Empty {
        /// Nothing on this page can be shown in CarPlay
        public static var title: String { return L10n.tr("Localizable", "carPlay.dashboard.empty.title") }
      }
      public enum NotSupported {
        /// This dashboard can't be shown in CarPlay
        public static var title: String { return L10n.tr("Localizable", "carPlay.dashboard.not_supported.title") }
      }
    }
    public enum Debug {
      public enum DeleteDb {
        public enum Alert {
          /// Are you sure you want to delete CarPlay configuration? This can't be reverted
          public static var title: String { return L10n.tr("Localizable", "carPlay.debug.delete_db.alert.title") }
          public enum Failed {
            /// Failed to delete configuration, error: %@
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Localizable", "carPlay.debug.delete_db.alert.failed.message", String(describing: p1))
            }
          }
        }
        public enum Button {
          /// Delete CarPlay configuration
          public static var title: String { return L10n.tr("Localizable", "carPlay.debug.delete_db.button.title") }
        }
        public enum Reset {
          /// Reset configuration
          public static var title: String { return L10n.tr("Localizable", "carPlay.debug.delete_db.reset.title") }
        }
      }
      public enum Settings {
        /// CarPlay Debug
        public static var navigationTitle: String { return L10n.tr("Localizable", "carPlay.debug.settings.navigation_title") }
        /// Reset
        public static var reset: String { return L10n.tr("Localizable", "carPlay.debug.settings.reset") }
        /// CarPlay Debug Settings
        public static var rowTitle: String { return L10n.tr("Localizable", "carPlay.debug.settings.row_title") }
        public enum AssistSession {
          /// Allow Bluetooth A2DP
          public static var allowBluetoothA2dp: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.allow_bluetooth_a2dp") }
          /// Allow Bluetooth HFP
          public static var allowBluetoothHfp: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.allow_bluetooth_hfp") }
          /// Audio category
          public static var audioCategory: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.audio_category") }
          /// Audio mode
          public static var audioMode: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.audio_mode") }
          /// Duck others
          public static var duckOthers: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.duck_others") }
          /// These values apply when a new CarPlay Assist session starts.
          public static var footer: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.footer") }
          /// Interrupt spoken audio
          public static var interruptSpokenAudio: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.interrupt_spoken_audio") }
          /// Play recording indicator tone
          public static var playRecordingIndicatorTone: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.play_recording_indicator_tone") }
          /// Preferred sample rate
          public static var preferredSampleRate: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.preferred_sample_rate") }
          /// AudioRecorder manages audio session
          public static var recorderManagesAudioSession: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.recorder_manages_audio_session") }
          /// Assist Session
          public static var title: String { return L10n.tr("Localizable", "carPlay.debug.settings.assist_session.title") }
        }
        public enum Option {
          public enum AudioCategory {
            /// playAndRecord
            public static var playAndRecord: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_category.play_and_record") }
            /// playback
            public static var playback: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_category.playback") }
            /// record
            public static var record: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_category.record") }
          }
          public enum AudioMode {
            /// default
            public static var `default`: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_mode.default") }
            /// measurement
            public static var measurement: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_mode.measurement") }
            /// spokenAudio
            public static var spokenAudio: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_mode.spoken_audio") }
            /// voiceChat
            public static var voiceChat: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_mode.voice_chat") }
            /// voicePrompt
            public static var voicePrompt: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.audio_mode.voice_prompt") }
          }
          public enum PlaybackDelay {
            /// None
            public static var `none`: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.playback_delay.none") }
          }
          public enum TtsPlaybackStrategy {
            /// Download and play
            public static var downloadAndPlay: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.tts_playback_strategy.download_and_play") }
            /// Stream
            public static var stream: String { return L10n.tr("Localizable", "carPlay.debug.settings.option.tts_playback_strategy.stream") }
          }
        }
        public enum TtsAudioSession {
          /// Activate audio session before play
          public static var activateAudioSessionBeforePlay: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.activate_audio_session_before_play") }
          /// TTS allow Bluetooth A2DP
          public static var allowBluetoothA2dp: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.allow_bluetooth_a2dp") }
          /// TTS allow Bluetooth HFP
          public static var allowBluetoothHfp: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.allow_bluetooth_hfp") }
          /// TTS category
          public static var category: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.category") }
          /// Deactivate before reconfigure
          public static var deactivateBeforeReconfigure: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.deactivate_before_reconfigure") }
          /// TTS duck others
          public static var duckOthers: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.duck_others") }
          /// This section lets you force a dedicated TTS session reconfiguration, which is the most likely area if another app starting playback makes the response suddenly audible.
          public static var footer: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.footer") }
          /// TTS interrupt spoken audio
          public static var interruptSpokenAudio: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.interrupt_spoken_audio") }
          /// TTS mode
          public static var mode: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.mode") }
          /// Reconfigure before TTS
          public static var reconfigureBeforeTts: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.reconfigure_before_tts") }
          /// TTS Audio Session
          public static var title: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_audio_session.title") }
        }
        public enum TtsPlayback {
          /// AVPlayer waits to minimize stalling
          public static var avplayerWaitsToMinimizeStalling: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_playback.avplayer_waits_to_minimize_stalling") }
          /// Use the downloaded AVAudioPlayer strategy to determine whether the failure is tied to AVPlayer or remote URL playback.
          public static var footer: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_playback.footer") }
          /// Playback delay
          public static var playbackDelay: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_playback.playback_delay") }
          /// Playback strategy
          public static var playbackStrategy: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_playback.playback_strategy") }
          /// TTS Playback
          public static var title: String { return L10n.tr("Localizable", "carPlay.debug.settings.tts_playback.title") }
        }
      }
    }
    public enum Folder {
      public enum Empty {
        /// This folder is empty
        public static var title: String { return L10n.tr("Localizable", "carPlay.folder.empty.title") }
      }
    }
    public enum Labels {
      /// Already added
      public static var alreadyAddedServer: String { return L10n.tr("Localizable", "carPlay.labels.already_added_server") }
      /// No areas available
      public static var emptyAreaList: String { return L10n.tr("Localizable", "carPlay.labels.empty_area_list") }
      /// No Assist pipelines with both speech-to-text and text-to-speech available
      public static var emptyAssistList: String { return L10n.tr("Localizable", "carPlay.labels.empty_assist_list") }
      /// No domains available
      public static var emptyDomainList: String { return L10n.tr("Localizable", "carPlay.labels.empty_domain_list") }
      /// No servers available. Add a server in the app.
      public static var noServersAvailable: String { return L10n.tr("Localizable", "carPlay.labels.no_servers_available") }
      /// Select server
      public static var selectServer: String { return L10n.tr("Localizable", "carPlay.labels.select_server") }
      /// Servers
      public static var servers: String { return L10n.tr("Localizable", "carPlay.labels.servers") }
      public enum Settings {
        public enum Advanced {
          public enum Assist {
            public enum Section {
              /// Assist
              public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.advanced.assist.section.title") }
            }
            public enum TtsPlayback {
              /// In some cars, spoken responses may not play when 'Stream' is selected. If that happens, 'Download and play' can potentially fix it.
              public static var footer: String { return L10n.tr("Localizable", "carPlay.labels.settings.advanced.assist.tts_playback.footer") }
              /// TTS Playback
              public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.advanced.assist.tts_playback.title") }
            }
          }
          public enum Section {
            /// Advanced
            public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.advanced.section.title") }
            public enum Button {
              /// Use this option if your server data is not loaded properly.
              public static var detail: String { return L10n.tr("Localizable", "carPlay.labels.settings.advanced.section.button.detail") }
              /// Restart App
              public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.advanced.section.button.title") }
            }
          }
        }
        public enum MainServer {
          /// Main server
          public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.main_server.title") }
        }
        public enum Troubleshooting {
          /// Troubleshooting
          public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.title") }
          public enum Assist {
            public enum Section {
              /// Assist
              public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.assist.section.title") }
            }
            public enum TtsPlayback {
              /// In some cars, spoken responses may not play when 'Stream' is selected. If that happens, 'Download and play' can potentially fix it.
              public static var footer: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.assist.tts_playback.footer") }
              /// TTS Playback
              public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.assist.tts_playback.title") }
            }
          }
          public enum AssistAudio {
            /// Assist audio
            public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.assist_audio.title") }
          }
          public enum ForceClose {
            /// Force close app
            public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.force_close.title") }
          }
          public enum Section {
            /// Troubleshooting
            public static var title: String { return L10n.tr("Localizable", "carPlay.labels.settings.troubleshooting.section.title") }
          }
        }
      }
      public enum Tab {
        /// Settings
        public static var settings: String { return L10n.tr("Localizable", "carPlay.labels.tab.settings") }
      }
    }
    public enum Lock {
      public enum Confirmation {
        /// Are you sure you want to perform lock action on %@?
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "carPlay.lock.confirmation.title", String(describing: p1))
        }
      }
    }
    public enum Navigation {
      public enum Button {
        /// Next
        public static var next: String { return L10n.tr("Localizable", "carPlay.navigation.button.next") }
        /// Previous
        public static var previous: String { return L10n.tr("Localizable", "carPlay.navigation.button.previous") }
      }
      public enum Tab {
        /// Actions
        public static var actions: String { return L10n.tr("Localizable", "carPlay.navigation.tab.actions") }
        /// Areas
        public static var areas: String { return L10n.tr("Localizable", "carPlay.navigation.tab.areas") }
        /// Cameras
        public static var cameras: String { return L10n.tr("Localizable", "carPlay.navigation.tab.cameras") }
        /// Control
        public static var domains: String { return L10n.tr("Localizable", "carPlay.navigation.tab.domains") }
        /// Home
        public static var home: String { return L10n.tr("Localizable", "carPlay.navigation.tab.home") }
        /// Quick access
        public static var quickAccess: String { return L10n.tr("Localizable", "carPlay.navigation.tab.quick_access") }
        /// Settings
        public static var settings: String { return L10n.tr("Localizable", "carPlay.navigation.tab.settings") }
      }
    }
    public enum NoActions {
      /// Open iOS Companion App to create actions for CarPlay.
      public static var title: String { return L10n.tr("Localizable", "carPlay.no_actions.title") }
    }
    public enum NoEntities {
      /// No CarPlay compatible entities available.
      public static var title: String { return L10n.tr("Localizable", "carPlay.no_entities.title") }
    }
    public enum Notification {
      public enum Action {
        public enum Intro {
          /// Tap to create your first iOS Action
          public static var body: String { return L10n.tr("Localizable", "carPlay.notification.action.intro.body") }
          /// Create iOS Action
          public static var title: String { return L10n.tr("Localizable", "carPlay.notification.action.intro.title") }
        }
      }
      public enum QuickAccess {
        public enum Intro {
          /// Tap to create your CarPlay configuration.
          public static var body: String { return L10n.tr("Localizable", "carPlay.notification.quick_access.intro.body") }
          /// Create CarPlay configuration
          public static var title: String { return L10n.tr("Localizable", "carPlay.notification.quick_access.intro.title") }
        }
      }
    }
    public enum Operation {
      public enum Error {
        public enum Failed {
          /// Action failed
          public static var short: String { return L10n.tr("Localizable", "carPlay.operation.error.failed.short") }
          /// Home Assistant couldn't run that action
          public static var title: String { return L10n.tr("Localizable", "carPlay.operation.error.failed.title") }
        }
        public enum NoConnection {
          /// Not connected
          public static var short: String { return L10n.tr("Localizable", "carPlay.operation.error.no_connection.short") }
          /// Not connected to Home Assistant
          public static var title: String { return L10n.tr("Localizable", "carPlay.operation.error.no_connection.title") }
        }
        public enum TimedOut {
          /// No response
          public static var short: String { return L10n.tr("Localizable", "carPlay.operation.error.timed_out.short") }
          /// Home Assistant didn't respond in time
          public static var title: String { return L10n.tr("Localizable", "carPlay.operation.error.timed_out.title") }
        }
      }
    }
    public enum QuickAccess {
      public enum AddItem {
        /// Back
        public static var back: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.back") }
        /// Add item
        public static var button: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.button") }
        /// Add item
        public static var title: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.title") }
        public enum AssistPrompt {
          /// Assist prompts can only be created in the Home Assistant app on your iPhone.
          public static var message: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.assist_prompt.message") }
        }
        public enum Confirmation {
          /// For more customization, configure Quick Access in the Home Assistant app on your iPhone.
          public static var footer: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.confirmation.footer") }
          /// Add without confirmation
          public static var noConfirmation: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.confirmation.no_confirmation") }
          /// Require confirmation
          public static var require: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.confirmation.require") }
        }
        public enum Folder {
          /// Folders can only be created in the Home Assistant app on your iPhone.
          public static var message: String { return L10n.tr("Localizable", "carPlay.quick_access.add_item.folder.message") }
        }
      }
      public enum EditItem {
        /// Edit
        public static var button: String { return L10n.tr("Localizable", "carPlay.quick_access.edit_item.button") }
        /// Remove or edit items
        public static var subtitle: String { return L10n.tr("Localizable", "carPlay.quick_access.edit_item.subtitle") }
        /// Edit
        public static var title: String { return L10n.tr("Localizable", "carPlay.quick_access.edit_item.title") }
        public enum Confirmation {
          /// Don't require confirmation
          public static var noConfirmation: String { return L10n.tr("Localizable", "carPlay.quick_access.edit_item.confirmation.no_confirmation") }
        }
      }
      public enum Empty {
        /// Add items in the Home Assistant app on your iPhone.
        public static var body: String { return L10n.tr("Localizable", "carPlay.quick_access.empty.body") }
        /// No Quick Access items
        public static var title: String { return L10n.tr("Localizable", "carPlay.quick_access.empty.title") }
      }
      public enum Execute {
        /// Executing...
        public static var inProgress: String { return L10n.tr("Localizable", "carPlay.quick_access.execute.in_progress") }
      }
      public enum Intro {
        public enum Item {
          /// Tap to continue on your iPhone
          public static var body: String { return L10n.tr("Localizable", "carPlay.quick_access.intro.item.body") }
          /// Create your CarPlay configuration
          public static var title: String { return L10n.tr("Localizable", "carPlay.quick_access.intro.item.title") }
        }
      }
    }
    public enum State {
      public enum Loading {
        /// Loading…
        public static var title: String { return L10n.tr("Localizable", "carPlay.state.loading.title") }
      }
    }
    public enum Tabs {
      public enum Active {
        /// Active
        public static var title: String { return L10n.tr("Localizable", "carPlay.tabs.active.title") }
        public enum DeleteAction {
          /// Swipe left to remove tab
          public static var title: String { return L10n.tr("Localizable", "carPlay.tabs.active.delete_action.title") }
        }
      }
      public enum Inactive {
        /// Inactive
        public static var title: String { return L10n.tr("Localizable", "carPlay.tabs.inactive.title") }
      }
    }
    public enum Unlock {
      public enum Confirmation {
        /// Are you sure you want to perform unlock action on %@?
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "carPlay.unlock.confirmation.title", String(describing: p1))
        }
      }
    }
  }

  public enum Carplay {
    public enum Labels {
      /// Already added
      public static var alreadyAddedServer: String { return L10n.tr("Localizable", "carplay.labels.already_added_server") }
      /// No domains available
      public static var emptyDomainList: String { return L10n.tr("Localizable", "carplay.labels.empty_domain_list") }
      /// No servers available. Add a server in the app.
      public static var noServersAvailable: String { return L10n.tr("Localizable", "carplay.labels.no_servers_available") }
      /// Servers
      public static var servers: String { return L10n.tr("Localizable", "carplay.labels.servers") }
    }
    public enum Lock {
      public enum Confirmation {
        /// Are you sure you want to perform lock action on %@?
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "carplay.lock.confirmation.title", String(describing: p1))
        }
      }
    }
    public enum Navigation {
      public enum Button {
        /// Next
        public static var next: String { return L10n.tr("Localizable", "carplay.navigation.button.next") }
        /// Previous
        public static var previous: String { return L10n.tr("Localizable", "carplay.navigation.button.previous") }
      }
    }
    public enum Tab {
      public enum QuickAccess {
        /// Layout
        public static var layout: String { return L10n.tr("Localizable", "carplay.tab.quick_access.layout") }
      }
    }
    public enum Unlock {
      public enum Confirmation {
        /// Are you sure you want to perform unlock action on %@?
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "carplay.unlock.confirmation.title", String(describing: p1))
        }
      }
    }
  }

  public enum ClError {
    public enum Description {
      /// Deferred mode is not supported for the requested accuracy.
      public static var deferredAccuracyTooLow: String { return L10n.tr("Localizable", "cl_error.description.deferred_accuracy_too_low") }
      /// The request for deferred updates was canceled by your app or by the location manager.
      public static var deferredCanceled: String { return L10n.tr("Localizable", "cl_error.description.deferred_canceled") }
      /// Deferred mode does not support distance filters.
      public static var deferredDistanceFiltered: String { return L10n.tr("Localizable", "cl_error.description.deferred_distance_filtered") }
      /// The location manager did not enter deferred mode for an unknown reason.
      public static var deferredFailed: String { return L10n.tr("Localizable", "cl_error.description.deferred_failed") }
      /// The manager did not enter deferred mode since updates were already disabled/paused.
      public static var deferredNotUpdatingLocation: String { return L10n.tr("Localizable", "cl_error.description.deferred_not_updating_location") }
      /// Access to the location service was denied by the user.
      public static var denied: String { return L10n.tr("Localizable", "cl_error.description.denied") }
      /// The geocode request was canceled.
      public static var geocodeCanceled: String { return L10n.tr("Localizable", "cl_error.description.geocode_canceled") }
      /// The geocode request yielded no result.
      public static var geocodeFoundNoResult: String { return L10n.tr("Localizable", "cl_error.description.geocode_found_no_result") }
      /// The geocode request yielded a partial result.
      public static var geocodeFoundPartialResult: String { return L10n.tr("Localizable", "cl_error.description.geocode_found_partial_result") }
      /// The heading could not be determined.
      public static var headingFailure: String { return L10n.tr("Localizable", "cl_error.description.heading_failure") }
      /// The location manager was unable to obtain a location value right now.
      public static var locationUnknown: String { return L10n.tr("Localizable", "cl_error.description.location_unknown") }
      /// The network was unavailable or a network error occurred.
      public static var network: String { return L10n.tr("Localizable", "cl_error.description.network") }
      /// A general ranging error occurred.
      public static var rangingFailure: String { return L10n.tr("Localizable", "cl_error.description.ranging_failure") }
      /// Ranging is disabled.
      public static var rangingUnavailable: String { return L10n.tr("Localizable", "cl_error.description.ranging_unavailable") }
      /// Access to the region monitoring service was denied by the user.
      public static var regionMonitoringDenied: String { return L10n.tr("Localizable", "cl_error.description.region_monitoring_denied") }
      /// A registered region cannot be monitored.
      public static var regionMonitoringFailure: String { return L10n.tr("Localizable", "cl_error.description.region_monitoring_failure") }
      /// Core Location will deliver events but they may be delayed.
      public static var regionMonitoringResponseDelayed: String { return L10n.tr("Localizable", "cl_error.description.region_monitoring_response_delayed") }
      /// Core Location could not initialize the region monitoring feature immediately.
      public static var regionMonitoringSetupDelayed: String { return L10n.tr("Localizable", "cl_error.description.region_monitoring_setup_delayed") }
      /// Unknown Core Location error
      public static var unknown: String { return L10n.tr("Localizable", "cl_error.description.unknown") }
    }
  }

  public enum ClientEvents {
    /// No events
    public static var noEvents: String { return L10n.tr("Localizable", "client_events.no_events") }
    public enum EventType {
      /// All
      public static var all: String { return L10n.tr("Localizable", "client_events.event_type.all") }
      /// Background operation
      public static var backgroundOperation: String { return L10n.tr("Localizable", "client_events.event_type.background_operation") }
      /// Database
      public static var database: String { return L10n.tr("Localizable", "client_events.event_type.database") }
      /// Location Update
      public static var locationUpdate: String { return L10n.tr("Localizable", "client_events.event_type.location_update") }
      /// Network Request
      public static var networkRequest: String { return L10n.tr("Localizable", "client_events.event_type.networkRequest") }
      /// Notification
      public static var notification: String { return L10n.tr("Localizable", "client_events.event_type.notification") }
      /// Service Call
      public static var serviceCall: String { return L10n.tr("Localizable", "client_events.event_type.service_call") }
      /// Settings
      public static var settings: String { return L10n.tr("Localizable", "client_events.event_type.settings") }
      /// Unknown
      public static var unknown: String { return L10n.tr("Localizable", "client_events.event_type.unknown") }
      public enum Notification {
        /// Received a Push Notification: %@
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "client_events.event_type.notification.title", String(describing: p1))
        }
      }
    }
    public enum View {
      /// Clear
      public static var clear: String { return L10n.tr("Localizable", "client_events.view.clear") }
      public enum ClearConfirm {
        /// This cannot be undone.
        public static var message: String { return L10n.tr("Localizable", "client_events.view.clear_confirm.message") }
        /// Are you sure you want to clear all events?
        public static var title: String { return L10n.tr("Localizable", "client_events.view.clear_confirm.title") }
      }
    }
  }

  public enum Climate {
    public enum Control {
      /// Current: %@
      public static func currentValue(_ p1: Any) -> String {
        return L10n.tr("Localizable", "climate.control.current_value_%@", String(describing: p1))
      }
      /// Decrease
      public static var decrease: String { return L10n.tr("Localizable", "climate.control.decrease") }
      /// Increase
      public static var increase: String { return L10n.tr("Localizable", "climate.control.increase") }
      /// Target: %@
      public static func targetValue(_ p1: Any) -> String {
        return L10n.tr("Localizable", "climate.control.target_value_%@", String(describing: p1))
      }
      public enum FanMode {
        /// Fan mode
        public static var title: String { return L10n.tr("Localizable", "climate.control.fan_mode.title") }
      }
      public enum Humidity {
        /// Decrease humidity
        public static var decrease: String { return L10n.tr("Localizable", "climate.control.humidity.decrease") }
        /// Increase humidity
        public static var increase: String { return L10n.tr("Localizable", "climate.control.humidity.increase") }
        /// Humidity
        public static var title: String { return L10n.tr("Localizable", "climate.control.humidity.title") }
      }
      public enum Mode {
        /// Mode
        public static var title: String { return L10n.tr("Localizable", "climate.control.mode.title") }
      }
      public enum Modes {
        /// Modes
        public static var title: String { return L10n.tr("Localizable", "climate.control.modes.title") }
      }
      public enum PresetMode {
        /// Preset
        public static var title: String { return L10n.tr("Localizable", "climate.control.preset_mode.title") }
      }
      public enum SwingHorizontalMode {
        /// Horizontal swing
        public static var title: String { return L10n.tr("Localizable", "climate.control.swing_horizontal_mode.title") }
      }
      public enum SwingMode {
        /// Swing mode
        public static var title: String { return L10n.tr("Localizable", "climate.control.swing_mode.title") }
      }
      public enum Temperature {
        /// Decrease temperature
        public static var decrease: String { return L10n.tr("Localizable", "climate.control.temperature.decrease") }
        /// Increase temperature
        public static var increase: String { return L10n.tr("Localizable", "climate.control.temperature.increase") }
        /// Temperature
        public static var title: String { return L10n.tr("Localizable", "climate.control.temperature.title") }
      }
      public enum TemperatureHigh {
        /// Cool to
        public static var title: String { return L10n.tr("Localizable", "climate.control.temperature_high.title") }
      }
      public enum TemperatureLow {
        /// Heat to
        public static var title: String { return L10n.tr("Localizable", "climate.control.temperature_low.title") }
      }
    }
    public enum HvacMode {
      /// Auto
      public static var auto: String { return L10n.tr("Localizable", "climate.hvac_mode.auto") }
      /// Cool
      public static var cool: String { return L10n.tr("Localizable", "climate.hvac_mode.cool") }
      /// Dry
      public static var dry: String { return L10n.tr("Localizable", "climate.hvac_mode.dry") }
      /// Fan only
      public static var fanOnly: String { return L10n.tr("Localizable", "climate.hvac_mode.fan_only") }
      /// Heat
      public static var heat: String { return L10n.tr("Localizable", "climate.hvac_mode.heat") }
      /// Heat/Cool
      public static var heatCool: String { return L10n.tr("Localizable", "climate.hvac_mode.heat_cool") }
      /// Off
      public static var off: String { return L10n.tr("Localizable", "climate.hvac_mode.off") }
    }
  }

  public enum Component {
    /// More information
    public static var moreInformation: String { return L10n.tr("Localizable", "component.more_information") }
    public enum AbsoluteTime {
      /// Never
      public static var never: String { return L10n.tr("Localizable", "component.absolute_time.never") }
    }
    public enum AlarmPanel {
      /// Delete
      public static var delete: String { return L10n.tr("Localizable", "component.alarm_panel.delete") }
    }
    public enum Alert {
      /// Dismiss alert
      public static var dismiss: String { return L10n.tr("Localizable", "component.alert.dismiss") }
    }
    public enum Calendar {
      /// All day
      public static var allDay: String { return L10n.tr("Localizable", "component.calendar.all_day") }
    }
    public enum CalendarMonth {
      /// Has events
      public static var hasEvents: String { return L10n.tr("Localizable", "component.calendar_month.has_events") }
      /// Next month
      public static var nextMonth: String { return L10n.tr("Localizable", "component.calendar_month.next_month") }
      /// Previous month
      public static var previousMonth: String { return L10n.tr("Localizable", "component.calendar_month.previous_month") }
    }
    public enum Chip {
      /// Remove
      public static var remove: String { return L10n.tr("Localizable", "component.chip.remove") }
    }
    public enum CircularSlider {
      /// Adjust lower target
      public static var adjustLower: String { return L10n.tr("Localizable", "component.circular_slider.adjust_lower") }
      /// Adjust upper target
      public static var adjustUpper: String { return L10n.tr("Localizable", "component.circular_slider.adjust_upper") }
      /// Decrease
      public static var decrease: String { return L10n.tr("Localizable", "component.circular_slider.decrease") }
      /// Increase
      public static var increase: String { return L10n.tr("Localizable", "component.circular_slider.increase") }
    }
    public enum CollapsibleView {
      /// Collapse
      public static var collapse: String { return L10n.tr("Localizable", "component.collapsible_view.collapse") }
      /// Expand
      public static var expand: String { return L10n.tr("Localizable", "component.collapsible_view.expand") }
    }
    public enum ColorPicker {
      /// Less saturation
      public static var lessSaturation: String { return L10n.tr("Localizable", "component.color_picker.less_saturation") }
      /// More saturation
      public static var moreSaturation: String { return L10n.tr("Localizable", "component.color_picker.more_saturation") }
    }
    public enum Cover {
      /// Buttons
      public static var buttonsMode: String { return L10n.tr("Localizable", "component.cover.buttons_mode") }
      /// Position
      public static var positionMode: String { return L10n.tr("Localizable", "component.cover.position_mode") }
    }
    public enum Distribution {
      /// Show less
      public static var showLess: String { return L10n.tr("Localizable", "component.distribution.show_less") }
      /// Show more
      public static var showMore: String { return L10n.tr("Localizable", "component.distribution.show_more") }
    }
    public enum EnergyPeriod {
      /// Compare with previous period
      public static var compare: String { return L10n.tr("Localizable", "component.energy_period.compare") }
      /// Next period
      public static var next: String { return L10n.tr("Localizable", "component.energy_period.next") }
      /// Previous period
      public static var previous: String { return L10n.tr("Localizable", "component.energy_period.previous") }
    }
    public enum Light {
      /// Brightness
      public static var brightness: String { return L10n.tr("Localizable", "component.light.brightness") }
      /// Color
      public static var color: String { return L10n.tr("Localizable", "component.light.color") }
      /// Color temperature
      public static var colorTemperature: String { return L10n.tr("Localizable", "component.light.color_temperature") }
      /// Set white
      public static var setWhite: String { return L10n.tr("Localizable", "component.light.set_white") }
    }
    public enum Lock {
      /// Lock
      public static var lock: String { return L10n.tr("Localizable", "component.lock.lock") }
      /// Open door
      public static var openDoor: String { return L10n.tr("Localizable", "component.lock.open_door") }
      /// Really open?
      public static var openDoorConfirm: String { return L10n.tr("Localizable", "component.lock.open_door_confirm") }
      /// Door open
      public static var openDoorDone: String { return L10n.tr("Localizable", "component.lock.open_door_done") }
      /// Unlock
      public static var unlock: String { return L10n.tr("Localizable", "component.lock.unlock") }
    }
    public enum MediaControl {
      /// Mute
      public static var mute: String { return L10n.tr("Localizable", "component.media_control.mute") }
      /// Next
      public static var next: String { return L10n.tr("Localizable", "component.media_control.next") }
      /// Pause
      public static var pause: String { return L10n.tr("Localizable", "component.media_control.pause") }
      /// Play
      public static var play: String { return L10n.tr("Localizable", "component.media_control.play") }
      /// Previous
      public static var previous: String { return L10n.tr("Localizable", "component.media_control.previous") }
      /// All
      public static var repeatAll: String { return L10n.tr("Localizable", "component.media_control.repeat_all") }
      /// Repeat
      public static var repeatMode: String { return L10n.tr("Localizable", "component.media_control.repeat_mode") }
      /// Off
      public static var repeatOff: String { return L10n.tr("Localizable", "component.media_control.repeat_off") }
      /// One
      public static var repeatOne: String { return L10n.tr("Localizable", "component.media_control.repeat_one") }
      /// Shuffle
      public static var shuffle: String { return L10n.tr("Localizable", "component.media_control.shuffle") }
      /// Stop
      public static var stop: String { return L10n.tr("Localizable", "component.media_control.stop") }
      /// Track position
      public static var trackPosition: String { return L10n.tr("Localizable", "component.media_control.track_position") }
      /// Unmute
      public static var unmute: String { return L10n.tr("Localizable", "component.media_control.unmute") }
      /// Volume
      public static var volume: String { return L10n.tr("Localizable", "component.media_control.volume") }
      /// Volume down
      public static var volumeDown: String { return L10n.tr("Localizable", "component.media_control.volume_down") }
      /// Volume up
      public static var volumeUp: String { return L10n.tr("Localizable", "component.media_control.volume_up") }
    }
    public enum QrCode {
      /// Could not generate the QR code
      public static var failed: String { return L10n.tr("Localizable", "component.qr_code.failed") }
      /// QR code
      public static var label: String { return L10n.tr("Localizable", "component.qr_code.label") }
    }
    public enum QrScanner {
      /// Enter the code manually
      public static var manualInput: String { return L10n.tr("Localizable", "component.qr_scanner.manual_input") }
      /// Retry
      public static var retry: String { return L10n.tr("Localizable", "component.qr_scanner.retry") }
      /// Submit
      public static var submit: String { return L10n.tr("Localizable", "component.qr_scanner.submit") }
    }
    public enum Scene {
      /// Activate
      public static var activate: String { return L10n.tr("Localizable", "component.scene.activate") }
    }
    public enum StateToggle {
      /// Toggle
      public static var toggle: String { return L10n.tr("Localizable", "component.state_toggle.toggle") }
      /// Turn off
      public static var turnOff: String { return L10n.tr("Localizable", "component.state_toggle.turn_off") }
      /// Turn on
      public static var turnOn: String { return L10n.tr("Localizable", "component.state_toggle.turn_on") }
    }
    public enum TimeInput {
      /// Clear
      public static var clear: String { return L10n.tr("Localizable", "component.time_input.clear") }
    }
    public enum Timer {
      /// Cancel
      public static var cancel: String { return L10n.tr("Localizable", "component.timer.cancel") }
      /// Finish
      public static var finish: String { return L10n.tr("Localizable", "component.timer.finish") }
      /// Pause
      public static var pause: String { return L10n.tr("Localizable", "component.timer.pause") }
      /// Set
      public static var setDuration: String { return L10n.tr("Localizable", "component.timer.set_duration") }
      /// Start
      public static var start: String { return L10n.tr("Localizable", "component.timer.start") }
    }
    public enum Tip {
      /// Tip
      public static var `prefix`: String { return L10n.tr("Localizable", "component.tip.prefix") }
    }
    public enum Update {
      /// Clear skipped
      public static var clearSkipped: String { return L10n.tr("Localizable", "component.update.clear_skipped") }
      /// Update
      public static var install: String { return L10n.tr("Localizable", "component.update.install") }
      /// Read release announcement
      public static var releaseAnnouncement: String { return L10n.tr("Localizable", "component.update.release_announcement") }
      /// Skip
      public static var skip: String { return L10n.tr("Localizable", "component.update.skip") }
    }
    public enum Vacuum {
      /// By area
      public static var byArea: String { return L10n.tr("Localizable", "component.vacuum.by_area") }
      /// Cleaning
      public static var cleaning: String { return L10n.tr("Localizable", "component.vacuum.cleaning") }
    }
  }

  public enum Connection {
    public enum ActiveUrlType {
      public enum Toast {
        /// Using the external URL.
        public static var external: String { return L10n.tr("Localizable", "connection.active_url_type.toast.external") }
        /// Using the internal URL.
        public static var `internal`: String { return L10n.tr("Localizable", "connection.active_url_type.toast.internal") }
        /// No active URL is currently available for this server.
        public static var `none`: String { return L10n.tr("Localizable", "connection.active_url_type.toast.none") }
        /// Using Cloud Remote UI URL.
        public static var remoteUi: String { return L10n.tr("Localizable", "connection.active_url_type.toast.remote_ui") }
        /// Using %@ Remote UI URL.
        public static func remoteUiLink(_ p1: Any) -> String {
          return L10n.tr("Localizable", "connection.active_url_type.toast.remote_ui_link", String(describing: p1))
        }
        /// Connection type
        public static var title: String { return L10n.tr("Localizable", "connection.active_url_type.toast.title") }
      }
    }
    public enum Error {
      /// Uh oh! Looks like we are unable to establish a connection.
      public static var genericTitle: String { return L10n.tr("Localizable", "connection.error.generic_title") }
      public enum Details {
        /// Connection error
        public static var title: String { return L10n.tr("Localizable", "connection.error.details.title") }
        public enum Button {
          /// Copy to clipboard
          public static var clipboard: String { return L10n.tr("Localizable", "connection.error.details.button.clipboard") }
          /// Ask in Discord
          public static var discord: String { return L10n.tr("Localizable", "connection.error.details.button.discord") }
          /// Read documentation
          public static var doc: String { return L10n.tr("Localizable", "connection.error.details.button.doc") }
          /// Report issue in GitHub
          public static var github: String { return L10n.tr("Localizable", "connection.error.details.button.github") }
          /// Search in GitHub
          public static var searchGithub: String { return L10n.tr("Localizable", "connection.error.details.button.search_github") }
        }
        public enum Label {
          /// Code
          public static var code: String { return L10n.tr("Localizable", "connection.error.details.label.code") }
          /// Description
          public static var description: String { return L10n.tr("Localizable", "connection.error.details.label.description") }
          /// Domain
          public static var domain: String { return L10n.tr("Localizable", "connection.error.details.label.domain") }
        }
      }
      public enum FailedConnect {
        /// Check your connection and try again. If you are not at home make sure you have configured remote access.
        public static var subtitle: String { return L10n.tr("Localizable", "connection.error.failed_connect.subtitle") }
        /// We couldn't connect to Home Assistant
        public static var title: String { return L10n.tr("Localizable", "connection.error.failed_connect.title") }
        /// The app is currently connecting to
        public static var url: String { return L10n.tr("Localizable", "connection.error.failed_connect.url") }
        public enum Cloud {
          /// Make sure your Home Assistant Cloud subscription is active and connected to your server, you can verify that at [Nabu Casa](https://account.nabucasa.com)
          public static var title: String { return L10n.tr("Localizable", "connection.error.failed_connect.cloud.title") }
        }
        public enum CloudInactive {
          /// You have disabled Home Assistant Cloud use in the app, if you need it for remote access please open companion app settings and enable it.
          public static var title: String { return L10n.tr("Localizable", "connection.error.failed_connect.cloud_inactive.title") }
        }
        public enum CloudInactiveLink {
          /// You have disabled %@ use in the app, if you need it for remote access please open companion app settings and enable it.
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Localizable", "connection.error.failed_connect.cloud_inactive_link.title", String(describing: p1))
          }
        }
        public enum CloudLink {
          /// Make sure your %@ subscription is active and connected to your server, you can verify that at [Nabu Casa](https://account.nabucasa.com)
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Localizable", "connection.error.failed_connect.cloud_link.title", String(describing: p1))
          }
        }
      }
    }
    public enum Permission {
      public enum InternalUrl {
        /// If you still want to use the local URL and don't want to provide location permission, you can tap the button below, but please, be aware of the security risks.
        public static var footer: String { return L10n.tr("Localizable", "connection.permission.internal_url.footer") }
        /// Permission access
        public static var title: String { return L10n.tr("Localizable", "connection.permission.internal_url.title") }
        public enum Ignore {
          public enum Alert {
            /// Are you sure?
            public static var title: String { return L10n.tr("Localizable", "connection.permission.internal_url.ignore.alert.title") }
          }
        }
      }
    }
  }

  public enum ConnectionError {
    public enum AdvancedSection {
      /// Advanced
      public static var title: String { return L10n.tr("Localizable", "connection_error.advanced_section.title") }
    }
    public enum MoreDetailsSection {
      /// More details
      public static var title: String { return L10n.tr("Localizable", "connection_error.more_details_section.title") }
    }
    public enum OpenSettings {
      /// Open settings
      public static var title: String { return L10n.tr("Localizable", "connection_error.open_settings.title") }
    }
  }

  public enum ConnectionSecurityLevelBlock {
    /// Due to your connection security choice ('Most secure'), there's no URL that we are allowed to use.
    public static var body: String { return L10n.tr("Localizable", "connection_security_level_block.body") }
    /// Tip: Double check your device settings and app permissions. Make sure the app is allowed local network access and location access is set to 'Always' (so it also works in background) and 'Full' (so the app can identify which network you are using and detect your home network).
    public static var tip: String { return L10n.tr("Localizable", "connection_security_level_block.tip") }
    /// You're disconnected
    public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.title") }
    public enum ChangePreference {
      /// Change connection preference
      public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.change_preference.title") }
    }
    public enum OpenSettings {
      /// Open settings
      public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.open_settings.title") }
    }
    public enum Requirement {
      /// Missing requirements
      public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.requirement.title") }
      public enum HomeNetworkMissing {
        /// Configure local network
        public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.requirement.home_network_missing.title") }
      }
      public enum LearnMore {
        /// Learn more
        public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.requirement.learn_more.title") }
      }
      public enum LocationPermissionMissing {
        /// Grant location permission
        public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.requirement.location_permission_missing.title") }
      }
      public enum NotOnHomeNetwork {
        /// Connect to your home network
        public static var title: String { return L10n.tr("Localizable", "connection_security_level_block.requirement.not_on_home_network.title") }
      }
    }
  }

  public enum Connectivity {
    public enum Check {
      /// DNS Resolution
      public static var dns: String { return L10n.tr("Localizable", "connectivity.check.dns") }
      /// Port Reachability
      public static var port: String { return L10n.tr("Localizable", "connectivity.check.port") }
      /// Checking...
      public static var running: String { return L10n.tr("Localizable", "connectivity.check.running") }
      /// Server Connection
      public static var server: String { return L10n.tr("Localizable", "connectivity.check.server") }
      /// Skipped due to previous failure
      public static var skipped: String { return L10n.tr("Localizable", "connectivity.check.skipped") }
      /// TLS Certificate
      public static var tls: String { return L10n.tr("Localizable", "connectivity.check.tls") }
      public enum Dns {
        /// Resolving hostname to IP address
        public static var description: String { return L10n.tr("Localizable", "connectivity.check.dns.description") }
      }
      public enum Port {
        /// Checking if port is reachable
        public static var description: String { return L10n.tr("Localizable", "connectivity.check.port.description") }
      }
      public enum Server {
        /// Testing server connection
        public static var description: String { return L10n.tr("Localizable", "connectivity.check.server.description") }
      }
      public enum Tls {
        /// Validating TLS certificate
        public static var description: String { return L10n.tr("Localizable", "connectivity.check.tls.description") }
      }
    }
    public enum Diagnostics {
      /// Run checks
      public static var runChecks: String { return L10n.tr("Localizable", "connectivity.diagnostics.run_checks") }
      /// Start diagnostics
      public static var start: String { return L10n.tr("Localizable", "connectivity.diagnostics.start") }
      /// Connectivity diagnostics
      public static var title: String { return L10n.tr("Localizable", "connectivity.diagnostics.title") }
    }
  }

  public enum Database {
    public enum Problem {
      /// Delete Database & Quit App
      public static var delete: String { return L10n.tr("Localizable", "database.problem.delete") }
      /// Quit App
      public static var quit: String { return L10n.tr("Localizable", "database.problem.quit") }
      /// Database Error
      public static var title: String { return L10n.tr("Localizable", "database.problem.title") }
    }
  }

  public enum DatabaseUpdater {
    public enum Toast {
      /// Syncing server data... (%li/%li)
      public static func syncingWithProgress(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "database_updater.toast.syncing_with_progress", p1, p2)
      }
      /// Updating %@
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "database_updater.toast.title", String(describing: p1))
      }
    }
  }

  public enum Debug {
    public enum Reset {
      public enum EntitiesDatabase {
        /// Reset app entities database
        public static var title: String { return L10n.tr("Localizable", "debug.reset.entities_database.title") }
      }
    }
  }

  public enum Deeplink {
    /// Copied to clipboard
    public static var copied: String { return L10n.tr("Localizable", "deeplink.copied") }
    /// Copy to clipboard
    public static var copyToClipboard: String { return L10n.tr("Localizable", "deeplink.copy_to_clipboard") }
    /// Copy a link that opens this entity in the app.
    public static var description: String { return L10n.tr("Localizable", "deeplink.description") }
    /// Deeplink
    public static var title: String { return L10n.tr("Localizable", "deeplink.title") }
    public enum IncludeServer {
      /// In case you have multiple servers configured in the app, this deeplink will be specifically to %@.
      public static func subtitle(_ p1: Any) -> String {
        return L10n.tr("Localizable", "deeplink.include_server.subtitle", String(describing: p1))
      }
      /// Include server
      public static var title: String { return L10n.tr("Localizable", "deeplink.include_server.title") }
    }
    public enum Page {
      /// Copy a link that opens this page in the app.
      public static var description: String { return L10n.tr("Localizable", "deeplink.page.description") }
    }
  }

  public enum DeviceName {
    /// This is used to identify your device in your Home Assistant.
    public static var subtitle: String { return L10n.tr("Localizable", "device_name.subtitle") }
    /// How would you like to name this device?
    public static var title: String { return L10n.tr("Localizable", "device_name.title") }
    public enum PrimaryButton {
      /// Save
      public static var title: String { return L10n.tr("Localizable", "device_name.primary_button.title") }
    }
    public enum Textfield {
      /// iPhone/iPad/Mac name
      public static var placeholder: String { return L10n.tr("Localizable", "device_name.textfield.placeholder") }
    }
  }

  public enum DownloadManager {
    public enum Downloading {
      /// Downloading
      public static var title: String { return L10n.tr("Localizable", "download_manager.downloading.title") }
    }
    public enum Failed {
      /// Failed to download file, error: %@
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "download_manager.failed.title", String(describing: p1))
      }
    }
    public enum Finished {
      /// Download finished
      public static var title: String { return L10n.tr("Localizable", "download_manager.finished.title") }
    }
  }

  public enum EntityPicker {
    /// Add %lld
    public static func addSelected(_ p1: Int) -> String {
      return L10n.tr("Localizable", "entity_picker.add_selected", p1)
    }
    /// Pick entity
    public static var placeholder: String { return L10n.tr("Localizable", "entity_picker.placeholder") }
    /// Reload
    public static var reload: String { return L10n.tr("Localizable", "entity_picker.reload") }
    /// Remove all
    public static var removeAll: String { return L10n.tr("Localizable", "entity_picker.remove_all") }
    /// Select all
    public static var selectAll: String { return L10n.tr("Localizable", "entity_picker.select_all") }
    public enum Filter {
      public enum Area {
        /// Area
        public static var title: String { return L10n.tr("Localizable", "entity_picker.filter.area.title") }
        public enum All {
          /// All areas
          public static var title: String { return L10n.tr("Localizable", "entity_picker.filter.area.all.title") }
        }
      }
      public enum Domain {
        /// Domain
        public static var title: String { return L10n.tr("Localizable", "entity_picker.filter.domain.title") }
        public enum All {
          /// All domains
          public static var title: String { return L10n.tr("Localizable", "entity_picker.filter.domain.all.title") }
        }
      }
      public enum GroupBy {
        /// Group by Area
        public static var area: String { return L10n.tr("Localizable", "entity_picker.filter.group_by.area") }
        /// Group by Device
        public static var device: String { return L10n.tr("Localizable", "entity_picker.filter.group_by.device") }
        /// Group by Domain
        public static var domain: String { return L10n.tr("Localizable", "entity_picker.filter.group_by.domain") }
        /// Group by
        public static var title: String { return L10n.tr("Localizable", "entity_picker.filter.group_by.title") }
      }
      public enum Server {
        /// Servers
        public static var title: String { return L10n.tr("Localizable", "entity_picker.filter.server.title") }
      }
    }
    public enum List {
      public enum Area {
        public enum NoArea {
          /// No area
          public static var title: String { return L10n.tr("Localizable", "entity_picker.list.area.no_area.title") }
        }
      }
      public enum Device {
        public enum NoDevice {
          /// No device
          public static var title: String { return L10n.tr("Localizable", "entity_picker.list.device.no_device.title") }
        }
      }
    }
    public enum Refresh {
      /// Updating…
      public static var updating: String { return L10n.tr("Localizable", "entity_picker.refresh.updating") }
    }
    public enum Search {
      /// Entity name, ID, area name, device name...
      public static var placeholder: String { return L10n.tr("Localizable", "entity_picker.search.placeholder") }
    }
  }

  public enum Error {
    public enum ClientCertificate {
      /// Client Certificate Authentication required.
      /// 
      /// This server requires a client certificate (mTLS) but the operation was cancelled.
      public static var flowCancelled: String { return L10n.tr("Localizable", "error.client_certificate.flow_cancelled") }
      /// Client Certificate Authentication failed.
      /// 
      /// %@
      public static func flowFailed(_ p1: Any) -> String {
        return L10n.tr("Localizable", "error.client_certificate.flow_failed", String(describing: p1))
      }
    }
  }

  public enum Experimental {
    public enum Badge {
      /// This is an experimental feature, you may experience unexpected behavior, please report any issues you may encounter.
      public static var body: String { return L10n.tr("Localizable", "experimental.badge.body") }
      /// Experimental feature
      public static var title: String { return L10n.tr("Localizable", "experimental.badge.title") }
      public enum ReportIssueButton {
        /// Report issue
        public static var title: String { return L10n.tr("Localizable", "experimental.badge.report_issue_button.title") }
      }
    }
  }

  public enum Extensions {
    public enum Map {
      public enum Location {
        /// New Location
        public static var new: String { return L10n.tr("Localizable", "extensions.map.location.new") }
        /// Original Location
        public static var original: String { return L10n.tr("Localizable", "extensions.map.location.original") }
      }
      public enum PayloadMissingHomeassistant {
        /// Payload didn't contain a homeassistant dictionary!
        public static var message: String { return L10n.tr("Localizable", "extensions.map.payload_missing_homeassistant.message") }
      }
      public enum ValueMissingOrUncastable {
        public enum Latitude {
          /// Latitude wasn't found or couldn't be casted to string!
          public static var message: String { return L10n.tr("Localizable", "extensions.map.value_missing_or_uncastable.latitude.message") }
        }
        public enum Longitude {
          /// Longitude wasn't found or couldn't be casted to string!
          public static var message: String { return L10n.tr("Localizable", "extensions.map.value_missing_or_uncastable.longitude.message") }
        }
      }
    }
    public enum NotificationContent {
      public enum Camera {
        /// Mute
        public static var mute: String { return L10n.tr("Localizable", "extensions.notification_content.camera.mute") }
        /// Unmute
        public static var unmute: String { return L10n.tr("Localizable", "extensions.notification_content.camera.unmute") }
      }
      public enum Error {
        /// No entity_id found in payload!
        public static var noEntityId: String { return L10n.tr("Localizable", "extensions.notification_content.error.no_entity_id") }
        public enum Request {
          /// Authentication failed!
          public static var authFailed: String { return L10n.tr("Localizable", "extensions.notification_content.error.request.auth_failed") }
          /// Entity '%@' not found!
          public static func entityNotFound(_ p1: Any) -> String {
            return L10n.tr("Localizable", "extensions.notification_content.error.request.entity_not_found", String(describing: p1))
          }
          /// HLS stream unavailable
          public static var hlsUnavailable: String { return L10n.tr("Localizable", "extensions.notification_content.error.request.hls_unavailable") }
          /// Got non-200 status code (%li)
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "extensions.notification_content.error.request.other", p1)
          }
          /// WebRTC stream unavailable
          public static var webrtcUnavailable: String { return L10n.tr("Localizable", "extensions.notification_content.error.request.webrtc_unavailable") }
        }
      }
      public enum ErrorState {
        /// Hide details
        public static var hideDetails: String { return L10n.tr("Localizable", "extensions.notification_content.error_state.hide_details") }
        /// The stream or file could not be loaded. Check that it is reachable and try again.
        public static var message: String { return L10n.tr("Localizable", "extensions.notification_content.error_state.message") }
        /// Try again
        public static var retry: String { return L10n.tr("Localizable", "extensions.notification_content.error_state.retry") }
        /// Show details
        public static var showDetails: String { return L10n.tr("Localizable", "extensions.notification_content.error_state.show_details") }
        /// Media unavailable
        public static var title: String { return L10n.tr("Localizable", "extensions.notification_content.error_state.title") }
      }
    }
  }

  public enum FlightGreetings {
    /// Have a nice flight!
    public static var greeting: String { return L10n.tr("Localizable", "flight_greetings.greeting") }
    /// See you when you land.
    public static var greetingSubtitle: String { return L10n.tr("Localizable", "flight_greetings.greeting_subtitle") }
    public enum EmptyState {
      /// You're currently disconnected. Your home will be waiting when you land.
      public static var body: String { return L10n.tr("Localizable", "flight_greetings.empty_state.body") }
      /// Configure flight greetings in Settings
      public static var configureHint: String { return L10n.tr("Localizable", "flight_greetings.empty_state.configure_hint") }
      /// Have a nice flight
      public static var title: String { return L10n.tr("Localizable", "flight_greetings.empty_state.title") }
    }
  }

  public enum Focus {
    /// Report which Focus is running to Home Assistant by pairing a name you create here with an iOS Focus Filter.
    public static var subtitle: String { return L10n.tr("Localizable", "focus.subtitle") }
    /// Focus
    public static var title: String { return L10n.tr("Localizable", "focus.title") }
    public enum HowItWorks {
      /// iOS tells apps that a Focus is on, but never which one. A Focus Filter is the one place iOS lets you hand that detail to an app, so you tell it the name once and it reports it from then on.
      public static var intro: String { return L10n.tr("Localizable", "focus.how_it_works.intro") }
      /// How it works?
      public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.title") }
      public enum Filter {
        /// Open Settings > Focus on this device, pick a Focus, add Home Assistant under Focus Filters and choose the matching name.
        public static var body: String { return L10n.tr("Localizable", "focus.how_it_works.filter.body") }
        /// Pair it with a Focus
        public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.filter.title") }
      }
      public enum Naming {
        /// Create a name here for each Focus you want reported. The name is sent exactly as you type it, so it is what you will see in Home Assistant.
        public static var body: String { return L10n.tr("Localizable", "focus.how_it_works.naming.body") }
        /// Name your Focuses
        public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.naming.title") }
      }
      public enum NoFocus {
        /// The sensor reports Not focused once every Focus has ended. This needs the Focus permission, which is what tells the app a Focus is running at all.
        public static var body: String { return L10n.tr("Localizable", "focus.how_it_works.no_focus.body") }
        /// When no Focus is on
        public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.no_focus.title") }
      }
      public enum Privacy {
        /// The names are yours, kept on this device, and only leave it as the state of the sensor you enable. The app never reads your Focus settings.
        public static var body: String { return L10n.tr("Localizable", "focus.how_it_works.privacy.body") }
        /// Your privacy
        public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.privacy.title") }
      }
      public enum Reporting {
        /// Turning that Focus on runs the filter, and the app sends the name to Home Assistant as the Focus name sensor.
        public static var body: String { return L10n.tr("Localizable", "focus.how_it_works.reporting.body") }
        /// It reports itself
        public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.reporting.title") }
      }
      public enum Unpaired {
        /// iOS only runs the filter of the Focus that starts, so add one to every Focus you want reported. A Focus without a filter leaves the previous name in place until a paired Focus starts or all of them end.
        public static var body: String { return L10n.tr("Localizable", "focus.how_it_works.unpaired.body") }
        /// Focuses without a filter
        public static var title: String { return L10n.tr("Localizable", "focus.how_it_works.unpaired.title") }
      }
    }
    public enum Names {
      /// Reporting now
      public static var active: String { return L10n.tr("Localizable", "focus.names.active") }
      /// Add Focus name
      public static var add: String { return L10n.tr("Localizable", "focus.names.add") }
      /// Give this Focus a name to report to Home Assistant, such as the name of the Focus itself.
      public static var addMessage: String { return L10n.tr("Localizable", "focus.names.add_message") }
      /// No Focus names yet.
      public static var empty: String { return L10n.tr("Localizable", "focus.names.empty") }
      /// Create a name for each Focus you want reported, then pick it in Settings > Focus > Focus Filters.
      public static var footer: String { return L10n.tr("Localizable", "focus.names.footer") }
      /// Focus names
      public static var header: String { return L10n.tr("Localizable", "focus.names.header") }
      /// Last reported
      public static var lastReported: String { return L10n.tr("Localizable", "focus.names.last_reported") }
      /// Name
      public static var placeholder: String { return L10n.tr("Localizable", "focus.names.placeholder") }
    }
    public enum PermissionMissing {
      /// Without it the app cannot tell when every Focus has ended, so the last reported name keeps being sent.
      public static var body: String { return L10n.tr("Localizable", "focus.permission_missing.body") }
      /// Focus permission is off
      public static var title: String { return L10n.tr("Localizable", "focus.permission_missing.title") }
    }
    public enum Reported {
      /// Focus name
      public static var currentName: String { return L10n.tr("Localizable", "focus.reported.current_name") }
      /// Reported to Home Assistant
      public static var header: String { return L10n.tr("Localizable", "focus.reported.header") }
      /// Nothing reported yet
      public static var noneYet: String { return L10n.tr("Localizable", "focus.reported.none_yet") }
    }
    public enum SensorDisabled {
      /// Turn on the Focus name sensor so the name reaches Home Assistant.
      public static var body: String { return L10n.tr("Localizable", "focus.sensor_disabled.body") }
      /// Focus name sensor is off
      public static var title: String { return L10n.tr("Localizable", "focus.sensor_disabled.title") }
    }
  }

  public enum ForceCloseWarning {
    /// Force-closing the app stops location and sensor updates. Reopen Home Assistant to restore them.
    public static var body: String { return L10n.tr("Localizable", "force_close_warning.body") }
    /// Home Assistant was closed
    public static var title: String { return L10n.tr("Localizable", "force_close_warning.title") }
  }

  public enum Gestures {
    public enum _1Finger {
      /// Using one finger
      public static var title: String { return L10n.tr("Localizable", "gestures.1_finger.title") }
    }
    public enum _2Fingers {
      /// Using two fingers
      public static var title: String { return L10n.tr("Localizable", "gestures.2_fingers.title") }
    }
    public enum _2FingersSwipeDown {
      /// 2 👆 swipe down
      public static var title: String { return L10n.tr("Localizable", "gestures.2_fingers_swipe_down.title") }
    }
    public enum _2FingersSwipeLeft {
      /// 2 👆 swipe left
      public static var title: String { return L10n.tr("Localizable", "gestures.2_fingers_swipe_left.title") }
    }
    public enum _2FingersSwipeRight {
      /// 2 👆 swipe right
      public static var title: String { return L10n.tr("Localizable", "gestures.2_fingers_swipe_right.title") }
    }
    public enum _2FingersSwipeUp {
      /// 2 👆 swipe up
      public static var title: String { return L10n.tr("Localizable", "gestures.2_fingers_swipe_up.title") }
    }
    public enum _3Fingers {
      /// Using three fingers
      public static var title: String { return L10n.tr("Localizable", "gestures.3_fingers.title") }
    }
    public enum _3FingersSwipeDown {
      /// 3 👆 swipe down
      public static var title: String { return L10n.tr("Localizable", "gestures.3_fingers_swipe_down.title") }
    }
    public enum _3FingersSwipeLeft {
      /// 3 👆 swipe left
      public static var title: String { return L10n.tr("Localizable", "gestures.3_fingers_swipe_left.title") }
    }
    public enum _3FingersSwipeRight {
      /// 3 👆 swipe right
      public static var title: String { return L10n.tr("Localizable", "gestures.3_fingers_swipe_right.title") }
    }
    public enum _3FingersSwipeUp {
      /// 3 👆 swipe up
      public static var title: String { return L10n.tr("Localizable", "gestures.3_fingers_swipe_up.title") }
    }
    public enum Category {
      /// App
      public static var app: String { return L10n.tr("Localizable", "gestures.category.app") }
      /// Home Assistant
      public static var homeAssistant: String { return L10n.tr("Localizable", "gestures.category.homeAssistant") }
      /// Other
      public static var other: String { return L10n.tr("Localizable", "gestures.category.other") }
      /// Navigation
      public static var page: String { return L10n.tr("Localizable", "gestures.category.page") }
      /// Servers
      public static var servers: String { return L10n.tr("Localizable", "gestures.category.servers") }
    }
    public enum Footer {
      /// Customize gestures to be used on the frontend.
      public static var title: String { return L10n.tr("Localizable", "gestures.footer.title") }
    }
    public enum Reset {
      /// Reset
      public static var title: String { return L10n.tr("Localizable", "gestures.reset.title") }
      public enum Confirmation {
        /// This will reset all gestures to their default values.
        public static var message: String { return L10n.tr("Localizable", "gestures.reset.confirmation.message") }
        /// Reset Gestures?
        public static var title: String { return L10n.tr("Localizable", "gestures.reset.confirmation.title") }
      }
    }
    public enum Screen {
      /// Gestures below will be applied whenever you are using Home Assistant main UI.
      public static var body: String { return L10n.tr("Localizable", "gestures.screen.body") }
      /// Gestures
      public static var title: String { return L10n.tr("Localizable", "gestures.screen.title") }
    }
    public enum Shake {
      /// Shake
      public static var title: String { return L10n.tr("Localizable", "gestures.shake.title") }
    }
    public enum Swipe {
      public enum Down {
        /// Swipe down
        public static var header: String { return L10n.tr("Localizable", "gestures.swipe.down.header") }
      }
      public enum Left {
        /// Swipe left
        public static var header: String { return L10n.tr("Localizable", "gestures.swipe.left.header") }
      }
      public enum Right {
        /// Swipe right
        public static var header: String { return L10n.tr("Localizable", "gestures.swipe.right.header") }
      }
      public enum Up {
        /// Swipe up
        public static var header: String { return L10n.tr("Localizable", "gestures.swipe.up.header") }
      }
    }
    public enum SwipeLeft {
      /// Swipe Left
      public static var title: String { return L10n.tr("Localizable", "gestures.swipe_left.title") }
    }
    public enum SwipeRight {
      /// Swipe Right
      public static var title: String { return L10n.tr("Localizable", "gestures.swipe_right.title") }
    }
    public enum Value {
      public enum Option {
        /// Open Assist
        public static var assist: String { return L10n.tr("Localizable", "gestures.value.option.assist") }
        /// Back to previous page
        public static var backPage: String { return L10n.tr("Localizable", "gestures.value.option.back_page") }
        /// Create deeplink
        public static var createDeeplink: String { return L10n.tr("Localizable", "gestures.value.option.create_deeplink") }
        /// Go to next page
        public static var nextPage: String { return L10n.tr("Localizable", "gestures.value.option.next_page") }
        /// Next server
        public static var nextServer: String { return L10n.tr("Localizable", "gestures.value.option.next_server") }
        /// None
        public static var `none`: String { return L10n.tr("Localizable", "gestures.value.option.none") }
        /// Open debug
        public static var openDebug: String { return L10n.tr("Localizable", "gestures.value.option.open_debug") }
        /// Open page in browser
        public static var openInBrowser: String { return L10n.tr("Localizable", "gestures.value.option.open_in_browser") }
        /// Previous server
        public static var previousServer: String { return L10n.tr("Localizable", "gestures.value.option.previous_server") }
        /// Quick search
        public static var quickSearch: String { return L10n.tr("Localizable", "gestures.value.option.quick_search") }
        /// Search commands
        public static var searchCommands: String { return L10n.tr("Localizable", "gestures.value.option.search_commands") }
        /// Search devices
        public static var searchDevices: String { return L10n.tr("Localizable", "gestures.value.option.search_devices") }
        /// Search entities
        public static var searchEntities: String { return L10n.tr("Localizable", "gestures.value.option.search_entities") }
        /// Servers list
        public static var serversList: String { return L10n.tr("Localizable", "gestures.value.option.servers_list") }
        /// Open App settings
        public static var showSettings: String { return L10n.tr("Localizable", "gestures.value.option.show_settings") }
        /// Show sidebar
        public static var showSidebar: String { return L10n.tr("Localizable", "gestures.value.option.show_sidebar") }
        public enum MoreInfo {
          /// Creates a deeplink to the page you are currently on
          public static var createDeeplink: String { return L10n.tr("Localizable", "gestures.value.option.more_info.create_deeplink") }
          /// Opens the page currently shown in the app in your preferred browser
          public static var openInBrowser: String { return L10n.tr("Localizable", "gestures.value.option.more_info.open_in_browser") }
          /// Quick search
          public static var quickSearch: String { return L10n.tr("Localizable", "gestures.value.option.more_info.quick_search") }
          /// Search commands
          public static var searchCommands: String { return L10n.tr("Localizable", "gestures.value.option.more_info.search_commands") }
          /// Search devices
          public static var searchDevices: String { return L10n.tr("Localizable", "gestures.value.option.more_info.search_devices") }
          /// Search entities
          public static var searchEntities: String { return L10n.tr("Localizable", "gestures.value.option.more_info.search_entities") }
        }
      }
    }
  }

  public enum Grdb {
    public enum Config {
      public enum MigrationError {
        /// Failed to access database (GRDB), error: %@
        public static func failedAccessGrdb(_ p1: Any) -> String {
          return L10n.tr("Localizable", "grdb.config.migration_error.failed_access_grdb", String(describing: p1))
        }
        /// Failed to save new config, error: %@
        public static func failedToSave(_ p1: Any) -> String {
          return L10n.tr("Localizable", "grdb.config.migration_error.failed_to_save", String(describing: p1))
        }
      }
    }
  }

  public enum HaApi {
    public enum ApiError {
      /// Cant build API URL
      public static var cantBuildUrl: String { return L10n.tr("Localizable", "ha_api.api_error.cant_build_url") }
      /// Received invalid response from Home Assistant
      public static var invalidResponse: String { return L10n.tr("Localizable", "ha_api.api_error.invalid_response") }
      /// HA API Manager is unavailable
      public static var managerNotAvailable: String { return L10n.tr("Localizable", "ha_api.api_error.manager_not_available") }
      /// The mobile_app component is not loaded. Please add it to your configuration, restart Home Assistant, and try again.
      public static var mobileAppComponentNotLoaded: String { return L10n.tr("Localizable", "ha_api.api_error.mobile_app_component_not_loaded") }
      /// Your Home Assistant version (%@) is too old, you must upgrade to at least version %@ to use the app.
      public static func mustUpgradeHomeAssistant(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "ha_api.api_error.must_upgrade_home_assistant", String(describing: p1), String(describing: p2))
      }
      /// No API available, double check if internal URL or external URL are available.
      public static var noAvailableApi: String { return L10n.tr("Localizable", "ha_api.api_error.no_available_api") }
      /// HA API not configured
      public static var notConfigured: String { return L10n.tr("Localizable", "ha_api.api_error.not_configured") }
      /// Unacceptable status code %1$li.
      public static func unacceptableStatusCode(_ p1: Int) -> String {
        return L10n.tr("Localizable", "ha_api.api_error.unacceptable_status_code", p1)
      }
      /// Received response with result of type %1$@ but expected type %2$@.
      public static func unexpectedType(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "ha_api.api_error.unexpected_type", String(describing: p1), String(describing: p2))
      }
      /// An unknown error occurred.
      public static var unknown: String { return L10n.tr("Localizable", "ha_api.api_error.unknown") }
      /// Operation could not be performed.
      public static var updateNotPossible: String { return L10n.tr("Localizable", "ha_api.api_error.update_not_possible") }
    }
  }

  public enum HomeSectionsReorderView {
    /// Done
    public static var done: String { return L10n.tr("Localizable", "home_sections_reorder_view.done") }
    /// Reorder Rooms
    public static var title: String { return L10n.tr("Localizable", "home_sections_reorder_view.title") }
  }

  public enum HomeView {
    public enum Areas {
      /// Areas
      public static var title: String { return L10n.tr("Localizable", "home_view.areas.title") }
    }
    public enum CommonControls {
      /// Welcome %@
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "home_view.common_controls.title", String(describing: p1))
      }
    }
    public enum ContextMenu {
      /// Hide
      public static var hide: String { return L10n.tr("Localizable", "home_view.context_menu.hide") }
    }
    public enum Customization {
      public enum AreasLayout {
        /// Areas layout
        public static var title: String { return L10n.tr("Localizable", "home_view.customization.areas_layout.title") }
        public enum Grid {
          /// Grid
          public static var title: String { return L10n.tr("Localizable", "home_view.customization.areas_layout.grid.title") }
        }
        public enum List {
          /// List
          public static var title: String { return L10n.tr("Localizable", "home_view.customization.areas_layout.list.title") }
        }
      }
      public enum CommonControls {
        /// Controls prediction section
        public static var title: String { return L10n.tr("Localizable", "home_view.customization.common_controls.title") }
      }
      public enum Summaries {
        /// Summaries
        public static var title: String { return L10n.tr("Localizable", "home_view.customization.summaries.title") }
      }
    }
    public enum Menu {
      /// Allow multiple selection
      public static var allowMultipleSelection: String { return L10n.tr("Localizable", "home_view.menu.allow_multiple_selection") }
      /// Reorder
      public static var reorder: String { return L10n.tr("Localizable", "home_view.menu.reorder") }
      /// Settings
      public static var settings: String { return L10n.tr("Localizable", "home_view.menu.settings") }
    }
    public enum Summaries {
      /// %li active
      public static func countActive(_ p1: Int) -> String {
        return L10n.tr("Localizable", "home_view.summaries.count_active", p1)
      }
      /// Summaries
      public static var title: String { return L10n.tr("Localizable", "home_view.summaries.title") }
      public enum Covers {
        /// %li open
        public static func countOpen(_ p1: Int) -> String {
          return L10n.tr("Localizable", "home_view.summaries.covers.count_open", p1)
        }
        /// Covers
        public static var title: String { return L10n.tr("Localizable", "home_view.summaries.covers.title") }
      }
      public enum Lights {
        /// %li on
        public static func countOn(_ p1: Int) -> String {
          return L10n.tr("Localizable", "home_view.summaries.lights.count_on", p1)
        }
        /// Lights
        public static var title: String { return L10n.tr("Localizable", "home_view.summaries.lights.title") }
      }
    }
  }

  public enum Improv {
    public enum Button {
      /// Continue
      public static var `continue`: String { return L10n.tr("Localizable", "improv.button.continue") }
    }
    public enum ConnectionState {
      /// Setting up Wi-Fi
      public static var authorized: String { return L10n.tr("Localizable", "improv.connection_state.authorized") }
      /// Connecting to Wi-Fi
      public static var provisioning: String { return L10n.tr("Localizable", "improv.connection_state.provisioning") }
    }
    public enum ErrorState {
      /// Invalid RPC Packet
      public static var invalidRpcPacket: String { return L10n.tr("Localizable", "improv.error_state.invalid_rpc_packet") }
      /// Not authorized
      public static var notAuthorized: String { return L10n.tr("Localizable", "improv.error_state.not_authorized") }
      /// Unable to connect
      public static var unableToConnect: String { return L10n.tr("Localizable", "improv.error_state.unable_to_connect") }
      /// Unknown error, please try again.
      public static var unknown: String { return L10n.tr("Localizable", "improv.error_state.unknown") }
      /// Unknown command
      public static var unknownCommand: String { return L10n.tr("Localizable", "improv.error_state.unknown_command") }
    }
    public enum List {
      /// Devices ready to set up
      public static var title: String { return L10n.tr("Localizable", "improv.list.title") }
    }
    public enum State {
      /// Connected
      public static var connected: String { return L10n.tr("Localizable", "improv.state.connected") }
      /// Connecting...
      public static var connecting: String { return L10n.tr("Localizable", "improv.state.connecting") }
      /// Wi-Fi connected successfully
      public static var success: String { return L10n.tr("Localizable", "improv.state.success") }
    }
    public enum Toast {
      /// There are devices available to setup.
      public static var title: String { return L10n.tr("Localizable", "improv.toast.title") }
    }
    public enum Wifi {
      public enum Alert {
        /// Cancel
        public static var cancelButton: String { return L10n.tr("Localizable", "improv.wifi.alert.cancel_button") }
        /// Connect
        public static var connectButton: String { return L10n.tr("Localizable", "improv.wifi.alert.connect_button") }
        /// Please enter your SSID and password.
        public static var description: String { return L10n.tr("Localizable", "improv.wifi.alert.description") }
        /// Password
        public static var passwordPlaceholder: String { return L10n.tr("Localizable", "improv.wifi.alert.password_placeholder") }
        /// Network Name
        public static var ssidPlaceholder: String { return L10n.tr("Localizable", "improv.wifi.alert.ssid_placeholder") }
        /// Connect to WiFi
        public static var title: String { return L10n.tr("Localizable", "improv.wifi.alert.title") }
      }
    }
  }

  public enum Kiosk {
    /// Lock the app into a single dashboard for wall panels and shared devices.
    public static var body: String { return L10n.tr("Localizable", "kiosk.body") }
    /// Enabled
    public static var enabled: String { return L10n.tr("Localizable", "kiosk.enabled") }
    /// Hide status bar
    public static var hideStatusBar: String { return L10n.tr("Localizable", "kiosk.hide_status_bar") }
    /// Keep screen on
    public static var keepScreenOn: String { return L10n.tr("Localizable", "kiosk.keep_screen_on") }
    /// Hide sidebar and top bar controls
    public static var removeHeaderAndSidebar: String { return L10n.tr("Localizable", "kiosk.remove_header_and_sidebar") }
    /// Screen: %@
    public static func screenLabel(_ p1: Any) -> String {
      return L10n.tr("Localizable", "kiosk.screen_label", String(describing: p1))
    }
    /// Screensaver: %@
    public static func screensaverLabel(_ p1: Any) -> String {
      return L10n.tr("Localizable", "kiosk.screensaver_label", String(describing: p1))
    }
    /// Kiosk Mode
    public static var title: String { return L10n.tr("Localizable", "kiosk.title") }
    public enum AcceptRemoteCommands {
      /// When enabled, this device responds to kiosk commands sent through push notifications, such as showing or hiding the screensaver.
      public static var footer: String { return L10n.tr("Localizable", "kiosk.accept_remote_commands.footer") }
      /// Accept kiosk remote commands
      public static var title: String { return L10n.tr("Localizable", "kiosk.accept_remote_commands.title") }
    }
    public enum Active {
      /// Kiosk Mode Active
      public static var title: String { return L10n.tr("Localizable", "kiosk.active.title") }
    }
    public enum Auth {
      /// Authentication Required
      public static var `required`: String { return L10n.tr("Localizable", "kiosk.auth.required") }
    }
    public enum AuthError {
      /// Authenticate to exit kiosk mode
      public static var reason: String { return L10n.tr("Localizable", "kiosk.auth_error.reason") }
      /// Authentication Error
      public static var title: String { return L10n.tr("Localizable", "kiosk.auth_error.title") }
    }
    public enum Authentication {
      /// When enabled, changing kiosk mode settings requires device biometry or passcode. This prevents others from leaving kiosk mode or changing its configuration.
      public static var footer: String { return L10n.tr("Localizable", "kiosk.authentication.footer") }
      /// Kiosk settings are locked
      public static var lockedTitle: String { return L10n.tr("Localizable", "kiosk.authentication.locked_title") }
      /// Authenticate to access kiosk mode settings.
      public static var reason: String { return L10n.tr("Localizable", "kiosk.authentication.reason") }
      /// Authentication
      public static var title: String { return L10n.tr("Localizable", "kiosk.authentication.title") }
      /// Unlock
      public static var unlockButton: String { return L10n.tr("Localizable", "kiosk.authentication.unlock_button") }
    }
    public enum AutoReload {
      /// 1 hour
      public static var hours1: String { return L10n.tr("Localizable", "kiosk.auto_reload.hours_1") }
      /// 1 minute
      public static var minutes1: String { return L10n.tr("Localizable", "kiosk.auto_reload.minutes_1") }
      /// 10 minutes
      public static var minutes10: String { return L10n.tr("Localizable", "kiosk.auto_reload.minutes_10") }
      /// 15 minutes
      public static var minutes15: String { return L10n.tr("Localizable", "kiosk.auto_reload.minutes_15") }
      /// 30 minutes
      public static var minutes30: String { return L10n.tr("Localizable", "kiosk.auto_reload.minutes_30") }
      /// 5 minutes
      public static var minutes5: String { return L10n.tr("Localizable", "kiosk.auto_reload.minutes_5") }
      /// Never
      public static var never: String { return L10n.tr("Localizable", "kiosk.auto_reload.never") }
      /// The time between automatic page reloads.
      public static var subtitle: String { return L10n.tr("Localizable", "kiosk.auto_reload.subtitle") }
      /// Auto reload
      public static var title: String { return L10n.tr("Localizable", "kiosk.auto_reload.title") }
    }
    public enum Brightness {
      /// Brightness Control
      public static var control: String { return L10n.tr("Localizable", "kiosk.brightness.control") }
      /// Manual Brightness: %li%%
      public static func manual(_ p1: Int) -> String {
        return L10n.tr("Localizable", "kiosk.brightness.manual", p1)
      }
      /// Brightness
      public static var section: String { return L10n.tr("Localizable", "kiosk.brightness.section") }
    }
    public enum Clock {
      /// Clock Display
      public static var section: String { return L10n.tr("Localizable", "kiosk.clock.section") }
      /// Show Date
      public static var showDate: String { return L10n.tr("Localizable", "kiosk.clock.show_date") }
      /// Show Seconds
      public static var showSeconds: String { return L10n.tr("Localizable", "kiosk.clock.show_seconds") }
      /// Clock Style
      public static var style: String { return L10n.tr("Localizable", "kiosk.clock.style") }
      public enum Accessibility {
        /// Analog clock showing %@
        public static func analogClock(_ p1: Any) -> String {
          return L10n.tr("Localizable", "kiosk.clock.accessibility.analog_clock", String(describing: p1))
        }
        /// Current time: %@
        public static func currentTime(_ p1: Any) -> String {
          return L10n.tr("Localizable", "kiosk.clock.accessibility.current_time", String(describing: p1))
        }
        /// Date: %@
        public static func date(_ p1: Any) -> String {
          return L10n.tr("Localizable", "kiosk.clock.accessibility.date", String(describing: p1))
        }
      }
      public enum Style {
        /// Digital
        public static var digital: String { return L10n.tr("Localizable", "kiosk.clock.style.digital") }
        /// Large
        public static var large: String { return L10n.tr("Localizable", "kiosk.clock.style.large") }
      }
    }
    public enum CommandConfirmation {
      /// When enabled, a brief confirmation appears on screen each time a kiosk command runs. Turn it off to run commands without any visual feedback.
      public static var footer: String { return L10n.tr("Localizable", "kiosk.command_confirmation.footer") }
      /// Show command confirmation
      public static var title: String { return L10n.tr("Localizable", "kiosk.command_confirmation.title") }
    }
    public enum Corner {
      /// Bottom leading
      public static var bottomLeading: String { return L10n.tr("Localizable", "kiosk.corner.bottom_leading") }
      /// Bottom Left
      public static var bottomLeft: String { return L10n.tr("Localizable", "kiosk.corner.bottom_left") }
      /// Bottom Right
      public static var bottomRight: String { return L10n.tr("Localizable", "kiosk.corner.bottom_right") }
      /// Bottom trailing
      public static var bottomTrailing: String { return L10n.tr("Localizable", "kiosk.corner.bottom_trailing") }
      /// Top leading
      public static var topLeading: String { return L10n.tr("Localizable", "kiosk.corner.top_leading") }
      /// Top Left
      public static var topLeft: String { return L10n.tr("Localizable", "kiosk.corner.top_left") }
      /// Top Right
      public static var topRight: String { return L10n.tr("Localizable", "kiosk.corner.top_right") }
      /// Top trailing
      public static var topTrailing: String { return L10n.tr("Localizable", "kiosk.corner.top_trailing") }
    }
    public enum Customization {
      /// Customization
      public static var title: String { return L10n.tr("Localizable", "kiosk.customization.title") }
    }
    public enum Customize {
      /// Customize
      public static var title: String { return L10n.tr("Localizable", "kiosk.customize.title") }
      public enum BackgroundColor {
        /// Background color
        public static var title: String { return L10n.tr("Localizable", "kiosk.customize.background_color.title") }
      }
      public enum IconColor {
        /// Icon color
        public static var title: String { return L10n.tr("Localizable", "kiosk.customize.icon_color.title") }
      }
      public enum Preview {
        /// Preview
        public static var title: String { return L10n.tr("Localizable", "kiosk.customize.preview.title") }
      }
    }
    public enum Display {
      /// Dashboard
      public static var dashboard: String { return L10n.tr("Localizable", "kiosk.display.dashboard") }
      /// Default
      public static var dashboardDefault: String { return L10n.tr("Localizable", "kiosk.display.dashboard_default") }
      /// The chosen server and dashboard will be the ones displayed when the app opens.
      public static var footer: String { return L10n.tr("Localizable", "kiosk.display.footer") }
      /// Server
      public static var server: String { return L10n.tr("Localizable", "kiosk.display.server") }
      /// Display
      public static var title: String { return L10n.tr("Localizable", "kiosk.display.title") }
    }
    public enum Footer {
      /// When enabled, the display will be locked to the dashboard. Use Face ID, Touch ID, or device passcode to exit.
      public static var description: String { return L10n.tr("Localizable", "kiosk.footer.description") }
    }
    public enum HideSettingsEntry {
      /// Hiding the entry makes it invisible, not gone: the corner you picked still opens these settings when tapped.
      public static var footer: String { return L10n.tr("Localizable", "kiosk.hide_settings_entry.footer") }
      /// Hide entry button
      public static var title: String { return L10n.tr("Localizable", "kiosk.hide_settings_entry.title") }
      public enum Alert {
        /// Hide button
        public static var confirm: String { return L10n.tr("Localizable", "kiosk.hide_settings_entry.alert.confirm") }
        /// The button will no longer be drawn on screen. It stays tappable in the corner you picked, so make sure you remember which one: it is the only way back into these settings.
        public static var message: String { return L10n.tr("Localizable", "kiosk.hide_settings_entry.alert.message") }
        /// Hide the settings entry?
        public static var title: String { return L10n.tr("Localizable", "kiosk.hide_settings_entry.alert.title") }
      }
    }
    public enum PushCommand {
      /// Returning to dashboard
      public static var defaultDashboard: String { return L10n.tr("Localizable", "kiosk.push_command.default_dashboard") }
      /// Hiding camera
      public static var hideCamera: String { return L10n.tr("Localizable", "kiosk.push_command.hide_camera") }
      /// Hiding screensaver
      public static var hideScreensaver: String { return L10n.tr("Localizable", "kiosk.push_command.hide_screensaver") }
      /// Reloading dashboard
      public static var reload: String { return L10n.tr("Localizable", "kiosk.push_command.reload") }
      /// Setting brightness
      public static var setBrightness: String { return L10n.tr("Localizable", "kiosk.push_command.set_brightness") }
      /// Setting keep screen on
      public static var setKeepScreenOn: String { return L10n.tr("Localizable", "kiosk.push_command.set_keep_screen_on") }
      /// Setting screensaver brightness
      public static var setScreensaverBrightness: String { return L10n.tr("Localizable", "kiosk.push_command.set_screensaver_brightness") }
      /// Setting screensaver mode
      public static var setScreensaverMode: String { return L10n.tr("Localizable", "kiosk.push_command.set_screensaver_mode") }
      /// Setting volume
      public static var setVolume: String { return L10n.tr("Localizable", "kiosk.push_command.set_volume") }
      /// Showing camera
      public static var showCamera: String { return L10n.tr("Localizable", "kiosk.push_command.show_camera") }
      /// Showing screensaver
      public static var showScreensaver: String { return L10n.tr("Localizable", "kiosk.push_command.show_screensaver") }
      /// Kiosk command
      public static var subtitle: String { return L10n.tr("Localizable", "kiosk.push_command.subtitle") }
    }
    public enum Screensaver {
      /// Show a screensaver after a period of inactivity to protect the display and save power.
      public static var body: String { return L10n.tr("Localizable", "kiosk.screensaver.body") }
      /// Clock boldness
      public static var clockBoldness: String { return L10n.tr("Localizable", "kiosk.screensaver.clock_boldness") }
      /// Clock size
      public static var clockSize: String { return L10n.tr("Localizable", "kiosk.screensaver.clock_size") }
      /// Date boldness
      public static var dateBoldness: String { return L10n.tr("Localizable", "kiosk.screensaver.date_boldness") }
      /// Date size
      public static var dateSize: String { return L10n.tr("Localizable", "kiosk.screensaver.date_size") }
      /// Dim
      public static var dim: String { return L10n.tr("Localizable", "kiosk.screensaver.dim") }
      /// Dim Level: %li%%
      public static func dimLevel(_ p1: Int) -> String {
        return L10n.tr("Localizable", "kiosk.screensaver.dim_level", p1)
      }
      /// Dim level
      public static var dimmingLevel: String { return L10n.tr("Localizable", "kiosk.screensaver.dimming_level") }
      /// Enabled
      public static var enabled: String { return L10n.tr("Localizable", "kiosk.screensaver.enabled") }
      /// Mode
      public static var mode: String { return L10n.tr("Localizable", "kiosk.screensaver.mode") }
      /// Pixel shift (OLED)
      public static var pixelShift: String { return L10n.tr("Localizable", "kiosk.screensaver.pixel_shift") }
      /// Slowly nudges the clock by a few pixels to help prevent burn-in on OLED displays.
      public static var pixelShiftFooter: String { return L10n.tr("Localizable", "kiosk.screensaver.pixel_shift_footer") }
      /// Preview
      public static var preview: String { return L10n.tr("Localizable", "kiosk.screensaver.preview") }
      /// Screensaver
      public static var section: String { return L10n.tr("Localizable", "kiosk.screensaver.section") }
      /// Show date
      public static var showDate: String { return L10n.tr("Localizable", "kiosk.screensaver.show_date") }
      /// Show seconds
      public static var showSeconds: String { return L10n.tr("Localizable", "kiosk.screensaver.show_seconds") }
      /// Time to start
      public static var timeToStart: String { return L10n.tr("Localizable", "kiosk.screensaver.time_to_start") }
      /// Timeout
      public static var timeout: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout") }
      /// Screensaver
      public static var title: String { return L10n.tr("Localizable", "kiosk.screensaver.title") }
      /// Screensaver
      public static var toggle: String { return L10n.tr("Localizable", "kiosk.screensaver.toggle") }
      /// Wake on camera motion
      public static var wakeOnCameraMotion: String { return L10n.tr("Localizable", "kiosk.screensaver.wake_on_camera_motion") }
      /// Uses the front camera to detect motion: the screensaver won't start while motion is ongoing, and is dismissed when motion is detected. The camera stays active the whole time kiosk mode runs with this option on.
      public static var wakeOnCameraMotionFooter: String { return L10n.tr("Localizable", "kiosk.screensaver.wake_on_camera_motion_footer") }
      public enum Clock {
        /// Clock
        public static var title: String { return L10n.tr("Localizable", "kiosk.screensaver.clock.title") }
      }
      public enum ClockStyle {
        /// Large
        public static var large: String { return L10n.tr("Localizable", "kiosk.screensaver.clock_style.large") }
        /// Medium
        public static var medium: String { return L10n.tr("Localizable", "kiosk.screensaver.clock_style.medium") }
        /// Small
        public static var small: String { return L10n.tr("Localizable", "kiosk.screensaver.clock_style.small") }
        /// Clock style
        public static var title: String { return L10n.tr("Localizable", "kiosk.screensaver.clock_style.title") }
      }
      public enum ConfigurationAccess {
        /// Kiosk settings entry position
        public static var position: String { return L10n.tr("Localizable", "kiosk.screensaver.configuration_access.position") }
        /// Configuration access
        public static var title: String { return L10n.tr("Localizable", "kiosk.screensaver.configuration_access.title") }
      }
      public enum Dimming {
        /// Dimming
        public static var title: String { return L10n.tr("Localizable", "kiosk.screensaver.dimming.title") }
      }
      public enum Mode {
        /// Blank
        public static var blank: String { return L10n.tr("Localizable", "kiosk.screensaver.mode.blank") }
        /// Clock
        public static var clock: String { return L10n.tr("Localizable", "kiosk.screensaver.mode.clock") }
        /// Dim
        public static var dim: String { return L10n.tr("Localizable", "kiosk.screensaver.mode.dim") }
        /// Mode
        public static var title: String { return L10n.tr("Localizable", "kiosk.screensaver.mode.title") }
      }
      public enum Timeout {
        /// 1 hour
        public static var hours1: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.hours_1") }
        /// 1 minute
        public static var minutes1: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.minutes_1") }
        /// 10 minutes
        public static var minutes10: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.minutes_10") }
        /// 15 minutes
        public static var minutes15: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.minutes_15") }
        /// 30 minutes
        public static var minutes30: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.minutes_30") }
        /// 5 minutes
        public static var minutes5: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.minutes_5") }
        /// Push notification controlled
        public static var pushNotificationControlled: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.push_notification_controlled") }
        /// 30 seconds
        public static var seconds30: String { return L10n.tr("Localizable", "kiosk.screensaver.timeout.seconds_30") }
      }
    }
    public enum Section {
      /// Kiosk Mode
      public static var title: String { return L10n.tr("Localizable", "kiosk.section.title") }
    }
    public enum Security {
      /// Tap the %1$@ corner %2$@ times to access kiosk settings when locked.
      public static func gestureFooter(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "kiosk.security.gesture_footer", String(describing: p1), String(describing: p2))
      }
      /// Hide Status Bar
      public static var hideStatusBar: String { return L10n.tr("Localizable", "kiosk.security.hide_status_bar") }
      /// Security & Display
      public static var section: String { return L10n.tr("Localizable", "kiosk.security.section") }
      /// Taps Required: %li
      public static func tapsRequired(_ p1: Int) -> String {
        return L10n.tr("Localizable", "kiosk.security.taps_required", p1)
      }
    }
    public enum Sensors {
      /// Report kiosk mode, brightness, and volume to Home Assistant.
      public static var body: String { return L10n.tr("Localizable", "kiosk.sensors.body") }
      /// These sensors also appear in the app's sensor settings. Enabling or disabling them here keeps both places in sync.
      public static var footer: String { return L10n.tr("Localizable", "kiosk.sensors.footer") }
      /// Sensors
      public static var title: String { return L10n.tr("Localizable", "kiosk.sensors.title") }
    }
  }

  public enum LegacyActions {
    /// Legacy iOS Actions are not the recommended way to interact with Home Assistant anymore, please use Scripts, Scenes and Automations directly in your Widgets, Apple Watch and CarPlay.
    public static var disclaimer: String { return L10n.tr("Localizable", "legacy_actions.disclaimer") }
  }

  public enum LiveActivity {
    /// Home Assistant
    public static var defaultTitle: String { return L10n.tr("Localizable", "live_activity.default_title") }
    /// Documentation
    public static var documentation: String { return L10n.tr("Localizable", "live_activity.documentation") }
    /// No active Live Activities
    public static var emptyState: String { return L10n.tr("Localizable", "live_activity.empty_state") }
    /// Real-time Home Assistant updates on your Lock Screen and Dynamic Island.
    public static var subtitle: String { return L10n.tr("Localizable", "live_activity.subtitle") }
    /// Live Activities
    public static var title: String { return L10n.tr("Localizable", "live_activity.title") }
    public enum Accessibility {
      /// Progress
      public static var progress: String { return L10n.tr("Localizable", "live_activity.accessibility.progress") }
    }
    public enum EndAll {
      /// End All Activities
      public static var button: String { return L10n.tr("Localizable", "live_activity.end_all.button") }
      public enum Confirm {
        /// End All
        public static var button: String { return L10n.tr("Localizable", "live_activity.end_all.confirm.button") }
        /// End all Live Activities?
        public static var title: String { return L10n.tr("Localizable", "live_activity.end_all.confirm.title") }
      }
    }
    public enum FrequentUpdates {
      /// Allows Home Assistant to update Live Activities up to once per second. Enable in Settings u203A %@ u203A Live Activities.
      public static func footer(_ p1: Any) -> String {
        return L10n.tr("Localizable", "live_activity.frequent_updates.footer", String(describing: p1))
      }
      /// Frequent Updates
      public static var title: String { return L10n.tr("Localizable", "live_activity.frequent_updates.title") }
    }
    public enum Privacy {
      /// Live Activity content is visible on your Lock Screen and Dynamic Island without Face ID or Touch ID. Choose what you display carefully.
      public static var message: String { return L10n.tr("Localizable", "live_activity.privacy.message") }
    }
    public enum Sample {
      public enum Alarm {
        /// Short 60-second countdown, no progress bar. Red communicates urgency — watch the timer count down in real time.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.alarm.note") }
        /// A red 60-second countdown that grabs attention.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.alarm.summary") }
        /// Alarm · 60 sec Countdown
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.alarm.title") }
      }
      public enum AllFields {
        /// Every content-state field active at once: icon, live countdown, and progress bar. Confirms no layout collisions.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.all_fields.note") }
        /// An icon, a timer, and a progress bar all at once.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.all_fields.summary") }
        /// All Fields · Max Load
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.all_fields.title") }
      }
      public enum CountDown {
        /// chronometer with when: 2700 and when_relative: true — a 45-minute countdown. The tinted timer bar (progress_bar_color) drains as time runs out.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.count_down.note") }
        /// A 45-minute countdown, like a kitchen timer.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.count_down.summary") }
        /// Oven Timer · 45 min Countdown
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.count_down.title") }
      }
      public enum CountUp {
        /// chronometer with when: 0 and when_relative: true resolves to "now", so the timer counts up from 0:00, showing the time since the activity started. A negative when starts further back: when: -600 counts up from 10:00. No progress bar: a count-up has no end.
        public static var elapsedNote: String { return L10n.tr("Localizable", "live_activity.sample.count_up.elapsed_note") }
        /// chronometer with when: 0 and when_relative: true resolves to "now", so the timer counts up — showing elapsed time since the activity started. No progress bar: an unbounded count-up has no end. To count up toward a target, use a negative when instead.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.count_up.note") }
        /// A timer that counts up from zero.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.count_up.summary") }
        /// Washing Machine · Count-Up Timer
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.count_up.title") }
      }
      public enum CountUpTarget {
        /// A negative relative when (when: -1200) counts up toward the target: 0:00 → 20:00, the bar fills, and the timer freezes when it gets there.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.count_up_target.note") }
        /// A timer that counts up toward a 20-minute goal.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.count_up_target.summary") }
        /// Workout · Count-Up to 20 min
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.count_up_target.title") }
      }
      public enum CustomColors {
        /// Sets a custom background and text color for the Lock Screen card. The Dynamic Island keeps its system-provided dark style.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.custom_colors.note") }
        /// A card with your own background and text colors.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.custom_colors.summary") }
        /// Custom Colors · Background + Text
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.custom_colors.title") }
      }
      public enum Delivery {
        /// message, criticalText, and icon all change on every update — no progress bar. The status category itself changes, not just a value.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.delivery.note") }
        /// A package moving from shipped to delivered.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.delivery.summary") }
        /// Package Delivery · All Text Fields
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.delivery.title") }
      }
      public enum Dishwasher {
        /// The only sample that tests start → update → end. After it ends, the final "Done" state lingers on the lock screen (up to 4 h).
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.dishwasher.note") }
        /// A full cycle that starts, runs, and finishes on its own.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.dishwasher.summary") }
        /// Dishwasher · Full Lifecycle, Ends Itself
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.dishwasher.title") }
      }
      public enum Ev {
        /// Numeric percentage in criticalText updates alongside the progress bar; color shifts from green to yellow-green as the charge nears full.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.ev.note") }
        /// A car battery charging up to full.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.ev.summary") }
        /// EV Charging · Numeric %
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.ev.title") }
      }
      public enum Media {
        /// Progress (playback position) and a live countdown (time left in track) update together. The track change resets both.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.media.note") }
        /// A now-playing track with its position and time left.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.media.summary") }
        /// Media Player · Progress + Timer
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.media.title") }
      }
      public enum NoIcon {
        /// No icon and no color, so the progress bar uses the default HA-blue tint. criticalText shows in the Dynamic Island compact trailing only.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.no_icon.note") }
        /// A progress bar in the default color, with no icon.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.no_icon.summary") }
        /// No Icon · Default Color
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.no_icon.title") }
      }
      public enum Plain {
        /// Minimum viable layout — only the message field is set. Verifies the bare layout renders without icon, progress, or timer.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.plain.note") }
        /// A basic message with nothing else.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.plain.summary") }
        /// Plain Message
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.plain.title") }
      }
      public enum ProgressDirection {
        /// progress_bar_direction: decreasing flips the bar's fill: it shows what remains (progress_max − progress) and drains as progress rises. Percent text still shows the raw progress value. Also works on timer bars, e.g. increasing makes a countdown fill up instead of drain.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.progress_direction.note") }
        /// A progress bar that drains instead of fills.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.progress_direction.summary") }
        /// Battery · Decreasing Bar
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.progress_direction.title") }
      }
      public enum RateLimit {
        /// Six updates 2 s apart. On iOS 18 the system renders ~one per 15 s — some are silently dropped and the counter skips. On the simulator and iOS 17 all six render.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.rate_limit.note") }
        /// Rapid back-to-back updates to test how many show.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.rate_limit.summary") }
        /// Rate Limit · 6 Rapid Updates
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.rate_limit.title") }
      }
      public enum Security {
        /// No progress bar — state is communicated entirely through color and icon. Escalates orange (motion) → red (person) → green (all clear).
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.security.note") }
        /// A security alert escalating, then all clear.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.security.summary") }
        /// Security Escalation · Color + Icon
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.security.title") }
      }
      public enum Washing {
        /// Progress advances through five named stages; criticalText tracks the current stage. The icon swaps to a check on completion.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.washing.note") }
        /// A wash cycle moving through each of its stages.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.washing.summary") }
        /// Washing Machine · Stage Labels
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.washing.title") }
      }
      public enum Workout {
        /// chronometer with when: 1200 and when_relative: true counts down from 20:00. progress_bar_direction: increasing makes the tinted bar fill up instead of draining, so it shows how much of the session is done.
        public static var note: String { return L10n.tr("Localizable", "live_activity.sample.workout.note") }
        /// A 20-minute session whose bar fills as time passes.
        public static var summary: String { return L10n.tr("Localizable", "live_activity.sample.workout.summary") }
        /// chronometer with when: 1200 and when_relative: true counts down from 20:00. progress_bar_direction: increasing fills the bar instead of draining it, and timer_start fixes where the bar starts, so it keeps its place across updates and redraws.
        public static var timerNote: String { return L10n.tr("Localizable", "live_activity.sample.workout.timer_note") }
        /// Workout · 20 min Session
        public static var title: String { return L10n.tr("Localizable", "live_activity.sample.workout.title") }
      }
    }
    public enum Samples {
      /// Start drives the activity through several updates. Lock the screen to watch them live.
      public static var animatedFooter: String { return L10n.tr("Localizable", "live_activity.samples.animated_footer") }
      /// Sample · Animated
      public static var animatedTitle: String { return L10n.tr("Localizable", "live_activity.samples.animated_title") }
      /// Copied
      public static var copied: String { return L10n.tr("Localizable", "live_activity.samples.copied") }
      /// Copy
      public static var copy: String { return L10n.tr("Localizable", "live_activity.samples.copy") }
      /// Start runs this sample locally on-device. The YAML triggers the same Live Activity from an automation or script — point it at your device's notify action.
      public static var detailFooter: String { return L10n.tr("Localizable", "live_activity.samples.detail_footer") }
      /// Show YAML
      public static var showYaml: String { return L10n.tr("Localizable", "live_activity.samples.show_yaml") }
      /// Start
      public static var start: String { return L10n.tr("Localizable", "live_activity.samples.start") }
      /// Started — lock the screen to watch
      public static var started: String { return L10n.tr("Localizable", "live_activity.samples.started") }
      /// Fixed state — no updates after start. Good for checking layout at a glance.
      public static var staticFooter: String { return L10n.tr("Localizable", "live_activity.samples.static_footer") }
      /// Sample · Static
      public static var staticTitle: String { return L10n.tr("Localizable", "live_activity.samples.static_title") }
      /// Samples
      public static var title: String { return L10n.tr("Localizable", "live_activity.samples.title") }
      /// YAML
      public static var yamlTitle: String { return L10n.tr("Localizable", "live_activity.samples.yaml_title") }
    }
    public enum Section {
      /// Active Activities
      public static var active: String { return L10n.tr("Localizable", "live_activity.section.active") }
      /// Privacy
      public static var privacy: String { return L10n.tr("Localizable", "live_activity.section.privacy") }
      /// Status
      public static var status: String { return L10n.tr("Localizable", "live_activity.section.status") }
    }
    public enum Status {
      /// Enabled
      public static var enabled: String { return L10n.tr("Localizable", "live_activity.status.enabled") }
      /// Not available on iPad
      public static var notSupported: String { return L10n.tr("Localizable", "live_activity.status.not_supported") }
      /// Open Settings
      public static var openSettings: String { return L10n.tr("Localizable", "live_activity.status.open_settings") }
    }
    public enum Sync {
      /// Sync with Home Assistant
      public static var button: String { return L10n.tr("Localizable", "live_activity.sync.button") }
      /// Synced
      public static var done: String { return L10n.tr("Localizable", "live_activity.sync.done") }
      /// Reports running Live Activities to Home Assistant and releases tokens for any that have ended. Runs automatically when the app opens.
      public static var footer: String { return L10n.tr("Localizable", "live_activity.sync.footer") }
    }
    public enum TokenUnreachable {
      /// Home Assistant couldn't be reached to register this Live Activity, so it won't receive updates. Check the server's connection security level in the companion app settings, and if you rely on your internal URL make sure location permission is set to “Always”.
      public static var body: String { return L10n.tr("Localizable", "live_activity.token_unreachable.body") }
      /// Live Activity won't update
      public static var title: String { return L10n.tr("Localizable", "live_activity.token_unreachable.title") }
    }
  }

  public enum LocalPush {
    public enum StateNotification {
      public enum Connected {
        /// Connected to %@
        public static func body(_ p1: Any) -> String {
          return L10n.tr("Localizable", "local_push.state_notification.connected.body", String(describing: p1))
        }
        /// Local push connected
        public static var title: String { return L10n.tr("Localizable", "local_push.state_notification.connected.title") }
      }
      public enum Disconnected {
        /// Lost %1$@: %2$@
        public static func body(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "local_push.state_notification.disconnected.body", String(describing: p1), String(describing: p2))
        }
        /// Local push disconnected
        public static var title: String { return L10n.tr("Localizable", "local_push.state_notification.disconnected.title") }
      }
    }
  }

  public enum LocationChangeNotification {
    /// Location change
    public static var title: String { return L10n.tr("Localizable", "location_change_notification.title") }
    public enum AppShortcut {
      /// Location updated via App Shortcut
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.app_shortcut.body") }
    }
    public enum BackgroundFetch {
      /// Current location delivery triggered via background fetch
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.background_fetch.body") }
    }
    public enum BeaconRegionEnter {
      /// %@ entered via iBeacon
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Localizable", "location_change_notification.beacon_region_enter.body", String(describing: p1))
      }
    }
    public enum BeaconRegionExit {
      /// %@ exited via iBeacon
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Localizable", "location_change_notification.beacon_region_exit.body", String(describing: p1))
      }
    }
    public enum Launch {
      /// Location updated via app launch
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.launch.body") }
    }
    public enum Manual {
      /// Location update triggered by user
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.manual.body") }
    }
    public enum Periodic {
      /// Location updated via periodic update
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.periodic.body") }
    }
    public enum PushNotification {
      /// Location updated via push notification
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.push_notification.body") }
    }
    public enum RegionEnter {
      /// %@ entered
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Localizable", "location_change_notification.region_enter.body", String(describing: p1))
      }
    }
    public enum RegionExit {
      /// %@ exited
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Localizable", "location_change_notification.region_exit.body", String(describing: p1))
      }
    }
    public enum Signaled {
      /// Location updated via update signal
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.signaled.body") }
    }
    public enum SignificantLocationUpdate {
      /// Significant location change detected
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.significant_location_update.body") }
    }
    public enum Siri {
      /// Location update triggered by Siri
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.siri.body") }
    }
    public enum Unknown {
      /// Location updated via unknown method
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.unknown.body") }
    }
    public enum UrlScheme {
      /// Location updated via URL Scheme
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.url_scheme.body") }
    }
    public enum Visit {
      /// Location updated via Visit
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.visit.body") }
    }
    public enum WatchContext {
      /// Location updated via watch context sync
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.watch_context.body") }
    }
    public enum XCallbackUrl {
      /// Location updated via X-Callback-URL
      public static var body: String { return L10n.tr("Localizable", "location_change_notification.x_callback_url.body") }
    }
  }

  public enum Mac {
    public enum Copy {
      /// Copy
      public static var accessibilityLabel: String { return L10n.tr("Localizable", "mac.copy.accessibility_label") }
    }
    public enum Navigation {
      public enum GoBack {
        /// Navigate back
        public static var accessibilityLabel: String { return L10n.tr("Localizable", "mac.navigation.go_back.accessibility_label") }
      }
      public enum GoForward {
        /// Navigate forward
        public static var accessibilityLabel: String { return L10n.tr("Localizable", "mac.navigation.go_forward.accessibility_label") }
      }
    }
    public enum OpenInSafari {
      /// Open in Safari
      public static var accessibilityLabel: String { return L10n.tr("Localizable", "mac.open_in_safari.accessibility_label") }
    }
    public enum Paste {
      /// Paste
      public static var accessibilityLabel: String { return L10n.tr("Localizable", "mac.paste.accessibility_label") }
    }
    public enum Sidebar {
      /// Done
      public static var done: String { return L10n.tr("Localizable", "mac.sidebar.done") }
      /// Edit Sidebar
      public static var edit: String { return L10n.tr("Localizable", "mac.sidebar.edit") }
      /// Hide
      public static var hide: String { return L10n.tr("Localizable", "mac.sidebar.hide") }
      /// Notifications
      public static var notifications: String { return L10n.tr("Localizable", "mac.sidebar.notifications") }
      /// Settings
      public static var settings: String { return L10n.tr("Localizable", "mac.sidebar.settings") }
      /// Show
      public static var show: String { return L10n.tr("Localizable", "mac.sidebar.show") }
      public enum HiddenSection {
        /// Hidden
        public static var header: String { return L10n.tr("Localizable", "mac.sidebar.hidden_section.header") }
      }
    }
    public enum ToggleSidebar {
      /// Toggle Sidebar
      public static var accessibilityLabel: String { return L10n.tr("Localizable", "mac.toggle_sidebar.accessibility_label") }
    }
  }

  public enum MagicItem {
    /// Action
    public static var action: String { return L10n.tr("Localizable", "magic_item.action") }
    /// Add
    public static var add: String { return L10n.tr("Localizable", "magic_item.add") }
    /// Save
    public static var edit: String { return L10n.tr("Localizable", "magic_item.edit") }
    public enum Action {
      /// Tapping the icon runs the icon tap behavior; tapping anywhere else on the tile runs the tap behavior.
      public static var footer: String { return L10n.tr("Localizable", "magic_item.action.footer") }
      /// Icon tap behavior
      public static var iconTapBehavior: String { return L10n.tr("Localizable", "magic_item.action.icon_tap_behavior") }
      /// On tap
      public static var onTap: String { return L10n.tr("Localizable", "magic_item.action.on_tap") }
      /// Tap behavior
      public static var tapBehavior: String { return L10n.tr("Localizable", "magic_item.action.tap_behavior") }
      public enum Assist {
        /// Assist
        public static var title: String { return L10n.tr("Localizable", "magic_item.action.assist.title") }
        public enum Pipeline {
          /// Pipeline
          public static var title: String { return L10n.tr("Localizable", "magic_item.action.assist.pipeline.title") }
        }
        public enum StartListening {
          /// Start listening
          public static var title: String { return L10n.tr("Localizable", "magic_item.action.assist.start_listening.title") }
        }
        public enum Unsupported {
          /// Assist (iOS 26.4+)
          public static var title: String { return L10n.tr("Localizable", "magic_item.action.assist.unsupported.title") }
        }
      }
      public enum NavigationPath {
        /// e.g. /lovelace/cameras
        public static var placeholder: String { return L10n.tr("Localizable", "magic_item.action.navigation_path.placeholder") }
        /// Navigation path
        public static var title: String { return L10n.tr("Localizable", "magic_item.action.navigation_path.title") }
      }
      public enum PerformAction {
        /// Action
        public static var title: String { return L10n.tr("Localizable", "magic_item.action.perform_action.title") }
        public enum Payload {
          /// JSON data sent with the action.
          public static var footer: String { return L10n.tr("Localizable", "magic_item.action.perform_action.payload.footer") }
          /// {}
          public static var placeholder: String { return L10n.tr("Localizable", "magic_item.action.perform_action.payload.placeholder") }
          /// Action data
          public static var title: String { return L10n.tr("Localizable", "magic_item.action.perform_action.payload.title") }
        }
        public enum Picker {
          /// No actions available
          public static var empty: String { return L10n.tr("Localizable", "magic_item.action.perform_action.picker.empty") }
          /// Select action
          public static var placeholder: String { return L10n.tr("Localizable", "magic_item.action.perform_action.picker.placeholder") }
        }
      }
      public enum Script {
        /// Script
        public static var title: String { return L10n.tr("Localizable", "magic_item.action.script.title") }
      }
      public enum Url {
        /// e.g. https://www.home-assistant.io
        public static var placeholder: String { return L10n.tr("Localizable", "magic_item.action.url.placeholder") }
        /// URL
        public static var title: String { return L10n.tr("Localizable", "magic_item.action.url.title") }
      }
    }
    public enum AssistPrompt {
      /// Assist prompt
      public static var navigationTitle: String { return L10n.tr("Localizable", "magic_item.assist_prompt.navigation_title") }
      public enum Prompt {
        /// When executed in CarPlay, this prompt will be sent to Assist and the response will be played as audio. Make sure the selected Assist pipeline has text-to-speech configured.
        public static var footer: String { return L10n.tr("Localizable", "magic_item.assist_prompt.prompt.footer") }
        /// Prompt
        public static var title: String { return L10n.tr("Localizable", "magic_item.assist_prompt.prompt.title") }
      }
      public enum Title {
        /// Title
        public static var title: String { return L10n.tr("Localizable", "magic_item.assist_prompt.title.title") }
      }
    }
    public enum BackgroundColor {
      /// Background color
      public static var title: String { return L10n.tr("Localizable", "magic_item.background_color.title") }
    }
    public enum DisplayText {
      /// Display text
      public static var title: String { return L10n.tr("Localizable", "magic_item.display_text.title") }
    }
    public enum IconColor {
      /// Color
      public static var color: String { return L10n.tr("Localizable", "magic_item.icon_color.color") }
      /// Custom
      public static var custom: String { return L10n.tr("Localizable", "magic_item.icon_color.custom") }
      /// Default
      public static var `default`: String { return L10n.tr("Localizable", "magic_item.icon_color.default") }
      /// Icon color
      public static var title: String { return L10n.tr("Localizable", "magic_item.icon_color.title") }
    }
    public enum IconName {
      /// Icon name
      public static var title: String { return L10n.tr("Localizable", "magic_item.icon_name.title") }
    }
    public enum ItemType {
      public enum Action {
        public enum List {
          /// iOS Actions
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.action.list.title") }
          public enum Warning {
            /// We will stop supporting iOS Actions in the future, please consider using Home Assistant scripts or scenes instead.
            public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.action.list.warning.title") }
          }
        }
      }
      public enum App {
        public enum List {
          /// App
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.app.list.title") }
        }
      }
      public enum Area {
        public enum List {
          /// No areas with entities your Apple Watch can show yet.
          public static var empty: String { return L10n.tr("Localizable", "magic_item.item_type.area.list.empty") }
          /// Area
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.area.list.title") }
        }
      }
      public enum AssistPrompt {
        /// Assist prompt
        public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.assist_prompt.title") }
        public enum Unsupported {
          /// Assist prompt (iOS 26.4+)
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.assist_prompt.unsupported.title") }
        }
      }
      public enum Complication {
        public enum List {
          /// No rectangular complications yet. Create one in Settings > Apple Watch > Complications first.
          public static var empty: String { return L10n.tr("Localizable", "magic_item.item_type.complication.list.empty") }
          /// Complication
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.complication.list.title") }
        }
      }
      public enum Entity {
        public enum List {
          /// Entity
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.entity.list.title") }
        }
      }
      public enum Scene {
        public enum List {
          /// Scenes
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.scene.list.title") }
        }
      }
      public enum Script {
        public enum List {
          /// Scripts
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.script.list.title") }
        }
      }
      public enum ScriptsScenesAutomations {
        public enum List {
          /// Scripts, Scenes & Automations
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.scripts_scenes_automations.list.title") }
        }
      }
      public enum Selection {
        public enum List {
          /// Item type
          public static var title: String { return L10n.tr("Localizable", "magic_item.item_type.selection.list.title") }
        }
      }
    }
    public enum Name {
      /// Name
      public static var title: String { return L10n.tr("Localizable", "magic_item.name.title") }
    }
    public enum NameAndIcon {
      /// Edit script name and icon in frontend under 'Settings' > 'Automations & scenes' > 'Scripts'.
      public static var footer: String { return L10n.tr("Localizable", "magic_item.name_and_icon.footer") }
      public enum Footer {
        /// Edit scene name and icon in frontend under 'Settings' > 'Automations & scenes' > 'Scenes'.
        public static var scenes: String { return L10n.tr("Localizable", "magic_item.name_and_icon.footer.scenes") }
      }
    }
    public enum RequireConfirmation {
      /// Require confirmation
      public static var title: String { return L10n.tr("Localizable", "magic_item.require_confirmation.title") }
    }
    public enum TextColor {
      /// Text color
      public static var title: String { return L10n.tr("Localizable", "magic_item.text_color.title") }
    }
    public enum UseCustomColors {
      /// Use custom colors
      public static var title: String { return L10n.tr("Localizable", "magic_item.use_custom_colors.title") }
    }
  }

  public enum MainWindowGroupCommands {
    public enum Areas {
      /// No Areas
      public static var empty: String { return L10n.tr("Localizable", "main_window_group_commands.areas.empty") }
      /// Areas
      public static var title: String { return L10n.tr("Localizable", "main_window_group_commands.areas.title") }
    }
    public enum Entities {
      /// No Entities
      public static var empty: String { return L10n.tr("Localizable", "main_window_group_commands.entities.empty") }
      /// Entities
      public static var title: String { return L10n.tr("Localizable", "main_window_group_commands.entities.title") }
    }
    public enum Floor {
      /// No Floor
      public static var empty: String { return L10n.tr("Localizable", "main_window_group_commands.floor.empty") }
    }
    public enum OtherEntities {
      /// Other entities
      public static var title: String { return L10n.tr("Localizable", "main_window_group_commands.other_entities.title") }
    }
  }

  public enum Menu {
    public enum Actions {
      /// Configure…
      public static var configure: String { return L10n.tr("Localizable", "menu.actions.configure") }
      /// Actions
      public static var title: String { return L10n.tr("Localizable", "menu.actions.title") }
    }
    public enum Application {
      /// About %@
      public static func about(_ p1: Any) -> String {
        return L10n.tr("Localizable", "menu.application.about", String(describing: p1))
      }
      /// Preferences…
      public static var preferences: String { return L10n.tr("Localizable", "menu.application.preferences") }
    }
    public enum File {
      /// Update Sensors
      public static var updateSensors: String { return L10n.tr("Localizable", "menu.file.update_sensors") }
    }
    public enum Help {
      /// %@ Help
      public static func help(_ p1: Any) -> String {
        return L10n.tr("Localizable", "menu.help.help", String(describing: p1))
      }
    }
    public enum StatusItem {
      /// Quit
      public static var quit: String { return L10n.tr("Localizable", "menu.status_item.quit") }
      /// Toggle %1$@
      public static func toggle(_ p1: Any) -> String {
        return L10n.tr("Localizable", "menu.status_item.toggle", String(describing: p1))
      }
    }
    public enum View {
      /// Customize Toolbar…
      public static var customizeToolbar: String { return L10n.tr("Localizable", "menu.view.customize_toolbar") }
      /// Find
      public static var find: String { return L10n.tr("Localizable", "menu.view.find") }
      /// Reload Page
      public static var reloadPage: String { return L10n.tr("Localizable", "menu.view.reload_page") }
      /// Show Sidebar
      public static var showSidebar: String { return L10n.tr("Localizable", "menu.view.show_sidebar") }
    }
  }

  public enum Mtls {
    public enum Beta {
      /// This is a beta feature, if you experience any issues, please report them using the button below.
      /// 
      /// Currently mTLS is only supported on iOS 17+, it may present issues related to displaying notification attachments, Assist TTS audio and it will not fully work on Apple Watch.
      public static var info: String { return L10n.tr("Localizable", "mtls.beta.info") }
    }
  }

  public enum NativeHome {
    /// Areas
    public static var areas: String { return L10n.tr("Localizable", "native_home.areas") }
    /// Automations
    public static var automations: String { return L10n.tr("Localizable", "native_home.automations") }
    /// Back
    public static var back: String { return L10n.tr("Localizable", "native_home.back") }
    /// Devices
    public static var devices: String { return L10n.tr("Localizable", "native_home.devices") }
    /// Entity not found
    public static var entityNotFound: String { return L10n.tr("Localizable", "native_home.entity_not_found") }
    /// Favorites
    public static var favorites: String { return L10n.tr("Localizable", "native_home.favorites") }
    /// Other areas
    public static var otherAreas: String { return L10n.tr("Localizable", "native_home.other_areas") }
    /// Other lights
    public static var otherLights: String { return L10n.tr("Localizable", "native_home.other_lights") }
    /// Others
    public static var others: String { return L10n.tr("Localizable", "native_home.others") }
    /// Scenes
    public static var scenes: String { return L10n.tr("Localizable", "native_home.scenes") }
    /// Summaries
    public static var summaries: String { return L10n.tr("Localizable", "native_home.summaries") }
    /// Overview
    public static var title: String { return L10n.tr("Localizable", "native_home.title") }
    /// Unnamed device
    public static var unnamedDevice: String { return L10n.tr("Localizable", "native_home.unnamed_device") }
    /// Views
    public static var views: String { return L10n.tr("Localizable", "native_home.views") }
    public enum Area {
      /// Area not found
      public static var notFound: String { return L10n.tr("Localizable", "native_home.area.not_found") }
      public enum NoDevices {
        /// Add new device
        public static var addDevice: String { return L10n.tr("Localizable", "native_home.area.no_devices.add_device") }
        /// Assign existing device
        public static var assignDevice: String { return L10n.tr("Localizable", "native_home.area.no_devices.assign_device") }
        /// Add your smart lights, switches, or sensors to this area to get started.
        public static var content: String { return L10n.tr("Localizable", "native_home.area.no_devices.content") }
        /// This is a blank canvas
        public static var title: String { return L10n.tr("Localizable", "native_home.area.no_devices.title") }
      }
    }
    public enum Cache {
      /// Showing saved data. Connecting…
      public static var connecting: String { return L10n.tr("Localizable", "native_home.cache.connecting") }
    }
    public enum Calendar {
      /// Add event
      public static var addEvent: String { return L10n.tr("Localizable", "native_home.calendar.add_event") }
      /// All day
      public static var allDay: String { return L10n.tr("Localizable", "native_home.calendar.all_day") }
      /// Calendar
      public static var calendar: String { return L10n.tr("Localizable", "native_home.calendar.calendar") }
      /// My calendars
      public static var calendars: String { return L10n.tr("Localizable", "native_home.calendar.calendars") }
      /// Delete event
      public static var deleteEvent: String { return L10n.tr("Localizable", "native_home.calendar.delete_event") }
      /// Do you want to delete this event?
      public static var deletePrompt: String { return L10n.tr("Localizable", "native_home.calendar.delete_prompt") }
      /// Description
      public static var description: String { return L10n.tr("Localizable", "native_home.calendar.description") }
      /// Edit event
      public static var editEvent: String { return L10n.tr("Localizable", "native_home.calendar.edit_event") }
      /// End
      public static var end: String { return L10n.tr("Localizable", "native_home.calendar.end") }
      /// Location
      public static var location: String { return L10n.tr("Localizable", "native_home.calendar.location") }
      /// There are no calendars.
      public static var noCalendars: String { return L10n.tr("Localizable", "native_home.calendar.no_calendars") }
      /// No events
      public static var noEvents: String { return L10n.tr("Localizable", "native_home.calendar.no_events") }
      /// Which events do you want to delete?
      public static var recurringDeletePrompt: String { return L10n.tr("Localizable", "native_home.calendar.recurring_delete_prompt") }
      /// Which events do you want to update?
      public static var recurringUpdatePrompt: String { return L10n.tr("Localizable", "native_home.calendar.recurring_update_prompt") }
      /// Repeat
      public static var `repeat`: String { return L10n.tr("Localizable", "native_home.calendar.repeat") }
      /// Custom
      public static var repeatCustom: String { return L10n.tr("Localizable", "native_home.calendar.repeat_custom") }
      /// Daily
      public static var repeatDaily: String { return L10n.tr("Localizable", "native_home.calendar.repeat_daily") }
      /// Repeat interval: %li
      public static func repeatInterval(_ p1: Int) -> String {
        return L10n.tr("Localizable", "native_home.calendar.repeat_interval", p1)
      }
      /// Monthly
      public static var repeatMonthly: String { return L10n.tr("Localizable", "native_home.calendar.repeat_monthly") }
      /// No repeat
      public static var repeatNone: String { return L10n.tr("Localizable", "native_home.calendar.repeat_none") }
      /// Weekly
      public static var repeatWeekly: String { return L10n.tr("Localizable", "native_home.calendar.repeat_weekly") }
      /// Yearly
      public static var repeatYearly: String { return L10n.tr("Localizable", "native_home.calendar.repeat_yearly") }
      /// Save event
      public static var save: String { return L10n.tr("Localizable", "native_home.calendar.save") }
      /// Start
      public static var start: String { return L10n.tr("Localizable", "native_home.calendar.start") }
      /// Summary
      public static var summary: String { return L10n.tr("Localizable", "native_home.calendar.summary") }
      /// Tentative
      public static var tentative: String { return L10n.tr("Localizable", "native_home.calendar.tentative") }
      /// This and all future events
      public static var thisAndFuture: String { return L10n.tr("Localizable", "native_home.calendar.this_and_future") }
      /// Only this event
      public static var thisEvent: String { return L10n.tr("Localizable", "native_home.calendar.this_event") }
      /// Today
      public static var today: String { return L10n.tr("Localizable", "native_home.calendar.today") }
    }
    public enum Cards {
      public enum Calendar {
        /// Add event
        public static var addEvent: String { return L10n.tr("Localizable", "native_home.cards.calendar.add_event") }
        /// all-day
        public static var allDay: String { return L10n.tr("Localizable", "native_home.cards.calendar.all_day") }
        /// Day
        public static var day: String { return L10n.tr("Localizable", "native_home.cards.calendar.day") }
        /// List (7 days)
        public static var list: String { return L10n.tr("Localizable", "native_home.cards.calendar.list") }
        /// Month
        public static var month: String { return L10n.tr("Localizable", "native_home.cards.calendar.month") }
        /// Next
        public static var next: String { return L10n.tr("Localizable", "native_home.cards.calendar.next") }
        /// No events to display
        public static var noEvents: String { return L10n.tr("Localizable", "native_home.cards.calendar.no_events") }
        /// Previous
        public static var previous: String { return L10n.tr("Localizable", "native_home.cards.calendar.previous") }
        /// Today
        public static var today: String { return L10n.tr("Localizable", "native_home.cards.calendar.today") }
      }
      public enum Distribution {
        /// Add entities to display in the distribution chart
        public static var addEntities: String { return L10n.tr("Localizable", "native_home.cards.distribution.add_entities") }
        /// All entities must have the same device class. Found: %@
        public static func deviceClassMismatch(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.cards.distribution.device_class_mismatch", String(describing: p1))
        }
        /// All entities must be from the same domain. Found: %@
        public static func domainMismatch(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.cards.distribution.domain_mismatch", String(describing: p1))
        }
        /// No data to display. All entities are hidden or have zero values.
        public static var noData: String { return L10n.tr("Localizable", "native_home.cards.distribution.no_data") }
      }
      public enum Error {
        /// Configuration error
        public static var config: String { return L10n.tr("Localizable", "native_home.cards.error.config") }
        /// Configuration warning
        public static var configWarning: String { return L10n.tr("Localizable", "native_home.cards.error.config_warning") }
      }
      public enum History {
        /// Loading state history…
        public static var loading: String { return L10n.tr("Localizable", "native_home.cards.history.loading") }
      }
      public enum Legend {
        /// Less
        public static var less: String { return L10n.tr("Localizable", "native_home.cards.legend.less") }
        /// More
        public static var more: String { return L10n.tr("Localizable", "native_home.cards.legend.more") }
      }
      public enum Statistics {
        /// No statistics found.
        public static var empty: String { return L10n.tr("Localizable", "native_home.cards.statistics.empty") }
        /// Loading statistics…
        public static var loading: String { return L10n.tr("Localizable", "native_home.cards.statistics.loading") }
        public enum StatType {
          /// change
          public static var change: String { return L10n.tr("Localizable", "native_home.cards.statistics.stat_type.change") }
          /// max
          public static var max: String { return L10n.tr("Localizable", "native_home.cards.statistics.stat_type.max") }
          /// mean
          public static var mean: String { return L10n.tr("Localizable", "native_home.cards.statistics.stat_type.mean") }
          /// min
          public static var min: String { return L10n.tr("Localizable", "native_home.cards.statistics.stat_type.min") }
          /// state
          public static var state: String { return L10n.tr("Localizable", "native_home.cards.statistics.stat_type.state") }
          /// sum
          public static var sum: String { return L10n.tr("Localizable", "native_home.cards.statistics.stat_type.sum") }
        }
      }
      public enum TimerList {
        /// Add 1 minute
        public static var addMinute: String { return L10n.tr("Localizable", "native_home.cards.timer_list.add_minute") }
        /// +1:00
        public static var addMinuteShort: String { return L10n.tr("Localizable", "native_home.cards.timer_list.add_minute_short") }
        /// Add timer
        public static var addTimer: String { return L10n.tr("Localizable", "native_home.cards.timer_list.add_timer") }
        /// Cancel
        public static var cancel: String { return L10n.tr("Localizable", "native_home.cards.timer_list.cancel") }
        /// Duration
        public static var duration: String { return L10n.tr("Localizable", "native_home.cards.timer_list.duration") }
        /// %@ (finished)
        public static func finishedName(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.cards.timer_list.finished_name", String(describing: p1))
        }
        /// Name
        public static var name: String { return L10n.tr("Localizable", "native_home.cards.timer_list.name") }
        /// No active timers
        public static var noTimers: String { return L10n.tr("Localizable", "native_home.cards.timer_list.no_timers") }
        /// Pause
        public static var pause: String { return L10n.tr("Localizable", "native_home.cards.timer_list.pause") }
        /// %@ (paused)
        public static func pausedName(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.cards.timer_list.paused_name", String(describing: p1))
        }
        /// Remove
        public static var remove: String { return L10n.tr("Localizable", "native_home.cards.timer_list.remove") }
        /// Resume
        public static var resume: String { return L10n.tr("Localizable", "native_home.cards.timer_list.resume") }
        /// Start
        public static var start: String { return L10n.tr("Localizable", "native_home.cards.timer_list.start") }
        /// Unavailable
        public static var unavailable: String { return L10n.tr("Localizable", "native_home.cards.timer_list.unavailable") }
      }
      public enum TodoList {
        /// Active
        public static var active: String { return L10n.tr("Localizable", "native_home.cards.todo_list.active") }
        /// Add item
        public static var addItem: String { return L10n.tr("Localizable", "native_home.cards.todo_list.add_item") }
        /// Remove completed items
        public static var clearItems: String { return L10n.tr("Localizable", "native_home.cards.todo_list.clear_items") }
        /// Completed
        public static var completed: String { return L10n.tr("Localizable", "native_home.cards.todo_list.completed") }
        /// Delete
        public static var delete: String { return L10n.tr("Localizable", "native_home.cards.todo_list.delete") }
        /// %li item(s) will be permanently removed from the to-do list.
        public static func deleteConfirmText(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.cards.todo_list.delete_confirm_text", p1)
        }
        /// Remove completed items?
        public static var deleteConfirmTitle: String { return L10n.tr("Localizable", "native_home.cards.todo_list.delete_confirm_title") }
        /// Delete item
        public static var deleteItem: String { return L10n.tr("Localizable", "native_home.cards.todo_list.delete_item") }
        /// Exit reorder mode
        public static var exitReorder: String { return L10n.tr("Localizable", "native_home.cards.todo_list.exit_reorder") }
        /// You have no to-do items!
        public static var noActive: String { return L10n.tr("Localizable", "native_home.cards.todo_list.no_active") }
        /// No status
        public static var noStatus: String { return L10n.tr("Localizable", "native_home.cards.todo_list.no_status") }
        /// Reorder items
        public static var reorder: String { return L10n.tr("Localizable", "native_home.cards.todo_list.reorder") }
        /// Today
        public static var today: String { return L10n.tr("Localizable", "native_home.cards.todo_list.today") }
      }
    }
    public enum CommonControls {
      /// This place will soon fill up with the entities you use most often, based on your activity.
      public static var noData: String { return L10n.tr("Localizable", "native_home.common_controls.no_data") }
      /// Usage Prediction integration is not loaded.
      public static var notLoaded: String { return L10n.tr("Localizable", "native_home.common_controls.not_loaded") }
    }
    public enum Config {
      /// Activate
      public static var activateScene: String { return L10n.tr("Localizable", "native_home.config.activate_scene") }
      /// Assigned to this area
      public static var areaAssigned: String { return L10n.tr("Localizable", "native_home.config.area_assigned") }
      /// Entities
      public static var areaEntities: String { return L10n.tr("Localizable", "native_home.config.area_entities") }
      /// There are no entities directly linked to this area.
      public static var areaNoEntities: String { return L10n.tr("Localizable", "native_home.config.area_no_entities") }
      /// Area not found.
      public static var areaNotFound: String { return L10n.tr("Localizable", "native_home.config.area_not_found") }
      /// Targeting this area
      public static var areaTargeting: String { return L10n.tr("Localizable", "native_home.config.area_targeting") }
      /// Looks like you have no areas yet!
      public static var areasNoAreas: String { return L10n.tr("Localizable", "native_home.config.areas_no_areas") }
      /// Other areas
      public static var areasOtherAreas: String { return L10n.tr("Localizable", "native_home.config.areas_other_areas") }
      /// Areas
      public static var areasTitle: String { return L10n.tr("Localizable", "native_home.config.areas_title") }
      /// Description
      public static var automationDescription: String { return L10n.tr("Localizable", "native_home.config.automation_description") }
      /// Automation is disabled
      public static var automationDisabled: String { return L10n.tr("Localizable", "native_home.config.automation_disabled") }
      /// Enabled
      public static var automationEnabled: String { return L10n.tr("Localizable", "native_home.config.automation_enabled") }
      /// Mode
      public static var automationMode: String { return L10n.tr("Localizable", "native_home.config.automation_mode") }
      /// Automation is unavailable
      public static var automationUnavailable: String { return L10n.tr("Localizable", "native_home.config.automation_unavailable") }
      /// Automations
      public static var automationsHeading: String { return L10n.tr("Localizable", "native_home.config.automations_heading") }
      /// No automations
      public static var automationsNone: String { return L10n.tr("Localizable", "native_home.config.automations_none") }
      /// We couldn't find any automations
      public static var automationsNoneFound: String { return L10n.tr("Localizable", "native_home.config.automations_none_found") }
      /// Automations
      public static var automationsTitle: String { return L10n.tr("Localizable", "native_home.config.automations_title") }
      /// No categories
      public static var categoriesNone: String { return L10n.tr("Localizable", "native_home.config.categories_none") }
      /// Categories
      public static var categoriesTitle: String { return L10n.tr("Localizable", "native_home.config.categories_title") }
      /// Category
      public static var category: String { return L10n.tr("Localizable", "native_home.config.category") }
      /// Area
      public static var columnArea: String { return L10n.tr("Localizable", "native_home.config.column_area") }
      /// Device
      public static var columnDevice: String { return L10n.tr("Localizable", "native_home.config.column_device") }
      /// Domain
      public static var columnDomain: String { return L10n.tr("Localizable", "native_home.config.column_domain") }
      /// Integration
      public static var columnIntegration: String { return L10n.tr("Localizable", "native_home.config.column_integration") }
      /// Manufacturer
      public static var columnManufacturer: String { return L10n.tr("Localizable", "native_home.config.column_manufacturer") }
      /// Child devices
      public static var deviceChildDevices: String { return L10n.tr("Localizable", "native_home.config.device_child_devices") }
      /// Connected devices
      public static var deviceConnectedDevices: String { return L10n.tr("Localizable", "native_home.config.device_connected_devices") }
      /// Connected via
      public static var deviceConnectedVia: String { return L10n.tr("Localizable", "native_home.config.device_connected_via") }
      /// Firmware: %@
      public static func deviceFirmware(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.device_firmware", String(describing: p1))
      }
      /// Hardware: %@
      public static func deviceHardware(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.device_hardware", String(describing: p1))
      }
      /// Device info
      public static var deviceInfoHeading: String { return L10n.tr("Localizable", "native_home.config.device_info_heading") }
      /// by %@
      public static func deviceManufacturer(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.device_manufacturer", String(describing: p1))
      }
      /// Device / service not found.
      public static var deviceNotFound: String { return L10n.tr("Localizable", "native_home.config.device_not_found") }
      /// Part of %@
      public static func devicePartOf(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.device_part_of", String(describing: p1))
      }
      /// Part of
      public static var devicePartOfLabel: String { return L10n.tr("Localizable", "native_home.config.device_part_of_label") }
      /// Serial number: %@
      public static func deviceSerialNumber(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.device_serial_number", String(describing: p1))
      }
      /// Version %@
      public static func deviceVersion(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.device_version", String(describing: p1))
      }
      /// Visit
      public static var deviceVisit: String { return L10n.tr("Localizable", "native_home.config.device_visit") }
      /// No devices
      public static var devicesNone: String { return L10n.tr("Localizable", "native_home.config.devices_none") }
      /// Devices
      public static var devicesTitle: String { return L10n.tr("Localizable", "native_home.config.devices_title") }
      /// Don't group
      public static var dontGroup: String { return L10n.tr("Localizable", "native_home.config.dont_group") }
      /// Assist
      public static var entitiesAssist: String { return L10n.tr("Localizable", "native_home.config.entities_assist") }
      /// Configuration
      public static var entitiesConfig: String { return L10n.tr("Localizable", "native_home.config.entities_config") }
      /// Controls
      public static var entitiesControl: String { return L10n.tr("Localizable", "native_home.config.entities_control") }
      /// Diagnostic
      public static var entitiesDiagnostic: String { return L10n.tr("Localizable", "native_home.config.entities_diagnostic") }
      /// Events
      public static var entitiesEvent: String { return L10n.tr("Localizable", "native_home.config.entities_event") }
      /// No entities
      public static var entitiesNoEntities: String { return L10n.tr("Localizable", "native_home.config.entities_no_entities") }
      /// This device has no entities
      public static var entitiesNone: String { return L10n.tr("Localizable", "native_home.config.entities_none") }
      /// Notifiers
      public static var entitiesNotify: String { return L10n.tr("Localizable", "native_home.config.entities_notify") }
      /// Sensors
      public static var entitiesSensor: String { return L10n.tr("Localizable", "native_home.config.entities_sensor") }
      /// Show less
      public static var entitiesShowLess: String { return L10n.tr("Localizable", "native_home.config.entities_show_less") }
      /// Entities
      public static var entitiesTitle: String { return L10n.tr("Localizable", "native_home.config.entities_title") }
      /// Hidden
      public static var entityHidden: String { return L10n.tr("Localizable", "native_home.config.entity_hidden") }
      /// Filters
      public static var filters: String { return L10n.tr("Localizable", "native_home.config.filters") }
      /// Group by %@
      public static func groupBy(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.group_by", String(describing: p1))
      }
      /// Looks like you don't have any helpers yet!
      public static var helpersNone: String { return L10n.tr("Localizable", "native_home.config.helpers_none") }
      /// Helpers
      public static var helpersTitle: String { return L10n.tr("Localizable", "native_home.config.helpers_title") }
      /// Integration entries
      public static var integrationEntries: String { return L10n.tr("Localizable", "native_home.config.integration_entries") }
      /// No entries
      public static var integrationNoEntries: String { return L10n.tr("Localizable", "native_home.config.integration_no_entries") }
      /// This integration was not set up via the UI; you have either set it up in YAML, or it is a dependency set up by another integration. If you want to configure it, you will need to do so in your configuration.yaml file.
      public static var integrationYamlEntry: String { return L10n.tr("Localizable", "native_home.config.integration_yaml_entry") }
      /// Configured
      public static var integrationsConfigured: String { return L10n.tr("Localizable", "native_home.config.integrations_configured") }
      /// Disabled
      public static var integrationsDisabled: String { return L10n.tr("Localizable", "native_home.config.integrations_disabled") }
      /// Discovered
      public static var integrationsDiscovered: String { return L10n.tr("Localizable", "native_home.config.integrations_discovered") }
      /// Ignored
      public static var integrationsIgnored: String { return L10n.tr("Localizable", "native_home.config.integrations_ignored") }
      /// No devices or entities
      public static var integrationsNoDevicesOrEntities: String { return L10n.tr("Localizable", "native_home.config.integrations_no_devices_or_entities") }
      /// Nothing configured yet
      public static var integrationsNone: String { return L10n.tr("Localizable", "native_home.config.integrations_none") }
      /// No integrations found
      public static var integrationsNoneFound: String { return L10n.tr("Localizable", "native_home.config.integrations_none_found") }
      /// Search integrations
      public static var integrationsSearch: String { return L10n.tr("Localizable", "native_home.config.integrations_search") }
      /// Show disabled integrations
      public static var integrationsShowDisabled: String { return L10n.tr("Localizable", "native_home.config.integrations_show_disabled") }
      /// Show ignored integrations
      public static var integrationsShowIgnored: String { return L10n.tr("Localizable", "native_home.config.integrations_show_ignored") }
      /// Integrations
      public static var integrationsTitle: String { return L10n.tr("Localizable", "native_home.config.integrations_title") }
      /// You don't have any labels
      public static var labelsNone: String { return L10n.tr("Localizable", "native_home.config.labels_none") }
      /// Labels
      public static var labelsTitle: String { return L10n.tr("Localizable", "native_home.config.labels_title") }
      /// Last activated
      public static var lastActivated: String { return L10n.tr("Localizable", "native_home.config.last_activated") }
      /// Last triggered
      public static var lastTriggered: String { return L10n.tr("Localizable", "native_home.config.last_triggered") }
      /// The page could not be loaded.
      public static var loadFailed: String { return L10n.tr("Localizable", "native_home.config.load_failed") }
      /// Never
      public static var never: String { return L10n.tr("Localizable", "native_home.config.never") }
      /// No matching results
      public static var noResults: String { return L10n.tr("Localizable", "native_home.config.no_results") }
      /// People configured via configuration.yaml cannot be edited via the UI.
      public static var peopleConfiguredInYaml: String { return L10n.tr("Localizable", "native_home.config.people_configured_in_yaml") }
      /// Looks like you have not added any people yet.
      public static var peopleNone: String { return L10n.tr("Localizable", "native_home.config.people_none") }
      /// People
      public static var peopleTitle: String { return L10n.tr("Localizable", "native_home.config.people_title") }
      /// Run actions
      public static var runActions: String { return L10n.tr("Localizable", "native_home.config.run_actions") }
      /// Run
      public static var runScript: String { return L10n.tr("Localizable", "native_home.config.run_script") }
      /// Entities
      public static var sceneEntities: String { return L10n.tr("Localizable", "native_home.config.scene_entities") }
      /// Scenes
      public static var scenesHeading: String { return L10n.tr("Localizable", "native_home.config.scenes_heading") }
      /// No scenes
      public static var scenesNone: String { return L10n.tr("Localizable", "native_home.config.scenes_none") }
      /// We couldn't find any scenes
      public static var scenesNoneFound: String { return L10n.tr("Localizable", "native_home.config.scenes_none_found") }
      /// Scenes
      public static var scenesTitle: String { return L10n.tr("Localizable", "native_home.config.scenes_title") }
      /// Scripts
      public static var scriptsHeading: String { return L10n.tr("Localizable", "native_home.config.scripts_heading") }
      /// No scripts
      public static var scriptsNone: String { return L10n.tr("Localizable", "native_home.config.scripts_none") }
      /// We couldn't find any scripts
      public static var scriptsNoneFound: String { return L10n.tr("Localizable", "native_home.config.scripts_none_found") }
      /// Scripts
      public static var scriptsTitle: String { return L10n.tr("Localizable", "native_home.config.scripts_title") }
      /// Search
      public static var search: String { return L10n.tr("Localizable", "native_home.config.search") }
      /// Service info
      public static var serviceInfoHeading: String { return L10n.tr("Localizable", "native_home.config.service_info_heading") }
      /// Status
      public static var status: String { return L10n.tr("Localizable", "native_home.config.status") }
      /// Available
      public static var statusAvailable: String { return L10n.tr("Localizable", "native_home.config.status_available") }
      /// Disabled
      public static var statusDisabled: String { return L10n.tr("Localizable", "native_home.config.status_disabled") }
      /// Enabled
      public static var statusEnabled: String { return L10n.tr("Localizable", "native_home.config.status_enabled") }
      /// Hidden
      public static var statusHidden: String { return L10n.tr("Localizable", "native_home.config.status_hidden") }
      /// Not provided
      public static var statusNotProvided: String { return L10n.tr("Localizable", "native_home.config.status_not_provided") }
      /// Unmanageable
      public static var statusReadOnly: String { return L10n.tr("Localizable", "native_home.config.status_read_only") }
      /// Unavailable
      public static var statusUnavailable: String { return L10n.tr("Localizable", "native_home.config.status_unavailable") }
      /// Visible
      public static var statusVisible: String { return L10n.tr("Localizable", "native_home.config.status_visible") }
      /// Last scanned: %@
      public static func tagsLastScanned(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.config.tags_last_scanned", String(describing: p1))
      }
      /// Never scanned
      public static var tagsNeverScanned: String { return L10n.tr("Localizable", "native_home.config.tags_never_scanned") }
      /// No tags
      public static var tagsNone: String { return L10n.tr("Localizable", "native_home.config.tags_none") }
      /// Tags
      public static var tagsTitle: String { return L10n.tr("Localizable", "native_home.config.tags_title") }
      /// Ungrouped
      public static var ungrouped: String { return L10n.tr("Localizable", "native_home.config.ungrouped") }
      /// Unnamed device
      public static var unnamedDevice: String { return L10n.tr("Localizable", "native_home.config.unnamed_device") }
      /// Local user
      public static var usersLocal: String { return L10n.tr("Localizable", "native_home.config.users_local") }
      /// Disabled
      public static var usersNotActive: String { return L10n.tr("Localizable", "native_home.config.users_not_active") }
      /// Owner
      public static var usersOwner: String { return L10n.tr("Localizable", "native_home.config.users_owner") }
      /// System user
      public static var usersSystem: String { return L10n.tr("Localizable", "native_home.config.users_system") }
      /// Users
      public static var usersTitle: String { return L10n.tr("Localizable", "native_home.config.users_title") }
      /// Zones configured via configuration.yaml cannot be edited via the UI.
      public static var zonesConfiguredInYaml: String { return L10n.tr("Localizable", "native_home.config.zones_configured_in_yaml") }
      /// Home Assistant location
      public static var zonesHome: String { return L10n.tr("Localizable", "native_home.config.zones_home") }
      /// Looks like you have not created any zones yet.
      public static var zonesNone: String { return L10n.tr("Localizable", "native_home.config.zones_none") }
      /// Zones
      public static var zonesTitle: String { return L10n.tr("Localizable", "native_home.config.zones_title") }
      public enum AutomationsSearch {
        /// Search %li automation
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.automations_search.one", p1)
        }
        /// Search %li automations
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.automations_search.other", p1)
        }
      }
      public enum CountDevices {
        /// %li device
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_devices.one", p1)
        }
        /// %li devices
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_devices.other", p1)
        }
      }
      public enum CountEntities {
        /// %li entity
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_entities.one", p1)
        }
        /// %li entities
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_entities.other", p1)
        }
      }
      public enum CountEntries {
        /// %li entry
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_entries.one", p1)
        }
        /// %li entries
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_entries.other", p1)
        }
      }
      public enum CountServices {
        /// %li service
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_services.one", p1)
        }
        /// %li services
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.count_services.other", p1)
        }
      }
      public enum DeviceDisabledBy {
        /// The device is disabled by %@
        public static func device(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.config.device_disabled_by.device", String(describing: p1))
        }
        /// The service is disabled by %@
        public static func service(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.config.device_disabled_by.service", String(describing: p1))
        }
        public enum Cause {
          /// config entry
          public static var configEntry: String { return L10n.tr("Localizable", "native_home.config.device_disabled_by.cause.config_entry") }
          /// parent device
          public static var device: String { return L10n.tr("Localizable", "native_home.config.device_disabled_by.cause.device") }
          /// Home Assistant
          public static var hass: String { return L10n.tr("Localizable", "native_home.config.device_disabled_by.cause.hass") }
          /// integration
          public static var integration: String { return L10n.tr("Localizable", "native_home.config.device_disabled_by.cause.integration") }
          /// user
          public static var user: String { return L10n.tr("Localizable", "native_home.config.device_disabled_by.cause.user") }
        }
      }
      public enum DevicesSearch {
        /// Search %li device
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.devices_search.one", p1)
        }
        /// Search %li devices
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.devices_search.other", p1)
        }
      }
      public enum EntitiesDisabled {
        /// +%li disabled entity
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.entities_disabled.one", p1)
        }
        /// +%li disabled entities
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.entities_disabled.other", p1)
        }
      }
      public enum EntitiesSearch {
        /// Search %li entity
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.entities_search.one", p1)
        }
        /// Search %li entities
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.entities_search.other", p1)
        }
      }
      public enum EntriesAttention {
        public enum All {
          public enum FailedUnload {
            /// %li entry failed to unload
            public static func one(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.failed_unload.one", p1)
            }
            /// %li entries failed to unload
            public static func other(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.failed_unload.other", p1)
            }
          }
          public enum MigrationError {
            /// %li entry failed to migrate
            public static func one(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.migration_error.one", p1)
            }
            /// %li entries failed to migrate
            public static func other(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.migration_error.other", p1)
            }
          }
          public enum NotLoaded {
            /// %li entry is not loaded
            public static func one(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.not_loaded.one", p1)
            }
            /// %li entries are not loaded
            public static func other(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.not_loaded.other", p1)
            }
          }
          public enum Other {
            /// %li entry needs attention
            public static func one(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.other.one", p1)
            }
            /// %li entries need attention
            public static func other(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.other.other", p1)
            }
          }
          public enum SetupError {
            /// %li entry failed to set up
            public static func one(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.setup_error.one", p1)
            }
            /// %li entries failed to set up
            public static func other(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.setup_error.other", p1)
            }
          }
          public enum SetupRetry {
            /// %li entry failed to set up, retrying
            public static func one(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.setup_retry.one", p1)
            }
            /// %li entries failed to set up, retrying
            public static func other(_ p1: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.all.setup_retry.other", p1)
            }
          }
        }
        public enum Some {
          /// %1$li of %2$li entries failed to unload
          public static func failedUnload(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Localizable", "native_home.config.entries_attention.some.failed_unload", p1, p2)
          }
          /// %1$li of %2$li entries failed to migrate
          public static func migrationError(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Localizable", "native_home.config.entries_attention.some.migration_error", p1, p2)
          }
          /// %1$li of %2$li entries failed to set up
          public static func setupError(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Localizable", "native_home.config.entries_attention.some.setup_error", p1, p2)
          }
          /// %1$li of %2$li entries failed to set up, retrying
          public static func setupRetry(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Localizable", "native_home.config.entries_attention.some.setup_retry", p1, p2)
          }
          public enum NotLoaded {
            /// %1$li of %2$li entries is not loaded
            public static func one(_ p1: Int, _ p2: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.some.not_loaded.one", p1, p2)
            }
            /// %1$li of %2$li entries are not loaded
            public static func other(_ p1: Int, _ p2: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.some.not_loaded.other", p1, p2)
            }
          }
          public enum Other {
            /// %1$li of %2$li entries needs attention
            public static func one(_ p1: Int, _ p2: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.some.other.one", p1, p2)
            }
            /// %1$li of %2$li entries need attention
            public static func other(_ p1: Int, _ p2: Int) -> String {
              return L10n.tr("Localizable", "native_home.config.entries_attention.some.other.other", p1, p2)
            }
          }
        }
      }
      public enum EntryState {
        /// Failed to unload
        public static var failedUnload: String { return L10n.tr("Localizable", "native_home.config.entry_state.failed_unload") }
        /// Loaded
        public static var loaded: String { return L10n.tr("Localizable", "native_home.config.entry_state.loaded") }
        /// Migration error
        public static var migrationError: String { return L10n.tr("Localizable", "native_home.config.entry_state.migration_error") }
        /// Not loaded
        public static var notLoaded: String { return L10n.tr("Localizable", "native_home.config.entry_state.not_loaded") }
        /// Failed to set up
        public static var setupError: String { return L10n.tr("Localizable", "native_home.config.entry_state.setup_error") }
        /// Initializing
        public static var setupInProgress: String { return L10n.tr("Localizable", "native_home.config.entry_state.setup_in_progress") }
        /// Failed setup, will retry
        public static var setupRetry: String { return L10n.tr("Localizable", "native_home.config.entry_state.setup_retry") }
        /// Unknown
        public static var unknown: String { return L10n.tr("Localizable", "native_home.config.entry_state.unknown") }
        /// Unloading
        public static var unloadInProgress: String { return L10n.tr("Localizable", "native_home.config.entry_state.unload_in_progress") }
      }
      public enum HelperType {
        /// Counter
        public static var counter: String { return L10n.tr("Localizable", "native_home.config.helper_type.counter") }
        /// Toggle
        public static var inputBoolean: String { return L10n.tr("Localizable", "native_home.config.helper_type.input_boolean") }
        /// Button
        public static var inputButton: String { return L10n.tr("Localizable", "native_home.config.helper_type.input_button") }
        /// Date and/or time
        public static var inputDatetime: String { return L10n.tr("Localizable", "native_home.config.helper_type.input_datetime") }
        /// Number
        public static var inputNumber: String { return L10n.tr("Localizable", "native_home.config.helper_type.input_number") }
        /// Dropdown
        public static var inputSelect: String { return L10n.tr("Localizable", "native_home.config.helper_type.input_select") }
        /// Text
        public static var inputText: String { return L10n.tr("Localizable", "native_home.config.helper_type.input_text") }
        /// Schedule
        public static var schedule: String { return L10n.tr("Localizable", "native_home.config.helper_type.schedule") }
        /// Timer
        public static var timer: String { return L10n.tr("Localizable", "native_home.config.helper_type.timer") }
      }
      public enum HelpersSearch {
        /// Search %li helper
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.helpers_search.one", p1)
        }
        /// Search %li helpers
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.helpers_search.other", p1)
        }
      }
      public enum ScenesSearch {
        /// Search %li scene
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.scenes_search.one", p1)
        }
        /// Search %li scenes
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.scenes_search.other", p1)
        }
      }
      public enum ScriptsSearch {
        /// Search %li script
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.scripts_search.one", p1)
        }
        /// Search %li scripts
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.config.scripts_search.other", p1)
        }
      }
      public enum UserGroup {
        /// Administrators
        public static var admin: String { return L10n.tr("Localizable", "native_home.config.user_group.admin") }
        /// Read-only users
        public static var readOnly: String { return L10n.tr("Localizable", "native_home.config.user_group.read_only") }
        /// Unknown
        public static var unknown: String { return L10n.tr("Localizable", "native_home.config.user_group.unknown") }
        /// Users
        public static var users: String { return L10n.tr("Localizable", "native_home.config.user_group.users") }
      }
    }
    public enum Configuration {
      public enum ViewPicker {
        /// Bottom tab menu picker
        public static var bottomMenu: String { return L10n.tr("Localizable", "native_home.configuration.view_picker.bottom_menu") }
        /// Bottom segmented picker
        public static var bottomSegmented: String { return L10n.tr("Localizable", "native_home.configuration.view_picker.bottom_segmented") }
        /// Where a dashboard with several views lets you go between them.
        public static var footer: String { return L10n.tr("Localizable", "native_home.configuration.view_picker.footer") }
        /// Dashboard views
        public static var header: String { return L10n.tr("Localizable", "native_home.configuration.view_picker.header") }
        /// Menu from the title
        public static var titleMenu: String { return L10n.tr("Localizable", "native_home.configuration.view_picker.title_menu") }
        /// Segmented picker at the top
        public static var topSegmented: String { return L10n.tr("Localizable", "native_home.configuration.view_picker.top_segmented") }
      }
    }
    public enum Confirmation {
      /// Are you sure you want to run action “%@”?
      public static func action(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.confirmation.action", String(describing: p1))
      }
    }
    public enum Cover {
      /// Close
      public static var close: String { return L10n.tr("Localizable", "native_home.cover.close") }
      /// Open
      public static var `open`: String { return L10n.tr("Localizable", "native_home.cover.open") }
      /// Stop
      public static var stop: String { return L10n.tr("Localizable", "native_home.cover.stop") }
    }
    public enum Debug {
      /// Native UI configuration
      public static var configuration: String { return L10n.tr("Localizable", "native_home.debug.configuration") }
      /// Debug
      public static var title: String { return L10n.tr("Localizable", "native_home.debug.title") }
    }
    public enum Discovered {
      /// Add
      public static var add: String { return L10n.tr("Localizable", "native_home.discovered.add") }
      /// Adding a device
      public static var addDevice: String { return L10n.tr("Localizable", "native_home.discovered.add_device") }
      /// Ignore
      public static var ignore: String { return L10n.tr("Localizable", "native_home.discovered.ignore") }
      /// No devices were discovered
      public static var `none`: String { return L10n.tr("Localizable", "native_home.discovered.none") }
      /// Open device page
      public static var openConfigurationUrl: String { return L10n.tr("Localizable", "native_home.discovered.open_configuration_url") }
      /// Discovered
      public static var title: String { return L10n.tr("Localizable", "native_home.discovered.title") }
    }
    public enum DiscoveredDevices {
      /// No devices to add
      public static var `none`: String { return L10n.tr("Localizable", "native_home.discovered_devices.none") }
      /// Devices discovered
      public static var title: String { return L10n.tr("Localizable", "native_home.discovered_devices.title") }
      public enum Count {
        /// %li device to add
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.discovered_devices.count.one", p1)
        }
        /// %li devices to add
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.discovered_devices.count.other", p1)
        }
      }
    }
    public enum Energy {
      /// Battery
      public static var battery: String { return L10n.tr("Localizable", "native_home.energy.battery") }
      /// Individual devices
      public static var devices: String { return L10n.tr("Localizable", "native_home.energy.devices") }
      /// Energy distribution
      public static var distribution: String { return L10n.tr("Localizable", "native_home.energy.distribution") }
      /// The energy statistics could not be read.
      public static var failed: String { return L10n.tr("Localizable", "native_home.energy.failed") }
      /// Gas
      public static var gas: String { return L10n.tr("Localizable", "native_home.energy.gas") }
      /// Grid
      public static var grid: String { return L10n.tr("Localizable", "native_home.energy.grid") }
      /// Home
      public static var home: String { return L10n.tr("Localizable", "native_home.energy.home") }
      /// The energy dashboard has not been set up yet. Setting it up has no native version yet.
      public static var notSetUp: String { return L10n.tr("Localizable", "native_home.energy.not_set_up") }
      /// Solar
      public static var solar: String { return L10n.tr("Localizable", "native_home.energy.solar") }
      /// Total
      public static var total: String { return L10n.tr("Localizable", "native_home.energy.total") }
      /// Totals
      public static var totals: String { return L10n.tr("Localizable", "native_home.energy.totals") }
      /// Electricity
      public static var usage: String { return L10n.tr("Localizable", "native_home.energy.usage") }
      /// Water
      public static var water: String { return L10n.tr("Localizable", "native_home.energy.water") }
      public enum Balance {
        /// Total energy exported: %@
        public static func exported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.balance.exported", String(describing: p1))
        }
        /// Total energy imported: %@
        public static func imported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.balance.imported", String(describing: p1))
        }
        /// Net energy exported: %@
        public static func netExport(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.balance.net_export", String(describing: p1))
        }
        /// Net energy imported: %@
        public static func netImport(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.balance.net_import", String(describing: p1))
        }
      }
      public enum Card {
        /// Individual devices detail
        public static var devicesDetail: String { return L10n.tr("Localizable", "native_home.energy.card.devices_detail") }
        /// Energy flow
        public static var energyFlow: String { return L10n.tr("Localizable", "native_home.energy.card.energy_flow") }
        /// Gas consumption
        public static var gasConsumption: String { return L10n.tr("Localizable", "native_home.energy.card.gas_consumption") }
        /// Gas flow
        public static var gasFlow: String { return L10n.tr("Localizable", "native_home.energy.card.gas_flow") }
        /// Current gas flow
        public static var gasFlowNow: String { return L10n.tr("Localizable", "native_home.energy.card.gas_flow_now") }
        /// Grid energy balance
        public static var gridBalance: String { return L10n.tr("Localizable", "native_home.energy.card.grid_balance") }
        /// Current power flow
        public static var powerFlow: String { return L10n.tr("Localizable", "native_home.energy.card.power_flow") }
        /// Power profile
        public static var powerProfile: String { return L10n.tr("Localizable", "native_home.energy.card.power_profile") }
        /// Solar production
        public static var solarProduction: String { return L10n.tr("Localizable", "native_home.energy.card.solar_production") }
        /// Water consumption
        public static var waterConsumption: String { return L10n.tr("Localizable", "native_home.energy.card.water_consumption") }
        /// Water flow
        public static var waterFlow: String { return L10n.tr("Localizable", "native_home.energy.card.water_flow") }
        /// Current water flow
        public static var waterFlowNow: String { return L10n.tr("Localizable", "native_home.energy.card.water_flow_now") }
      }
      public enum Compare {
        /// You are comparing the period %@ with the period %@
        public static func info(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.compare.info", String(describing: p1), String(describing: p2))
        }
      }
      public enum Date {
        /// Combine sources
        public static var combineSources: String { return L10n.tr("Localizable", "native_home.energy.date.combine_sources") }
        /// Compare data
        public static var compare: String { return L10n.tr("Localizable", "native_home.energy.date.compare") }
        /// Download data
        public static var downloadData: String { return L10n.tr("Localizable", "native_home.energy.date.download_data") }
        /// Last 12 months
        public static var last12Months: String { return L10n.tr("Localizable", "native_home.energy.date.last12_months") }
        /// Last 365 days
        public static var last365Days: String { return L10n.tr("Localizable", "native_home.energy.date.last365_days") }
        /// More options
        public static var moreOptions: String { return L10n.tr("Localizable", "native_home.energy.date.more_options") }
        /// Next
        public static var next: String { return L10n.tr("Localizable", "native_home.energy.date.next") }
        /// Now
        public static var now: String { return L10n.tr("Localizable", "native_home.energy.date.now") }
        /// Previous
        public static var previous: String { return L10n.tr("Localizable", "native_home.energy.date.previous") }
        /// Select time period
        public static var selectPeriod: String { return L10n.tr("Localizable", "native_home.energy.date.select_period") }
        /// This quarter
        public static var thisQuarter: String { return L10n.tr("Localizable", "native_home.energy.date.this_quarter") }
      }
      public enum Gauge {
        /// Entity not found
        public static var entityNotFound: String { return L10n.tr("Localizable", "native_home.energy.gauge.entity_not_found") }
        /// Low-carbon electricity consumed
        public static var lowCarbonConsumed: String { return L10n.tr("Localizable", "native_home.energy.gauge.low_carbon_consumed") }
        /// Consumed low-carbon electricity couldn't be calculated
        public static var lowCarbonNotCalculated: String { return L10n.tr("Localizable", "native_home.energy.gauge.low_carbon_not_calculated") }
        /// This card indicates how much of the electricity consumed by your home was generated using non-fossil fuels like solar, wind, and nuclear. The higher, the better!
        public static var lowCarbonTooltip: String { return L10n.tr("Localizable", "native_home.energy.gauge.low_carbon_tooltip") }
        /// Net imported from the grid
        public static var netConsumedGrid: String { return L10n.tr("Localizable", "native_home.energy.gauge.net_consumed_grid") }
        /// Net exported to the grid
        public static var netReturnedGrid: String { return L10n.tr("Localizable", "native_home.energy.gauge.net_returned_grid") }
        /// If the needle is in the purple, you exported more energy to the grid than you imported from it. If it's in the blue, you imported more energy from the grid than you exported.
        public static var neutralityColors: String { return L10n.tr("Localizable", "native_home.energy.gauge.neutrality_colors") }
        /// Grid neutrality could not be calculated
        public static var neutralityNotCalculated: String { return L10n.tr("Localizable", "native_home.energy.gauge.neutrality_not_calculated") }
        /// This card indicates your grid energy usage.
        public static var neutralityTooltip: String { return L10n.tr("Localizable", "native_home.energy.gauge.neutrality_tooltip") }
        /// You have not produced any solar energy
        public static var notProducedSolar: String { return L10n.tr("Localizable", "native_home.energy.gauge.not_produced_solar") }
        /// Self-consumed solar energy
        public static var selfConsumedSolar: String { return L10n.tr("Localizable", "native_home.energy.gauge.self_consumed_solar") }
        /// Self-sufficiency
        public static var selfSufficiency: String { return L10n.tr("Localizable", "native_home.energy.gauge.self_sufficiency") }
        /// Self-sufficiency couldn't be calculated
        public static var selfSufficiencyNotCalculated: String { return L10n.tr("Localizable", "native_home.energy.gauge.self_sufficiency_not_calculated") }
        /// This card indicates how much of the electricity consumed by your home came from on-site sources (such as solar panels or batteries).
        public static var selfSufficiencyTooltip: String { return L10n.tr("Localizable", "native_home.energy.gauge.self_sufficiency_tooltip") }
        /// If this number is typically very low, indicating excess solar production, you might want to consider charging a home battery or electric car from your solar panels at times of high solar production.
        public static var solarConsumedBatteryTooltip: String { return L10n.tr("Localizable", "native_home.energy.gauge.solar_consumed_battery_tooltip") }
        /// Self-consumed solar energy couldn't be calculated
        public static var solarConsumedNotCalculated: String { return L10n.tr("Localizable", "native_home.energy.gauge.solar_consumed_not_calculated") }
        /// This card indicates how much of the solar energy you produced was used by your home instead of being exported to the grid.
        public static var solarConsumedTooltip: String { return L10n.tr("Localizable", "native_home.energy.gauge.solar_consumed_tooltip") }
      }
      public enum Graph {
        /// Change chart type
        public static var changeChartType: String { return L10n.tr("Localizable", "native_home.energy.graph.change_chart_type") }
        /// Net grid cost %@
        public static func netCost(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.graph.net_cost", String(describing: p1))
        }
        /// There is no data to show. It can take up to 2 hours for new data to arrive after you configure your energy dashboard.
        public static var noData: String { return L10n.tr("Localizable", "native_home.energy.graph.no_data") }
        /// There is no data for this period.
        public static var noDataPeriod: String { return L10n.tr("Localizable", "native_home.energy.graph.no_data_period") }
        /// Production %@
        public static func production(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.graph.production", String(describing: p1))
        }
        /// Total %@
        public static func total(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.graph.total", String(describing: p1))
        }
        /// Total produced %@
        public static func totalProduced(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.graph.total_produced", String(describing: p1))
        }
      }
      public enum Phrase {
        /// Battery total
        public static var batteryTotal: String { return L10n.tr("Localizable", "native_home.energy.phrase.battery_total") }
        /// Gas total
        public static var gasTotal: String { return L10n.tr("Localizable", "native_home.energy.phrase.gas_total") }
        /// Grid total
        public static var gridTotal: String { return L10n.tr("Localizable", "native_home.energy.phrase.grid_total") }
        /// Low-carbon
        public static var lowCarbon: String { return L10n.tr("Localizable", "native_home.energy.phrase.low_carbon") }
        /// %@ charged
        public static func namedBatteryCharged(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.phrase.named_battery_charged", String(describing: p1))
        }
        /// %@ discharged
        public static func namedBatteryDischarged(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.phrase.named_battery_discharged", String(describing: p1))
        }
        /// %@ consumed
        public static func namedGridConsumed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.phrase.named_grid_consumed", String(describing: p1))
        }
        /// %@ exported
        public static func namedGridExported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.phrase.named_grid_exported", String(describing: p1))
        }
        /// %@ imported
        public static func namedGridImported(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.phrase.named_grid_imported", String(describing: p1))
        }
        /// Over-reported consumption
        public static var overReportedConsumption: String { return L10n.tr("Localizable", "native_home.energy.phrase.over_reported_consumption") }
        /// Solar total
        public static var solarTotal: String { return L10n.tr("Localizable", "native_home.energy.phrase.solar_total") }
        /// Total costs
        public static var totalCosts: String { return L10n.tr("Localizable", "native_home.energy.phrase.total_costs") }
        /// %@ (untracked)
        public static func untracked(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.energy.phrase.untracked", String(describing: p1))
        }
        /// Untracked consumption
        public static var untrackedConsumption: String { return L10n.tr("Localizable", "native_home.energy.phrase.untracked_consumption") }
        /// Water total
        public static var waterTotal: String { return L10n.tr("Localizable", "native_home.energy.phrase.water_total") }
      }
      public enum Table {
        /// Cost
        public static var cost: String { return L10n.tr("Localizable", "native_home.energy.table.cost") }
        /// Energy
        public static var energy: String { return L10n.tr("Localizable", "native_home.energy.table.energy") }
        /// Previous cost
        public static var previousCost: String { return L10n.tr("Localizable", "native_home.energy.table.previous_cost") }
        /// Previous energy
        public static var previousEnergy: String { return L10n.tr("Localizable", "native_home.energy.table.previous_energy") }
        /// Source
        public static var source: String { return L10n.tr("Localizable", "native_home.energy.table.source") }
      }
      public enum View {
        /// Electricity
        public static var electricity: String { return L10n.tr("Localizable", "native_home.energy.view.electricity") }
        /// Gas
        public static var gas: String { return L10n.tr("Localizable", "native_home.energy.view.gas") }
        /// Now
        public static var now: String { return L10n.tr("Localizable", "native_home.energy.view.now") }
        /// Summary
        public static var summary: String { return L10n.tr("Localizable", "native_home.energy.view.summary") }
        /// Water
        public static var water: String { return L10n.tr("Localizable", "native_home.energy.view.water") }
      }
    }
    public enum Error {
      /// Try again
      public static var retry: String { return L10n.tr("Localizable", "native_home.error.retry") }
      /// Could not load your home
      public static var title: String { return L10n.tr("Localizable", "native_home.error.title") }
    }
    public enum Feature {
      /// Cover favorite positions
      public static var coverFavoritePositions: String { return L10n.tr("Localizable", "native_home.feature.cover_favorite_positions") }
      /// Cover favorite tilt positions
      public static var coverFavoriteTiltPositions: String { return L10n.tr("Localizable", "native_home.feature.cover_favorite_tilt_positions") }
      /// Valve favorite positions
      public static var valveFavoritePositions: String { return L10n.tr("Localizable", "native_home.feature.valve_favorite_positions") }
      public enum AreaControls {
        public enum CoverAwning {
          /// Close area awnings
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_awning.off") }
          /// Open area awnings
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_awning.on") }
        }
        public enum CoverBlind {
          /// Close area blinds
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_blind.off") }
          /// Open area blinds
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_blind.on") }
        }
        public enum CoverCurtain {
          /// Close area curtains
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_curtain.off") }
          /// Open area curtains
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_curtain.on") }
        }
        public enum CoverDamper {
          /// Close area dampers
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_damper.off") }
          /// Open area dampers
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_damper.on") }
        }
        public enum CoverDoor {
          /// Close area doors
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_door.off") }
          /// Open area doors
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_door.on") }
        }
        public enum CoverGarage {
          /// Close garage door
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_garage.off") }
          /// Open garage door
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_garage.on") }
        }
        public enum CoverGate {
          /// Close area gates
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_gate.off") }
          /// Open area gates
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_gate.on") }
        }
        public enum CoverShade {
          /// Close area shades
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_shade.off") }
          /// Open area shades
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_shade.on") }
        }
        public enum CoverShutter {
          /// Close area shutters
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_shutter.off") }
          /// Open area shutters
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_shutter.on") }
        }
        public enum CoverWindow {
          /// Close area windows
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_window.off") }
          /// Open area windows
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.cover_window.on") }
        }
        public enum Fan {
          /// Turn off area fans
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.fan.off") }
          /// Turn on area fans
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.fan.on") }
        }
        public enum Light {
          /// Turn off area lights
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.light.off") }
          /// Turn on area lights
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.light.on") }
        }
        public enum Switch {
          /// Turn off area switches
          public static var off: String { return L10n.tr("Localizable", "native_home.feature.area_controls.switch.off") }
          /// Turn on area switches
          public static var on: String { return L10n.tr("Localizable", "native_home.feature.area_controls.switch.on") }
        }
      }
      public enum DateSet {
        /// Select date
        public static var pickerTitle: String { return L10n.tr("Localizable", "native_home.feature.date_set.picker_title") }
        /// Set date
        public static var setDate: String { return L10n.tr("Localizable", "native_home.feature.date_set.set_date") }
        /// Today
        public static var today: String { return L10n.tr("Localizable", "native_home.feature.date_set.today") }
      }
      public enum Fan {
        /// Oscillate
        public static var oscillate: String { return L10n.tr("Localizable", "native_home.feature.fan.oscillate") }
      }
      public enum Forecast {
        /// No forecast data available
        public static var empty: String { return L10n.tr("Localizable", "native_home.feature.forecast.empty") }
      }
      public enum Light {
        /// Color temperature
        public static var colorTemperature: String { return L10n.tr("Localizable", "native_home.feature.light.color_temperature") }
        /// Hue
        public static var hue: String { return L10n.tr("Localizable", "native_home.feature.light.hue") }
        /// Saturation
        public static var saturation: String { return L10n.tr("Localizable", "native_home.feature.light.saturation") }
      }
      public enum Media {
        /// Volume
        public static var volume: String { return L10n.tr("Localizable", "native_home.feature.media.volume") }
        /// Volume mute
        public static var volumeMute: String { return L10n.tr("Localizable", "native_home.feature.media.volume_mute") }
        /// Volume unmute
        public static var volumeUnmute: String { return L10n.tr("Localizable", "native_home.feature.media.volume_unmute") }
      }
      public enum Timer {
        /// Presets
        public static var presets: String { return L10n.tr("Localizable", "native_home.feature.timer.presets") }
        /// Restart
        public static var restart: String { return L10n.tr("Localizable", "native_home.feature.timer.restart") }
        /// Start timer for %@
        public static func startPreset(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.feature.timer.start_preset", String(describing: p1))
        }
      }
      public enum Update {
        /// Create
        public static var backupCreate: String { return L10n.tr("Localizable", "native_home.feature.update.backup_create") }
        /// No
        public static var backupNo: String { return L10n.tr("Localizable", "native_home.feature.update.backup_no") }
        /// This will create a backup before installing.
        public static var backupText: String { return L10n.tr("Localizable", "native_home.feature.update.backup_text") }
        /// Create backup?
        public static var backupTitle: String { return L10n.tr("Localizable", "native_home.feature.update.backup_title") }
        /// Install
        public static var install: String { return L10n.tr("Localizable", "native_home.feature.update.install") }
        /// Skip
        public static var skip: String { return L10n.tr("Localizable", "native_home.feature.update.skip") }
      }
      public enum Valve {
        /// Close valve
        public static var closeLabel: String { return L10n.tr("Localizable", "native_home.feature.valve.close_label") }
        /// Open valve
        public static var openLabel: String { return L10n.tr("Localizable", "native_home.feature.valve.open_label") }
        /// Stop valve
        public static var stopLabel: String { return L10n.tr("Localizable", "native_home.feature.valve.stop_label") }
      }
    }
    public enum History {
      /// Change sources
      public static var changeSources: String { return L10n.tr("Localizable", "native_home.history.change_sources") }
      /// Clear filter
      public static var clearFilter: String { return L10n.tr("Localizable", "native_home.history.clear_filter") }
      /// The history could not be read.
      public static var failed: String { return L10n.tr("Localizable", "native_home.history.failed") }
      /// No state history found.
      public static var noHistory: String { return L10n.tr("Localizable", "native_home.history.no_history") }
      /// No history for the current selection. Try changing the targets, filters, or time range.
      public static var noResults: String { return L10n.tr("Localizable", "native_home.history.no_results") }
      /// No results found
      public static var noResultsTitle: String { return L10n.tr("Localizable", "native_home.history.no_results_title") }
      /// No targets selected
      public static var noTargets: String { return L10n.tr("Localizable", "native_home.history.no_targets") }
      /// Sources
      public static var sources: String { return L10n.tr("Localizable", "native_home.history.sources") }
      /// Sources: %li
      public static func sourcesCount(_ p1: Int) -> String {
        return L10n.tr("Localizable", "native_home.history.sources_count", p1)
      }
      /// Select areas, devices, entities or labels to see their history
      public static var startSearch: String { return L10n.tr("Localizable", "native_home.history.start_search") }
      /// Nothing to show yet
      public static var startSearchTitle: String { return L10n.tr("Localizable", "native_home.history.start_search_title") }
      public enum Range {
        /// Last 12 hours
        public static var last12Hours: String { return L10n.tr("Localizable", "native_home.history.range.last12_hours") }
        /// Last 24 hours
        public static var last24Hours: String { return L10n.tr("Localizable", "native_home.history.range.last24_hours") }
        /// Last 30 days
        public static var last30Days: String { return L10n.tr("Localizable", "native_home.history.range.last30_days") }
        /// Last 7 days
        public static var last7Days: String { return L10n.tr("Localizable", "native_home.history.range.last7_days") }
        /// Last hour
        public static var lastHour: String { return L10n.tr("Localizable", "native_home.history.range.last_hour") }
        /// Select
        public static var select: String { return L10n.tr("Localizable", "native_home.history.range.select") }
        /// This month
        public static var thisMonth: String { return L10n.tr("Localizable", "native_home.history.range.this_month") }
        /// This week
        public static var thisWeek: String { return L10n.tr("Localizable", "native_home.history.range.this_week") }
        /// This year
        public static var thisYear: String { return L10n.tr("Localizable", "native_home.history.range.this_year") }
        /// Time from
        public static var timeFrom: String { return L10n.tr("Localizable", "native_home.history.range.time_from") }
        /// Time to
        public static var timeTo: String { return L10n.tr("Localizable", "native_home.history.range.time_to") }
        /// Today
        public static var today: String { return L10n.tr("Localizable", "native_home.history.range.today") }
        /// Yesterday
        public static var yesterday: String { return L10n.tr("Localizable", "native_home.history.range.yesterday") }
      }
      public enum ShowResults {
        /// Show %li result
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.history.show_results.one", p1)
        }
        /// Show %li results
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.history.show_results.other", p1)
        }
      }
      public enum Target {
        /// Add target
        public static var add: String { return L10n.tr("Localizable", "native_home.history.target.add") }
        /// Areas
        public static var areas: String { return L10n.tr("Localizable", "native_home.history.target.areas") }
        /// Devices
        public static var devices: String { return L10n.tr("Localizable", "native_home.history.target.devices") }
        /// Entities
        public static var entities: String { return L10n.tr("Localizable", "native_home.history.target.entities") }
        /// Labels
        public static var labels: String { return L10n.tr("Localizable", "native_home.history.target.labels") }
        /// No targets
        public static var noTargets: String { return L10n.tr("Localizable", "native_home.history.target.no_targets") }
        /// Remove
        public static var remove: String { return L10n.tr("Localizable", "native_home.history.target.remove") }
        public enum EntitiesCount {
          /// %li entity
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.history.target.entities_count.one", p1)
          }
          /// %li entities
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.history.target.entities_count.other", p1)
          }
        }
      }
    }
    public enum Lights {
      /// Off
      public static var off: String { return L10n.tr("Localizable", "native_home.lights.off") }
      /// On
      public static var on: String { return L10n.tr("Localizable", "native_home.lights.on") }
      /// On, turn off all lights in %@
      public static func turnOffArea(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.lights.turn_off_area", String(describing: p1))
      }
      /// Off, turn on all lights in %@
      public static func turnOnArea(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.lights.turn_on_area", String(describing: p1))
      }
    }
    public enum Logbook {
      /// Activated
      public static var activated: String { return L10n.tr("Localizable", "native_home.logbook.activated") }
      /// By automation: 
      public static var byAutomation: String { return L10n.tr("Localizable", "native_home.logbook.by_automation") }
      /// By script: 
      public static var byScript: String { return L10n.tr("Localizable", "native_home.logbook.by_script") }
      /// By state change: 
      public static var byStateChange: String { return L10n.tr("Localizable", "native_home.logbook.by_state_change") }
      /// By %@
      public static func byUser(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.logbook.by_user", String(describing: p1))
      }
      /// Command sent
      public static var commandSent: String { return L10n.tr("Localizable", "native_home.logbook.command_sent") }
      /// Detected
      public static var detected: String { return L10n.tr("Localizable", "native_home.logbook.detected") }
      /// No activity found.
      public static var empty: String { return L10n.tr("Localizable", "native_home.logbook.empty") }
      /// Event detected
      public static var eventDetected: String { return L10n.tr("Localizable", "native_home.logbook.event_detected") }
      /// The logbook could not be read.
      public static var failed: String { return L10n.tr("Localizable", "native_home.logbook.failed") }
      /// Home Assistant starting
      public static var homeAssistantStarting: String { return L10n.tr("Localizable", "native_home.logbook.home_assistant_starting") }
      /// Home Assistant stopping
      public static var homeAssistantStopping: String { return L10n.tr("Localizable", "native_home.logbook.home_assistant_stopping") }
      /// Manual event received
      public static var manualEvent: String { return L10n.tr("Localizable", "native_home.logbook.manual_event") }
      /// No activity for the current selection. Try changing the targets, filters, or time range.
      public static var noResults: String { return L10n.tr("Localizable", "native_home.logbook.no_results") }
      /// Showing all activity. Add targets to narrow it down.
      public static var noTargets: String { return L10n.tr("Localizable", "native_home.logbook.no_targets") }
      /// Pressed
      public static var pressed: String { return L10n.tr("Localizable", "native_home.logbook.pressed") }
      /// Ran
      public static var ran: String { return L10n.tr("Localizable", "native_home.logbook.ran") }
      /// Responded
      public static var responded: String { return L10n.tr("Localizable", "native_home.logbook.responded") }
      /// Scanned
      public static var scanned: String { return L10n.tr("Localizable", "native_home.logbook.scanned") }
      /// Scheduled
      public static var scheduled: String { return L10n.tr("Localizable", "native_home.logbook.scheduled") }
      /// Sent
      public static var sent: String { return L10n.tr("Localizable", "native_home.logbook.sent") }
      /// Spoke
      public static var spoke: String { return L10n.tr("Localizable", "native_home.logbook.spoke") }
      /// Transcribed
      public static var transcribed: String { return L10n.tr("Localizable", "native_home.logbook.transcribed") }
      /// Triggered
      public static var triggered: String { return L10n.tr("Localizable", "native_home.logbook.triggered") }
      /// Updated
      public static var updated: String { return L10n.tr("Localizable", "native_home.logbook.updated") }
      /// Via %@
      public static func via(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.logbook.via", String(describing: p1))
      }
      public enum Details {
        /// Event
        public static var event: String { return L10n.tr("Localizable", "native_home.logbook.details.event") }
        /// Could not load activity
        public static var failed: String { return L10n.tr("Localizable", "native_home.logbook.details.failed") }
        /// No cause was recorded for this activity.
        public static var noCause: String { return L10n.tr("Localizable", "native_home.logbook.details.no_cause") }
        /// State
        public static var state: String { return L10n.tr("Localizable", "native_home.logbook.details.state") }
        /// Time
        public static var time: String { return L10n.tr("Localizable", "native_home.logbook.details.time") }
        /// Activity details
        public static var title: String { return L10n.tr("Localizable", "native_home.logbook.details.title") }
        /// What happened
        public static var whatHappened: String { return L10n.tr("Localizable", "native_home.logbook.details.what_happened") }
      }
    }
    public enum Map {
      /// Activity
      public static var activity: String { return L10n.tr("Localizable", "native_home.map.activity") }
      /// Activity couldn't be loaded
      public static var activityUnavailable: String { return L10n.tr("Localizable", "native_home.map.activity_unavailable") }
      /// Back
      public static var back: String { return L10n.tr("Localizable", "native_home.map.back") }
      /// Devices
      public static var devices: String { return L10n.tr("Localizable", "native_home.map.devices") }
      /// Directions
      public static var directions: String { return L10n.tr("Localizable", "native_home.map.directions") }
      /// Me
      public static var me: String { return L10n.tr("Localizable", "native_home.map.me") }
      /// No recent activity
      public static var noActivity: String { return L10n.tr("Localizable", "native_home.map.no_activity") }
      /// No one here
      public static var noOneHere: String { return L10n.tr("Localizable", "native_home.map.no_one_here") }
      /// 1 person
      public static var onePerson: String { return L10n.tr("Localizable", "native_home.map.one_person") }
      /// People
      public static var people: String { return L10n.tr("Localizable", "native_home.map.people") }
      /// %li people
      public static func peopleCount(_ p1: Int) -> String {
        return L10n.tr("Localizable", "native_home.map.people_count", p1)
      }
      /// Reset focus
      public static var resetFocus: String { return L10n.tr("Localizable", "native_home.map.reset_focus") }
      /// Settings
      public static var settings: String { return L10n.tr("Localizable", "native_home.map.settings") }
      /// People, devices and zones
      public static var showList: String { return L10n.tr("Localizable", "native_home.map.show_list") }
      /// Show more
      public static var showMore: String { return L10n.tr("Localizable", "native_home.map.show_more") }
      /// Zones
      public static var zones: String { return L10n.tr("Localizable", "native_home.map.zones") }
    }
    public enum Media {
      /// Browse media
      public static var browse: String { return L10n.tr("Localizable", "native_home.media.browse") }
      /// Join
      public static var join: String { return L10n.tr("Localizable", "native_home.media.join") }
      /// Next track
      public static var nextTrack: String { return L10n.tr("Localizable", "native_home.media.next_track") }
      /// Pause
      public static var pause: String { return L10n.tr("Localizable", "native_home.media.pause") }
      /// Play
      public static var play: String { return L10n.tr("Localizable", "native_home.media.play") }
      /// Previous track
      public static var previousTrack: String { return L10n.tr("Localizable", "native_home.media.previous_track") }
      /// Repeat mode
      public static var `repeat`: String { return L10n.tr("Localizable", "native_home.media.repeat") }
      /// Shuffle
      public static var shuffle: String { return L10n.tr("Localizable", "native_home.media.shuffle") }
      /// Sound mode
      public static var soundMode: String { return L10n.tr("Localizable", "native_home.media.sound_mode") }
      /// Stop
      public static var stop: String { return L10n.tr("Localizable", "native_home.media.stop") }
      /// Turn off
      public static var turnOff: String { return L10n.tr("Localizable", "native_home.media.turn_off") }
      /// Turn on
      public static var turnOn: String { return L10n.tr("Localizable", "native_home.media.turn_on") }
      /// Volume down
      public static var volumeDown: String { return L10n.tr("Localizable", "native_home.media.volume_down") }
      /// Mute
      public static var volumeMute: String { return L10n.tr("Localizable", "native_home.media.volume_mute") }
      /// Volume up
      public static var volumeUp: String { return L10n.tr("Localizable", "native_home.media.volume_up") }
    }
    public enum MediaBrowser {
      /// Choose player
      public static var choosePlayer: String { return L10n.tr("Localizable", "native_home.media_browser.choose_player") }
      /// Media browsing error
      public static var error: String { return L10n.tr("Localizable", "native_home.media_browser.error") }
      /// No items
      public static var noItems: String { return L10n.tr("Localizable", "native_home.media_browser.no_items") }
      /// Hidden because the selected player can't play them: %li
      public static func notShown(_ p1: Int) -> String {
        return L10n.tr("Localizable", "native_home.media_browser.not_shown", p1)
      }
      /// Nothing playing
      public static var nothingPlaying: String { return L10n.tr("Localizable", "native_home.media_browser.nothing_playing") }
      /// Play
      public static var play: String { return L10n.tr("Localizable", "native_home.media_browser.play") }
      /// Try again
      public static var retry: String { return L10n.tr("Localizable", "native_home.media_browser.retry") }
      /// This device
      public static var thisDevice: String { return L10n.tr("Localizable", "native_home.media_browser.this_device") }
    }
    public enum Menu {
      /// Assist
      public static var assist: String { return L10n.tr("Localizable", "native_home.menu.assist") }
      /// Edit area
      public static var editArea: String { return L10n.tr("Localizable", "native_home.menu.edit_area") }
      /// Edit dashboard
      public static var editDashboard: String { return L10n.tr("Localizable", "native_home.menu.edit_dashboard") }
      /// Edit overview
      public static var editOverview: String { return L10n.tr("Localizable", "native_home.menu.edit_overview") }
      /// More
      public static var label: String { return L10n.tr("Localizable", "native_home.menu.label") }
      /// Search Home Assistant
      public static var search: String { return L10n.tr("Localizable", "native_home.menu.search") }
    }
    public enum MoreInfo {
      /// Activity
      public static var activity: String { return L10n.tr("Localizable", "native_home.more_info.activity") }
      /// Add to…
      public static var addTo: String { return L10n.tr("Localizable", "native_home.more_info.add_to") }
      /// Create zone from current location
      public static var createZone: String { return L10n.tr("Localizable", "native_home.more_info.create_zone") }
      /// Current humidity
      public static var currentHumidity: String { return L10n.tr("Localizable", "native_home.more_info.current_humidity") }
      /// Current temperature
      public static var currentTemperature: String { return L10n.tr("Localizable", "native_home.more_info.current_temperature") }
      /// Details
      public static var details: String { return L10n.tr("Localizable", "native_home.more_info.details") }
      /// Device info
      public static var deviceInfo: String { return L10n.tr("Localizable", "native_home.more_info.device_info") }
      /// Download snapshot
      public static var downloadSnapshot: String { return L10n.tr("Localizable", "native_home.more_info.download_snapshot") }
      /// Effect
      public static var effect: String { return L10n.tr("Localizable", "native_home.more_info.effect") }
      /// Fan mode
      public static var fanMode: String { return L10n.tr("Localizable", "native_home.more_info.fan_mode") }
      /// History
      public static var history: String { return L10n.tr("Localizable", "native_home.more_info.history") }
      /// 5-minute aggregated
      public static var historyAggregate: String { return L10n.tr("Localizable", "native_home.more_info.history_aggregate") }
      /// Menu
      public static var menu: String { return L10n.tr("Localizable", "native_home.more_info.menu") }
      /// Mode
      public static var mode: String { return L10n.tr("Localizable", "native_home.more_info.mode") }
      /// Preset
      public static var preset: String { return L10n.tr("Localizable", "native_home.more_info.preset") }
      /// Press
      public static var press: String { return L10n.tr("Localizable", "native_home.more_info.press") }
      /// Related
      public static var related: String { return L10n.tr("Localizable", "native_home.more_info.related") }
      /// Run
      public static var run: String { return L10n.tr("Localizable", "native_home.more_info.run") }
      /// Service info
      public static var serviceInfo: String { return L10n.tr("Localizable", "native_home.more_info.service_info") }
      /// Settings
      public static var settings: String { return L10n.tr("Localizable", "native_home.more_info.settings") }
      /// Show more
      public static var showMore: String { return L10n.tr("Localizable", "native_home.more_info.show_more") }
      /// Source
      public static var source: String { return L10n.tr("Localizable", "native_home.more_info.source") }
      public enum AddTo {
        /// App actions
        public static var appActions: String { return L10n.tr("Localizable", "native_home.more_info.add_to.app_actions") }
        /// Automations
        public static var automations: String { return L10n.tr("Localizable", "native_home.more_info.add_to.automations") }
        /// Create as a new action
        public static var newAction: String { return L10n.tr("Localizable", "native_home.more_info.add_to.new_action") }
        /// Create as a new condition
        public static var newCondition: String { return L10n.tr("Localizable", "native_home.more_info.add_to.new_condition") }
        /// Create as a new trigger
        public static var newTrigger: String { return L10n.tr("Localizable", "native_home.more_info.add_to.new_trigger") }
        /// No actions available
        public static var noActions: String { return L10n.tr("Localizable", "native_home.more_info.add_to.no_actions") }
        /// Scripts
        public static var scripts: String { return L10n.tr("Localizable", "native_home.more_info.add_to.scripts") }
      }
      public enum Alarm {
        /// Code
        public static var code: String { return L10n.tr("Localizable", "native_home.more_info.alarm.code") }
        /// Disarm
        public static var disarm: String { return L10n.tr("Localizable", "native_home.more_info.alarm.disarm") }
        /// Enter code
        public static var enterCode: String { return L10n.tr("Localizable", "native_home.more_info.alarm.enter_code") }
        public enum Mode {
          /// Away
          public static var away: String { return L10n.tr("Localizable", "native_home.more_info.alarm.mode.away") }
          /// Custom
          public static var custom: String { return L10n.tr("Localizable", "native_home.more_info.alarm.mode.custom") }
          /// Disarmed
          public static var disarmed: String { return L10n.tr("Localizable", "native_home.more_info.alarm.mode.disarmed") }
          /// Home
          public static var home: String { return L10n.tr("Localizable", "native_home.more_info.alarm.mode.home") }
          /// Night
          public static var night: String { return L10n.tr("Localizable", "native_home.more_info.alarm.mode.night") }
          /// Vacation
          public static var vacation: String { return L10n.tr("Localizable", "native_home.more_info.alarm.mode.vacation") }
        }
      }
      public enum Automation {
        /// Last triggered
        public static var lastTriggered: String { return L10n.tr("Localizable", "native_home.more_info.automation.last_triggered") }
        /// Run actions
        public static var trigger: String { return L10n.tr("Localizable", "native_home.more_info.automation.trigger") }
      }
      public enum Calendar {
        /// No events in the next 7 days
        public static var noEvents: String { return L10n.tr("Localizable", "native_home.more_info.calendar.no_events") }
        /// Tomorrow
        public static var tomorrow: String { return L10n.tr("Localizable", "native_home.more_info.calendar.tomorrow") }
        /// Upcoming events
        public static var upcomingEvents: String { return L10n.tr("Localizable", "native_home.more_info.calendar.upcoming_events") }
      }
      public enum Climate {
        /// Humidity
        public static var humidity: String { return L10n.tr("Localizable", "native_home.more_info.climate.humidity") }
        /// Humidity target
        public static var humidityTarget: String { return L10n.tr("Localizable", "native_home.more_info.climate.humidity_target") }
        /// Temperature
        public static var temperature: String { return L10n.tr("Localizable", "native_home.more_info.climate.temperature") }
      }
      public enum Conversation {
        /// Open Assist
        public static var openAssist: String { return L10n.tr("Localizable", "native_home.more_info.conversation.open_assist") }
      }
      public enum Counter {
        /// Decrement
        public static var decrement: String { return L10n.tr("Localizable", "native_home.more_info.counter.decrement") }
        /// Increment
        public static var increment: String { return L10n.tr("Localizable", "native_home.more_info.counter.increment") }
        /// Reset
        public static var reset: String { return L10n.tr("Localizable", "native_home.more_info.counter.reset") }
      }
      public enum Cover {
        /// Close cover
        public static var closeLabel: String { return L10n.tr("Localizable", "native_home.more_info.cover.close_label") }
        /// Close cover tilt
        public static var closeTiltLabel: String { return L10n.tr("Localizable", "native_home.more_info.cover.close_tilt_label") }
        /// Closes on release
        public static var closesOnRelease: String { return L10n.tr("Localizable", "native_home.more_info.cover.closes_on_release") }
        /// Currently %@
        public static func currently(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.cover.currently", String(describing: p1))
        }
        /// Currently unknown
        public static var currentlyUnknown: String { return L10n.tr("Localizable", "native_home.more_info.cover.currently_unknown") }
        /// Open cover
        public static var openLabel: String { return L10n.tr("Localizable", "native_home.more_info.cover.open_label") }
        /// Open cover tilt
        public static var openTiltLabel: String { return L10n.tr("Localizable", "native_home.more_info.cover.open_tilt_label") }
        /// Opens on release
        public static var opensOnRelease: String { return L10n.tr("Localizable", "native_home.more_info.cover.opens_on_release") }
        /// Position
        public static var position: String { return L10n.tr("Localizable", "native_home.more_info.cover.position") }
        /// Requested %@
        public static func requested(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.cover.requested", String(describing: p1))
        }
        /// Requested closed
        public static var requestedClosed: String { return L10n.tr("Localizable", "native_home.more_info.cover.requested_closed") }
        /// Requested open
        public static var requestedOpen: String { return L10n.tr("Localizable", "native_home.more_info.cover.requested_open") }
        /// Set position to %@
        public static func setPosition(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.cover.set_position", String(describing: p1))
        }
        /// Set tilt position to %@
        public static func setTiltPosition(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.cover.set_tilt_position", String(describing: p1))
        }
        /// Stop cover
        public static var stopLabel: String { return L10n.tr("Localizable", "native_home.more_info.cover.stop_label") }
        /// Tilt position
        public static var tiltPosition: String { return L10n.tr("Localizable", "native_home.more_info.cover.tilt_position") }
      }
      public enum Details {
        /// Attributes
        public static var attributes: String { return L10n.tr("Localizable", "native_home.more_info.details.attributes") }
        /// Copied to clipboard
        public static var copied: String { return L10n.tr("Localizable", "native_home.more_info.details.copied") }
        /// Copies the value
        public static var copy: String { return L10n.tr("Localizable", "native_home.more_info.details.copy") }
        /// Entity
        public static var entity: String { return L10n.tr("Localizable", "native_home.more_info.details.entity") }
        /// ID
        public static var entityId: String { return L10n.tr("Localizable", "native_home.more_info.details.entity_id") }
        /// Last changed
        public static var lastChanged: String { return L10n.tr("Localizable", "native_home.more_info.details.last_changed") }
        /// Last updated
        public static var lastUpdated: String { return L10n.tr("Localizable", "native_home.more_info.details.last_updated") }
        /// None
        public static var `none`: String { return L10n.tr("Localizable", "native_home.more_info.details.none") }
        /// State
        public static var state: String { return L10n.tr("Localizable", "native_home.more_info.details.state") }
        /// Toggle YAML mode
        public static var yaml: String { return L10n.tr("Localizable", "native_home.more_info.details.yaml") }
      }
      public enum Edit {
        /// Edit automation
        public static var automation: String { return L10n.tr("Localizable", "native_home.more_info.edit.automation") }
        /// Edit entity
        public static var entity: String { return L10n.tr("Localizable", "native_home.more_info.edit.entity") }
        /// Edit person
        public static var person: String { return L10n.tr("Localizable", "native_home.more_info.edit.person") }
        /// Edit scene
        public static var scene: String { return L10n.tr("Localizable", "native_home.more_info.edit.scene") }
        /// Edit script
        public static var script: String { return L10n.tr("Localizable", "native_home.more_info.edit.script") }
      }
      public enum Fan {
        public enum Speed {
          /// High
          public static var high: String { return L10n.tr("Localizable", "native_home.more_info.fan.speed.high") }
          /// Low
          public static var low: String { return L10n.tr("Localizable", "native_home.more_info.fan.speed.low") }
          /// Medium
          public static var medium: String { return L10n.tr("Localizable", "native_home.more_info.fan.speed.medium") }
        }
      }
      public enum Favorites {
        /// Copy favorites to...
        public static var copy: String { return L10n.tr("Localizable", "native_home.more_info.favorites.copy") }
        /// Edit favorites
        public static var edit: String { return L10n.tr("Localizable", "native_home.more_info.favorites.edit") }
        /// Reset favorites
        public static var reset: String { return L10n.tr("Localizable", "native_home.more_info.favorites.reset") }
      }
      public enum Humidifier {
        /// State
        public static var state: String { return L10n.tr("Localizable", "native_home.more_info.humidifier.state") }
      }
      public enum LawnMower {
        /// Return to dock
        public static var dock: String { return L10n.tr("Localizable", "native_home.more_info.lawn_mower.dock") }
        /// Pause
        public static var pause: String { return L10n.tr("Localizable", "native_home.more_info.lawn_mower.pause") }
        /// Start mowing
        public static var start: String { return L10n.tr("Localizable", "native_home.more_info.lawn_mower.start") }
        /// Stop
        public static var stop: String { return L10n.tr("Localizable", "native_home.more_info.lawn_mower.stop") }
      }
      public enum Light {
        /// Set favorite color %li
        public static func favoriteColor(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.more_info.light.favorite_color", p1)
        }
      }
      public enum Related {
        /// Area
        public static var area: String { return L10n.tr("Localizable", "native_home.more_info.related.area") }
        /// Automations
        public static var automation: String { return L10n.tr("Localizable", "native_home.more_info.related.automation") }
        /// Context
        public static var context: String { return L10n.tr("Localizable", "native_home.more_info.related.context") }
        /// Device
        public static var device: String { return L10n.tr("Localizable", "native_home.more_info.related.device") }
        /// No related items found.
        public static var empty: String { return L10n.tr("Localizable", "native_home.more_info.related.empty") }
        /// Entities
        public static var entity: String { return L10n.tr("Localizable", "native_home.more_info.related.entity") }
        /// Floor
        public static var floor: String { return L10n.tr("Localizable", "native_home.more_info.related.floor") }
        /// Groups
        public static var group: String { return L10n.tr("Localizable", "native_home.more_info.related.group") }
        /// Integration
        public static var integration: String { return L10n.tr("Localizable", "native_home.more_info.related.integration") }
        /// Scenes
        public static var scene: String { return L10n.tr("Localizable", "native_home.more_info.related.scene") }
        /// Scripts
        public static var script: String { return L10n.tr("Localizable", "native_home.more_info.related.script") }
      }
      public enum Remote {
        /// Current activity
        public static var activity: String { return L10n.tr("Localizable", "native_home.more_info.remote.activity") }
      }
      public enum Script {
        /// Cancel
        public static var cancel: String { return L10n.tr("Localizable", "native_home.more_info.script.cancel") }
        /// Cancel all
        public static var cancelAll: String { return L10n.tr("Localizable", "native_home.more_info.script.cancel_all") }
        /// This script asks for values before it runs. Filling them in has no native version yet.
        public static var fieldsUnavailable: String { return L10n.tr("Localizable", "native_home.more_info.script.fields_unavailable") }
        /// Idle
        public static var idle: String { return L10n.tr("Localizable", "native_home.more_info.script.idle") }
        /// Run
        public static var run: String { return L10n.tr("Localizable", "native_home.more_info.script.run") }
        /// Run script
        public static var runScript: String { return L10n.tr("Localizable", "native_home.more_info.script.run_script") }
        /// %li running…
        public static func runningParallel(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.more_info.script.running_parallel", p1)
        }
        /// %li queued
        public static func runningQueued(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.more_info.script.running_queued", p1)
        }
        /// Running…
        public static var runningSingle: String { return L10n.tr("Localizable", "native_home.more_info.script.running_single") }
      }
      public enum Settings {
        /// Add label
        public static var addLabel: String { return L10n.tr("Localizable", "native_home.more_info.settings.add_label") }
        /// Area
        public static var area: String { return L10n.tr("Localizable", "native_home.more_info.settings.area") }
        /// Copy entity ID
        public static var copyEntityId: String { return L10n.tr("Localizable", "native_home.more_info.settings.copy_entity_id") }
        /// Delete
        public static var delete: String { return L10n.tr("Localizable", "native_home.more_info.settings.delete") }
        /// Deleting “%@” is an irreversible action. Are you sure you want to continue?
        public static func deleteConfirmation(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.settings.delete_confirmation", String(describing: p1))
        }
        /// Cannot change status. Disabled by %@.
        public static func disabledBy(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.settings.disabled_by", String(describing: p1))
        }
        /// Enabled
        public static var enabled: String { return L10n.tr("Localizable", "native_home.more_info.settings.enabled") }
        /// Disabled entities will not be added to Home Assistant.
        public static var enabledDescription: String { return L10n.tr("Localizable", "native_home.more_info.settings.enabled_description") }
        /// Entity ID
        public static var entityId: String { return L10n.tr("Localizable", "native_home.more_info.settings.entity_id") }
        /// This entity is unavailable.
        public static var entityUnavailable: String { return L10n.tr("Localizable", "native_home.more_info.settings.entity_unavailable") }
        /// The settings could not be saved
        public static var failed: String { return L10n.tr("Localizable", "native_home.more_info.settings.failed") }
        /// Icon
        public static var icon: String { return L10n.tr("Localizable", "native_home.more_info.settings.icon") }
        /// Main entity of the device (%@)
        public static func mainEntity(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.settings.main_entity", String(describing: p1))
        }
        /// Represents the device's main function and has no separate name.
        public static var mainEntityDescription: String { return L10n.tr("Localizable", "native_home.more_info.settings.main_entity_description") }
        /// Name
        public static var name: String { return L10n.tr("Localizable", "native_home.more_info.settings.name") }
        /// Display precision
        public static var precision: String { return L10n.tr("Localizable", "native_home.more_info.settings.precision") }
        /// Default (%@)
        public static func precisionDefault(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.settings.precision_default", String(describing: p1))
        }
        /// Restore entity ID
        public static var restoreEntityId: String { return L10n.tr("Localizable", "native_home.more_info.settings.restore_entity_id") }
        /// Restore default name
        public static var restoreName: String { return L10n.tr("Localizable", "native_home.more_info.settings.restore_name") }
        /// Type
        public static var type: String { return L10n.tr("Localizable", "native_home.more_info.settings.type") }
        /// Default (%@)
        public static func typeDefault(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.settings.type_default", String(describing: p1))
        }
        /// This entity has no settings to change.
        public static var unavailable: String { return L10n.tr("Localizable", "native_home.more_info.settings.unavailable") }
        /// Unit of measurement
        public static var unitOfMeasurement: String { return L10n.tr("Localizable", "native_home.more_info.settings.unit_of_measurement") }
        /// Update
        public static var update: String { return L10n.tr("Localizable", "native_home.more_info.settings.update") }
        /// Use device area
        public static var useDeviceArea: String { return L10n.tr("Localizable", "native_home.more_info.settings.use_device_area") }
        /// You can change the device area in the device settings
        public static var useDeviceAreaDescription: String { return L10n.tr("Localizable", "native_home.more_info.settings.use_device_area_description") }
        /// A main entity always uses the area of its device.
        public static var useDeviceAreaRequired: String { return L10n.tr("Localizable", "native_home.more_info.settings.use_device_area_required") }
        /// Visible
        public static var visible: String { return L10n.tr("Localizable", "native_home.more_info.settings.visible") }
        /// Hidden entities will not be included in auto-populated dashboards or when their area, device or label is referenced. Their history is still tracked and you can still interact with them with actions.
        public static var visibleDescription: String { return L10n.tr("Localizable", "native_home.more_info.settings.visible_description") }
        /// Voice assistants
        public static var voiceAssistants: String { return L10n.tr("Localizable", "native_home.more_info.settings.voice_assistants") }
        /// Configure aliases and expose settings for voice assistants
        public static var voiceAssistantsDescription: String { return L10n.tr("Localizable", "native_home.more_info.settings.voice_assistants_description") }
      }
      public enum Siren {
        /// Duration
        public static var duration: String { return L10n.tr("Localizable", "native_home.more_info.siren.duration") }
        /// More controls
        public static var moreControls: String { return L10n.tr("Localizable", "native_home.more_info.siren.more_controls") }
        /// Tone
        public static var tone: String { return L10n.tr("Localizable", "native_home.more_info.siren.tone") }
        /// Volume
        public static var volume: String { return L10n.tr("Localizable", "native_home.more_info.siren.volume") }
      }
      public enum Sun {
        /// Azimuth
        public static var azimuth: String { return L10n.tr("Localizable", "native_home.more_info.sun.azimuth") }
        /// Elevation
        public static var elevation: String { return L10n.tr("Localizable", "native_home.more_info.sun.elevation") }
        /// Rising
        public static var rising: String { return L10n.tr("Localizable", "native_home.more_info.sun.rising") }
        /// Setting
        public static var setting: String { return L10n.tr("Localizable", "native_home.more_info.sun.setting") }
      }
      public enum Toggle {
        /// Toggle %@
        public static func toggle(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.toggle.toggle", String(describing: p1))
        }
        /// Turn %@ off
        public static func turnOff(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.toggle.turn_off", String(describing: p1))
        }
        /// Turn %@ on
        public static func turnOn(_ p1: Any) -> String {
          return L10n.tr("Localizable", "native_home.more_info.toggle.turn_on", String(describing: p1))
        }
      }
      public enum Update {
        /// Create backup before updating
        public static var backup: String { return L10n.tr("Localizable", "native_home.more_info.update.backup") }
        /// Installed version
        public static var installedVersion: String { return L10n.tr("Localizable", "native_home.more_info.update.installed_version") }
        /// Latest version
        public static var latestVersion: String { return L10n.tr("Localizable", "native_home.more_info.update.latest_version") }
        public enum AutoUpdate {
          /// Automatic updates for this item have been enabled; skipping it is, therefore, unavailable. You can either install this update now or wait for Home Assistant to do it automatically.
          public static var text: String { return L10n.tr("Localizable", "native_home.more_info.update.auto_update.text") }
          /// Cannot skip version
          public static var title: String { return L10n.tr("Localizable", "native_home.more_info.update.auto_update.title") }
        }
      }
      public enum Vacuum {
        /// Clean areas
        public static var cleanAreas: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.clean_areas") }
        /// The order in which areas are cleaned may not be supported by your vacuum.
        public static var cleanAreasOrderHint: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.clean_areas_order_hint") }
        /// Clean spot
        public static var cleanSpot: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.clean_spot") }
        /// Configure
        public static var configure: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.configure") }
        /// Configure area mapping
        public static var configureAreaMapping: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.configure_area_mapping") }
        /// Locate
        public static var locate: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.locate") }
        /// No areas mapped
        public static var noAreasHeader: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.no_areas_header") }
        /// Map your vacuum's segments to areas in your home to start cleaning by area.
        public static var noAreasText: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.no_areas_text") }
        /// Ask an administrator to map your vacuum's segments to areas.
        public static var noAreasTextNonAdmin: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.no_areas_text_non_admin") }
        /// Other areas
        public static var otherAreas: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.other_areas") }
        /// Pause
        public static var pause: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.pause") }
        /// Return home
        public static var returnHome: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.return_home") }
        /// Start
        public static var start: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.start") }
        /// Start cleaning
        public static var startCleaningAreas: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.start_cleaning_areas") }
        /// Start/pause
        public static var startPause: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.start_pause") }
        /// Stop
        public static var stop: String { return L10n.tr("Localizable", "native_home.more_info.vacuum.stop") }
      }
      public enum WaterHeater {
        /// Target
        public static var target: String { return L10n.tr("Localizable", "native_home.more_info.water_heater.target") }
      }
    }
    public enum Notifications {
      /// Dismiss
      public static var dismiss: String { return L10n.tr("Localizable", "native_home.notifications.dismiss") }
      /// Dismiss all
      public static var dismissAll: String { return L10n.tr("Localizable", "native_home.notifications.dismiss_all") }
      /// No notifications
      public static var empty: String { return L10n.tr("Localizable", "native_home.notifications.empty") }
      /// Notifications
      public static var title: String { return L10n.tr("Localizable", "native_home.notifications.title") }
    }
    public enum OtherDevices {
      /// Assign area
      public static var assignArea: String { return L10n.tr("Localizable", "native_home.other_devices.assign_area") }
      /// Other devices
      public static var title: String { return L10n.tr("Localizable", "native_home.other_devices.title") }
      public enum AllOrganized {
        /// There are no unassigned devices left. All devices are organized into areas.
        public static var content: String { return L10n.tr("Localizable", "native_home.other_devices.all_organized.content") }
        /// All devices are organized
        public static var title: String { return L10n.tr("Localizable", "native_home.other_devices.all_organized.title") }
      }
    }
    public enum Profile {
      /// Accent color
      public static var accentColor: String { return L10n.tr("Localizable", "native_home.profile.accent_color") }
      /// Are you sure you want to delete the long-lived access token for %@?
      public static func accessTokensConfirmDeleteText(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.access_tokens_confirm_delete_text", String(describing: p1))
      }
      /// Delete long-lived access token?
      public static var accessTokensConfirmDeleteTitle: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_confirm_delete_title") }
      /// Create token
      public static var accessTokensCreate: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_create") }
      /// Failed to create the access token.
      public static var accessTokensCreateFailed: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_create_failed") }
      /// Created %@
      public static func accessTokensCreated(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.access_tokens_created", String(describing: p1))
      }
      /// Token created: %@
      public static func accessTokensCreatedTitle(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.access_tokens_created_title", String(describing: p1))
      }
      /// Failed to delete the access token.
      public static var accessTokensDeleteFailed: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_delete_failed") }
      /// Create long-lived access tokens to allow your scripts to interact with your Home Assistant instance. Each token will be valid for 10 years from creation. The following long-lived access tokens are currently active.
      public static var accessTokensDescription: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_description") }
      /// You have no long-lived access tokens yet.
      public static var accessTokensEmpty: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_empty") }
      /// Generate QR code
      public static var accessTokensGenerateQrCode: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_generate_qr_code") }
      /// Long-lived access tokens
      public static var accessTokensHeader: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_header") }
      /// Learn how to make authenticated requests.
      public static var accessTokensLearnMore: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_learn_more") }
      /// Name
      public static var accessTokensName: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_name") }
      /// A token with this name already exists.
      public static var accessTokensNameExists: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_name_exists") }
      /// Copy your access token. It will not be shown again.
      public static var accessTokensPromptCopy: String { return L10n.tr("Localizable", "native_home.profile.access_tokens_prompt_copy") }
      /// Change password
      public static var changePassword: String { return L10n.tr("Localizable", "native_home.profile.change_password") }
      /// Confirm new password
      public static var changePasswordConfirm: String { return L10n.tr("Localizable", "native_home.profile.change_password_confirm") }
      /// Current password
      public static var changePasswordCurrent: String { return L10n.tr("Localizable", "native_home.profile.change_password_current") }
      /// Not all devices could be logged out
      public static var changePasswordDeleteFailed: String { return L10n.tr("Localizable", "native_home.profile.change_password_delete_failed") }
      /// Do you want to log out from all devices?
      public static var changePasswordLogOutAll: String { return L10n.tr("Localizable", "native_home.profile.change_password_log_out_all") }
      /// This will require you to log in again on all devices with your new password, including this one.
      public static var changePasswordLogOutAllText: String { return L10n.tr("Localizable", "native_home.profile.change_password_log_out_all_text") }
      /// Entered new password values do not match
      public static var changePasswordMismatch: String { return L10n.tr("Localizable", "native_home.profile.change_password_mismatch") }
      /// New password
      public static var changePasswordNew: String { return L10n.tr("Localizable", "native_home.profile.change_password_new") }
      /// New password must be different than current password
      public static var changePasswordNewIsOld: String { return L10n.tr("Localizable", "native_home.profile.change_password_new_is_old") }
      /// Submit
      public static var changePasswordSubmit: String { return L10n.tr("Localizable", "native_home.profile.change_password_submit") }
      /// Password changed successfully
      public static var changePasswordSuccess: String { return L10n.tr("Localizable", "native_home.profile.change_password_success") }
      /// Copied to clipboard
      public static var copied: String { return L10n.tr("Localizable", "native_home.profile.copied") }
      /// Copy
      public static var copy: String { return L10n.tr("Localizable", "native_home.profile.copy") }
      /// You are currently logged in as %@.
      public static func currentUser(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.current_user", String(describing: p1))
      }
      /// Change the order and hide items from the sidebar
      public static var customizeSidebar: String { return L10n.tr("Localizable", "native_home.profile.customize_sidebar") }
      /// Dashboard
      public static var dashboard: String { return L10n.tr("Localizable", "native_home.profile.dashboard") }
      /// Climate
      public static var dashboardClimate: String { return L10n.tr("Localizable", "native_home.profile.dashboard_climate") }
      /// Pick a default dashboard to show.
      public static var dashboardDescription: String { return L10n.tr("Localizable", "native_home.profile.dashboard_description") }
      /// Energy
      public static var dashboardEnergy: String { return L10n.tr("Localizable", "native_home.profile.dashboard_energy") }
      /// Overview
      public static var dashboardHome: String { return L10n.tr("Localizable", "native_home.profile.dashboard_home") }
      /// Lights
      public static var dashboardLight: String { return L10n.tr("Localizable", "native_home.profile.dashboard_light") }
      /// Overview
      public static var dashboardLovelace: String { return L10n.tr("Localizable", "native_home.profile.dashboard_lovelace") }
      /// Maintenance
      public static var dashboardMaintenance: String { return L10n.tr("Localizable", "native_home.profile.dashboard_maintenance") }
      /// Security
      public static var dashboardSecurity: String { return L10n.tr("Localizable", "native_home.profile.dashboard_security") }
      /// Auto (use system settings)
      public static var dashboardSystem: String { return L10n.tr("Localizable", "native_home.profile.dashboard_system") }
      /// Date format
      public static var dateFormat: String { return L10n.tr("Localizable", "native_home.profile.date_format") }
      /// Choose how dates are formatted.
      public static var dateFormatDescription: String { return L10n.tr("Localizable", "native_home.profile.date_format_description") }
      /// Day-Month-Year
      public static var dateFormatDmy: String { return L10n.tr("Localizable", "native_home.profile.date_format_dmy") }
      /// Month-Day-Year
      public static var dateFormatMdy: String { return L10n.tr("Localizable", "native_home.profile.date_format_mdy") }
      /// Year-Month-Day
      public static var dateFormatYmd: String { return L10n.tr("Localizable", "native_home.profile.date_format_ymd") }
      /// Delete
      public static var delete: String { return L10n.tr("Localizable", "native_home.profile.delete") }
      /// Delete all
      public static var deleteAll: String { return L10n.tr("Localizable", "native_home.profile.delete_all") }
      /// Disable
      public static var disable: String { return L10n.tr("Localizable", "native_home.profile.disable") }
      /// Edit
      public static var edit: String { return L10n.tr("Localizable", "native_home.profile.edit") }
      /// Display entity IDs in picker
      public static var entityIdPicker: String { return L10n.tr("Localizable", "native_home.profile.entity_id_picker") }
      /// Shows the full entity IDs when selecting entities from a menu list.
      public static var entityIdPickerDescription: String { return L10n.tr("Localizable", "native_home.profile.entity_id_picker_description") }
      /// First day of the week
      public static var firstWeekday: String { return L10n.tr("Localizable", "native_home.profile.first_weekday") }
      /// Choose the starting day for calendars.
      public static var firstWeekdayDescription: String { return L10n.tr("Localizable", "native_home.profile.first_weekday_description") }
      /// Auto (use language setting)
      public static var formatLanguage: String { return L10n.tr("Localizable", "native_home.profile.format_language") }
      /// Use system locale
      public static var formatSystem: String { return L10n.tr("Localizable", "native_home.profile.format_system") }
      /// General
      public static var general: String { return L10n.tr("Localizable", "native_home.profile.general") }
      /// Help translating
      public static var helpTranslating: String { return L10n.tr("Localizable", "native_home.profile.help_translating") }
      /// You are an owner.
      public static var isOwner: String { return L10n.tr("Localizable", "native_home.profile.is_owner") }
      /// Language
      public static var language: String { return L10n.tr("Localizable", "native_home.profile.language") }
      /// Localization
      public static var localization: String { return L10n.tr("Localizable", "native_home.profile.localization") }
      /// These settings are tied to your account and control how dates, times, and numbers are displayed.
      public static var localizationDetail: String { return L10n.tr("Localizable", "native_home.profile.localization_detail") }
      /// Are you sure you want to disable %@?
      public static func mfaConfirmDisable(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.mfa_confirm_disable", String(describing: p1))
      }
      /// Enable
      public static var mfaEnable: String { return L10n.tr("Localizable", "native_home.profile.mfa_enable") }
      /// Multi-factor authentication modules
      public static var mfaHeader: String { return L10n.tr("Localizable", "native_home.profile.mfa_header") }
      /// No
      public static var no: String { return L10n.tr("Localizable", "native_home.profile.no") }
      /// Number format
      public static var numberFormat: String { return L10n.tr("Localizable", "native_home.profile.number_format") }
      /// Choose how numbers are formatted.
      public static var numberFormatDescription: String { return L10n.tr("Localizable", "native_home.profile.number_format_description") }
      /// None
      public static var numberFormatNone: String { return L10n.tr("Localizable", "native_home.profile.number_format_none") }
      /// Primary color
      public static var primaryColor: String { return L10n.tr("Localizable", "native_home.profile.primary_color") }
      /// Security
      public static var security: String { return L10n.tr("Localizable", "native_home.profile.security") }
      /// Server settings
      public static var serverSettings: String { return L10n.tr("Localizable", "native_home.profile.server_settings") }
      /// Logging out of this server, or removing it, is done in the app's settings.
      public static var serverSettingsText: String { return L10n.tr("Localizable", "native_home.profile.server_settings_text") }
      /// Open the app's settings?
      public static var serverSettingsTitle: String { return L10n.tr("Localizable", "native_home.profile.server_settings_title") }
      /// Android app
      public static var sessionsAndroidApp: String { return L10n.tr("Localizable", "native_home.profile.sessions_android_app") }
      /// Are you sure you want to delete all refresh tokens? These associated devices will not have access anymore. Your current session and long-lived access tokens will not be deleted.
      public static var sessionsConfirmDeleteAll: String { return L10n.tr("Localizable", "native_home.profile.sessions_confirm_delete_all") }
      /// Delete all refresh tokens?
      public static var sessionsConfirmDeleteAllTitle: String { return L10n.tr("Localizable", "native_home.profile.sessions_confirm_delete_all_title") }
      /// The refresh token for '%@' will be permanently deleted. This associated device will not have access anymore.
      public static func sessionsConfirmDeleteText(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.sessions_confirm_delete_text", String(describing: p1))
      }
      /// Delete refresh token?
      public static var sessionsConfirmDeleteTitle: String { return L10n.tr("Localizable", "native_home.profile.sessions_confirm_delete_title") }
      /// The refresh token for '%@' will never expire. Disabling token expiration can reduce security. Only disable token expiration on devices that are infrequently used (+90 days between use).
      public static func sessionsConfirmDisableExpirationText(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.sessions_confirm_disable_expiration_text", String(describing: p1))
      }
      /// Disable token expiration?
      public static var sessionsConfirmDisableExpirationTitle: String { return L10n.tr("Localizable", "native_home.profile.sessions_confirm_disable_expiration_title") }
      /// Created %@
      public static func sessionsCreated(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.sessions_created", String(describing: p1))
      }
      /// Your current session
      public static var sessionsCurrent: String { return L10n.tr("Localizable", "native_home.profile.sessions_current") }
      /// Delete all tokens
      public static var sessionsDeleteAll: String { return L10n.tr("Localizable", "native_home.profile.sessions_delete_all") }
      /// Failed to delete the refresh token.
      public static var sessionsDeleteFailed: String { return L10n.tr("Localizable", "native_home.profile.sessions_delete_failed") }
      /// Each refresh token represents a login session. Refresh tokens will be automatically deleted when you log out. Unused refresh tokens will be automatically deleted after 90 days. The following refresh tokens are currently active for your account.
      public static var sessionsDescription: String { return L10n.tr("Localizable", "native_home.profile.sessions_description") }
      /// Disable token expiration
      public static var sessionsDisableExpiration: String { return L10n.tr("Localizable", "native_home.profile.sessions_disable_expiration") }
      /// Failed to disable refresh token expiration
      public static var sessionsDisableExpirationFailed: String { return L10n.tr("Localizable", "native_home.profile.sessions_disable_expiration_failed") }
      /// Enable token expiration
      public static var sessionsEnableExpiration: String { return L10n.tr("Localizable", "native_home.profile.sessions_enable_expiration") }
      /// Failed to enable refresh token expiration
      public static var sessionsEnableExpirationFailed: String { return L10n.tr("Localizable", "native_home.profile.sessions_enable_expiration_failed") }
      /// Expires %@
      public static func sessionsExpires(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.sessions_expires", String(describing: p1))
      }
      /// Refresh tokens
      public static var sessionsHeader: String { return L10n.tr("Localizable", "native_home.profile.sessions_header") }
      /// iOS app
      public static var sessionsIosApp: String { return L10n.tr("Localizable", "native_home.profile.sessions_ios_app") }
      /// Last used %@ from %@
      public static func sessionsLastUsed(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.sessions_last_used", String(describing: p1), String(describing: p2))
      }
      /// Never expires
      public static var sessionsNeverExpires: String { return L10n.tr("Localizable", "native_home.profile.sessions_never_expires") }
      /// Has never been used
      public static var sessionsNotUsed: String { return L10n.tr("Localizable", "native_home.profile.sessions_not_used") }
      /// Theme
      public static var theme: String { return L10n.tr("Localizable", "native_home.profile.theme") }
      /// Auto
      public static var themeAuto: String { return L10n.tr("Localizable", "native_home.profile.theme_auto") }
      /// Dark
      public static var themeDark: String { return L10n.tr("Localizable", "native_home.profile.theme_dark") }
      /// Learn about themes
      public static var themeLearnMore: String { return L10n.tr("Localizable", "native_home.profile.theme_learn_more") }
      /// Light
      public static var themeLight: String { return L10n.tr("Localizable", "native_home.profile.theme_light") }
      /// Theme mode
      public static var themeMode: String { return L10n.tr("Localizable", "native_home.profile.theme_mode") }
      /// No themes available.
      public static var themeNoThemes: String { return L10n.tr("Localizable", "native_home.profile.theme_no_themes") }
      /// Reset
      public static var themeReset: String { return L10n.tr("Localizable", "native_home.profile.theme_reset") }
      /// Unable to save theme settings to your user profile.
      public static var themeSaveFailed: String { return L10n.tr("Localizable", "native_home.profile.theme_save_failed") }
      /// Use default theme
      public static var themeUseDefault: String { return L10n.tr("Localizable", "native_home.profile.theme_use_default") }
      /// Time format
      public static var timeFormat: String { return L10n.tr("Localizable", "native_home.profile.time_format") }
      /// 12 hours (AM/PM)
      public static var timeFormat12: String { return L10n.tr("Localizable", "native_home.profile.time_format_12") }
      /// 24 hours
      public static var timeFormat24: String { return L10n.tr("Localizable", "native_home.profile.time_format_24") }
      /// Choose how times are formatted.
      public static var timeFormatDescription: String { return L10n.tr("Localizable", "native_home.profile.time_format_description") }
      /// Time zone
      public static var timeZone: String { return L10n.tr("Localizable", "native_home.profile.time_zone") }
      /// Choose the time zone to use for displaying times.
      public static var timeZoneDescription: String { return L10n.tr("Localizable", "native_home.profile.time_zone_description") }
      /// Use your local time zone (%@)
      public static func timeZoneLocal(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.time_zone_local", String(describing: p1))
      }
      /// Use server time zone (%@)
      public static func timeZoneServer(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.profile.time_zone_server", String(describing: p1))
      }
      /// User preferences
      public static var userPreferences: String { return L10n.tr("Localizable", "native_home.profile.user_preferences") }
      /// The following settings are tied to your account and will persist across all sessions and devices.
      public static var userPreferencesDetail: String { return L10n.tr("Localizable", "native_home.profile.user_preferences_detail") }
      /// Yes
      public static var yes: String { return L10n.tr("Localizable", "native_home.profile.yes") }
    }
    public enum RecoveryMode {
      /// Home Assistant ran into trouble while loading your configuration and is now running in recovery mode. Take a look at the error log to see what went wrong.
      public static var description: String { return L10n.tr("Localizable", "native_home.recovery_mode.description") }
      /// Recovery mode activated
      public static var header: String { return L10n.tr("Localizable", "native_home.recovery_mode.header") }
    }
    public enum Repairs {
      /// This stops working in version %@. Please address before upgrading.
      public static func breaksInVersion(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.repairs.breaks_in_version", String(describing: p1))
      }
      /// %@ by %@
      public static func createdAtBy(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "native_home.repairs.created_at_by", String(describing: p1), String(describing: p2))
      }
      /// Critical
      public static var critical: String { return L10n.tr("Localizable", "native_home.repairs.critical") }
      /// Error
      public static var error: String { return L10n.tr("Localizable", "native_home.repairs.error") }
      /// The repairs could not be loaded.
      public static var failed: String { return L10n.tr("Localizable", "native_home.repairs.failed") }
      /// Ignore
      public static var ignore: String { return L10n.tr("Localizable", "native_home.repairs.ignore") }
      /// This issue was ignored in version %@.
      public static func ignoredInVersion(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.repairs.ignored_in_version", String(describing: p1))
      }
      /// Ignored in version %@
      public static func ignoredInVersionShort(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.repairs.ignored_in_version_short", String(describing: p1))
      }
      /// Learn more
      public static var learnMore: String { return L10n.tr("Localizable", "native_home.repairs.learn_more") }
      /// There are currently no repairs pending
      public static var noRepairs: String { return L10n.tr("Localizable", "native_home.repairs.no_repairs") }
      /// No issues
      public static var `none`: String { return L10n.tr("Localizable", "native_home.repairs.none") }
      /// Repair
      public static var repair: String { return L10n.tr("Localizable", "native_home.repairs.repair") }
      /// Reported by %@
      public static func reportedBy(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.repairs.reported_by", String(describing: p1))
      }
      /// Show ignored repairs
      public static var showIgnored: String { return L10n.tr("Localizable", "native_home.repairs.show_ignored") }
      /// Repairs
      public static var title: String { return L10n.tr("Localizable", "native_home.repairs.title") }
      /// Unignore
      public static var unignore: String { return L10n.tr("Localizable", "native_home.repairs.unignore") }
      public enum Count {
        /// %li issue
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.repairs.count.one", p1)
        }
        /// %li issues
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.repairs.count.other", p1)
        }
      }
    }
    public enum Search {
      /// Search entities, devices, areas and pages
      public static var prompt: String { return L10n.tr("Localizable", "native_home.search.prompt") }
      /// Search
      public static var title: String { return L10n.tr("Localizable", "native_home.search.title") }
      public enum Scope {
        /// All
        public static var all: String { return L10n.tr("Localizable", "native_home.search.scope.all") }
        /// Areas
        public static var areas: String { return L10n.tr("Localizable", "native_home.search.scope.areas") }
        /// Devices
        public static var devices: String { return L10n.tr("Localizable", "native_home.search.scope.devices") }
        /// Entities
        public static var entities: String { return L10n.tr("Localizable", "native_home.search.scope.entities") }
        /// Pages
        public static var pages: String { return L10n.tr("Localizable", "native_home.search.scope.pages") }
      }
      public enum Section {
        /// Areas
        public static var areas: String { return L10n.tr("Localizable", "native_home.search.section.areas") }
        /// Devices
        public static var devices: String { return L10n.tr("Localizable", "native_home.search.section.devices") }
        /// Entities
        public static var entities: String { return L10n.tr("Localizable", "native_home.search.section.entities") }
        /// Pages
        public static var pages: String { return L10n.tr("Localizable", "native_home.search.section.pages") }
        /// Settings
        public static var settings: String { return L10n.tr("Localizable", "native_home.search.section.settings") }
      }
    }
    public enum Security {
      /// Active alerts
      public static var activeAlerts: String { return L10n.tr("Localizable", "native_home.security.active_alerts") }
      /// Activity
      public static var activity: String { return L10n.tr("Localizable", "native_home.security.activity") }
    }
    public enum Sensor {
      /// Humidity
      public static var humidity: String { return L10n.tr("Localizable", "native_home.sensor.humidity") }
      /// Temperature
      public static var temperature: String { return L10n.tr("Localizable", "native_home.sensor.temperature") }
    }
    public enum Settings {
      public enum Companion {
        /// Sensors, widgets, notifications and more
        public static var description: String { return L10n.tr("Localizable", "native_home.settings.companion.description") }
        /// Companion app
        public static var title: String { return L10n.tr("Localizable", "native_home.settings.companion.title") }
      }
      public enum HomeAssistant {
        /// Home Assistant
        public static var header: String { return L10n.tr("Localizable", "native_home.settings.home_assistant.header") }
      }
      public enum Page {
        public enum About {
          /// Version information, credit, and more
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.about.description") }
          /// About
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.about.title") }
        }
        public enum Apps {
          /// Run extra applications next to Home Assistant
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.apps.description") }
          /// Apps
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.apps.title") }
        }
        public enum Areas {
          /// Manage locations in and around your house
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.areas.description") }
          /// Areas, labels & zones
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.areas.title") }
        }
        public enum Automations {
          /// Automations, scenes, scripts, and blueprints
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.automations.description") }
          /// Automations & scenes
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.automations.title") }
        }
        public enum Cloud {
          /// Access your system away from home. Control your home with Google Home and Alexa.
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.cloud.description") }
          /// Home Assistant Link
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.cloud.title") }
        }
        public enum Connectivity {
          /// Communication protocols and radios for your devices
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.connectivity.description") }
          /// Connectivity
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.connectivity.title") }
        }
        public enum Dashboards {
          /// Organize how you interact with your home
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.dashboards.description") }
          /// Dashboards
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.dashboards.title") }
        }
        public enum Devices {
          /// Integrations, devices, entities, and helpers
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.devices.description") }
          /// Devices & services
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.devices.title") }
        }
        public enum Marketplace {
          /// Install community integrations, dashboard content, themes, and templates
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.marketplace.description") }
          /// Marketplace
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.marketplace.title") }
        }
        public enum People {
          /// Manage who can access your home
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.people.description") }
          /// People
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.people.title") }
        }
        public enum System {
          /// Create backups, check logs, or reboot your system
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.system.description") }
          /// System
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.system.title") }
        }
        public enum Tools {
          /// Inspect and debug your system
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.tools.description") }
          /// Tools
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.tools.title") }
        }
        public enum VoiceAssistants {
          /// Manage your voice assistants
          public static var description: String { return L10n.tr("Localizable", "native_home.settings.page.voice_assistants.description") }
          /// Voice assistants
          public static var title: String { return L10n.tr("Localizable", "native_home.settings.page.voice_assistants.title") }
        }
      }
    }
    public enum Starting {
      /// Home Assistant is starting, please wait…
      public static var message: String { return L10n.tr("Localizable", "native_home.starting.message") }
    }
    public enum Status {
      public enum Alerts {
        public enum CountActive {
          /// %li active alert
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.alerts.count_active.one", p1)
          }
          /// %li active alerts
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.alerts.count_active.other", p1)
          }
        }
      }
      public enum Lights {
        /// All off
        public static var allOff: String { return L10n.tr("Localizable", "native_home.status.lights.all_off") }
        /// %li on
        public static func countOn(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.status.lights.count_on", p1)
        }
      }
      public enum Maintenance {
        /// All good
        public static var allGood: String { return L10n.tr("Localizable", "native_home.status.maintenance.all_good") }
        public enum LowBattery {
          /// %li low battery
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.maintenance.low_battery.one", p1)
          }
          /// %li low batteries
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.maintenance.low_battery.other", p1)
          }
        }
        public enum Problem {
          /// %li problem
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.maintenance.problem.one", p1)
          }
          /// %li problems
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.maintenance.problem.other", p1)
          }
        }
        public enum Unavailable {
          /// %li unavailable device
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.maintenance.unavailable.one", p1)
          }
          /// %li unavailable devices
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.maintenance.unavailable.other", p1)
          }
        }
      }
      public enum Media {
        /// %li playing
        public static func countPlaying(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.status.media.count_playing", p1)
        }
        /// No media playing
        public static var nonePlaying: String { return L10n.tr("Localizable", "native_home.status.media.none_playing") }
      }
      public enum Persons {
        /// No one home
        public static var nobodyHome: String { return L10n.tr("Localizable", "native_home.status.persons.nobody_home") }
        public enum CountHome {
          /// %li person home
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.persons.count_home.one", p1)
          }
          /// %li people home
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.persons.count_home.other", p1)
          }
        }
      }
      public enum Security {
        /// All secure
        public static var allSecure: String { return L10n.tr("Localizable", "native_home.status.security.all_secure") }
        /// %li disarmed
        public static func countDisarmed(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.status.security.count_disarmed", p1)
        }
        /// %li unlocked
        public static func countUnlocked(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.status.security.count_unlocked", p1)
        }
        public enum CountWarnings {
          /// %li warning
          public static func one(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.security.count_warnings.one", p1)
          }
          /// %li warnings
          public static func other(_ p1: Int) -> String {
            return L10n.tr("Localizable", "native_home.status.security.count_warnings.other", p1)
          }
        }
      }
    }
    public enum Summary {
      /// Alerts
      public static var alerts: String { return L10n.tr("Localizable", "native_home.summary.alerts") }
      /// Climate
      public static var climate: String { return L10n.tr("Localizable", "native_home.summary.climate") }
      /// Today's energy
      public static var energy: String { return L10n.tr("Localizable", "native_home.summary.energy") }
      /// Lights
      public static var lights: String { return L10n.tr("Localizable", "native_home.summary.lights") }
      /// Maintenance
      public static var maintenance: String { return L10n.tr("Localizable", "native_home.summary.maintenance") }
      /// Media players
      public static var mediaPlayers: String { return L10n.tr("Localizable", "native_home.summary.media_players") }
      /// Other media players
      public static var otherMediaPlayers: String { return L10n.tr("Localizable", "native_home.summary.other_media_players") }
      /// Presence
      public static var persons: String { return L10n.tr("Localizable", "native_home.summary.persons") }
      /// Security
      public static var security: String { return L10n.tr("Localizable", "native_home.summary.security") }
      /// Weather
      public static var weather: String { return L10n.tr("Localizable", "native_home.summary.weather") }
    }
    public enum System {
      /// Bug reports
      public static var aboutBug: String { return L10n.tr("Localizable", "native_home.system.about_bug") }
      /// Changelog
      public static var aboutChangeLog: String { return L10n.tr("Localizable", "native_home.system.about_change_log") }
      /// Companion app
      public static var aboutCompanionApp: String { return L10n.tr("Localizable", "native_home.system.about_companion_app") }
      /// Developed by a bunch of awesome people.
      public static var aboutDevelopedBy: String { return L10n.tr("Localizable", "native_home.system.about_developed_by") }
      /// Feature requests
      public static var aboutFeature: String { return L10n.tr("Localizable", "native_home.system.about_feature") }
      /// Frontend
      public static var aboutFrontend: String { return L10n.tr("Localizable", "native_home.system.about_frontend") }
      /// Help
      public static var aboutHelp: String { return L10n.tr("Localizable", "native_home.system.about_help") }
      /// Installation method
      public static var aboutInstallationMethod: String { return L10n.tr("Localizable", "native_home.system.about_installation_method") }
      /// Published under the Apache 2.0 license
      public static var aboutLicense: String { return L10n.tr("Localizable", "native_home.system.about_license") }
      /// License
      public static var aboutLicenseLink: String { return L10n.tr("Localizable", "native_home.system.about_license_link") }
      /// Merchandise
      public static var aboutMerch: String { return L10n.tr("Localizable", "native_home.system.about_merch") }
      /// Proud part of
      public static var aboutProudPartOf: String { return L10n.tr("Localizable", "native_home.system.about_proud_part_of") }
      /// Thanks to
      public static var aboutThanks: String { return L10n.tr("Localizable", "native_home.system.about_thanks") }
      /// About
      public static var aboutTitle: String { return L10n.tr("Localizable", "native_home.system.about_title") }
      /// This action accepts a target, for example: `entity_id: light.bed_light`
      public static var actionsAcceptsTarget: String { return L10n.tr("Localizable", "native_home.system.actions_accepts_target") }
      /// Action
      public static var actionsAction: String { return L10n.tr("Localizable", "native_home.system.actions_action") }
      /// Action data (YAML, optional)
      public static var actionsData: String { return L10n.tr("Localizable", "native_home.system.actions_data") }
      /// The actions tool allows you to perform any action available in Home Assistant.
      public static var actionsDescription: String { return L10n.tr("Localizable", "native_home.system.actions_description") }
      /// Action YAML contains syntax errors, please fix the syntax
      public static var actionsInvalidYaml: String { return L10n.tr("Localizable", "native_home.system.actions_invalid_yaml") }
      /// Perform action
      public static var actionsPerform: String { return L10n.tr("Localizable", "native_home.system.actions_perform") }
      /// Response
      public static var actionsResponse: String { return L10n.tr("Localizable", "native_home.system.actions_response") }
      /// Configure AI suggestions, task preferences, and the Model Context Protocol server
      public static var aiDescription: String { return L10n.tr("Localizable", "native_home.system.ai_description") }
      /// AI
      public static var aiTitle: String { return L10n.tr("Localizable", "native_home.system.ai_title") }
      /// Basic analytics
      public static var analyticsBase: String { return L10n.tr("Localizable", "native_home.system.analytics_base") }
      /// This includes information about your system
      public static var analyticsBaseDescription: String { return L10n.tr("Localizable", "native_home.system.analytics_base_description") }
      /// Learn how to share data to improve Home Assistant
      public static var analyticsDescription: String { return L10n.tr("Localizable", "native_home.system.analytics_description") }
      /// Diagnostics
      public static var analyticsDiagnostics: String { return L10n.tr("Localizable", "native_home.system.analytics_diagnostics") }
      /// Share crash reports when unexpected errors occur
      public static var analyticsDiagnosticsDescription: String { return L10n.tr("Localizable", "native_home.system.analytics_diagnostics_description") }
      /// Home Assistant
      public static var analyticsHeader: String { return L10n.tr("Localizable", "native_home.system.analytics_header") }
      /// Share anonymized information from your installation to help make Home Assistant better and help us convince manufacturers to add local control and privacy-focused features.
      public static var analyticsIntro: String { return L10n.tr("Localizable", "native_home.system.analytics_intro") }
      /// Learn how we process your data
      public static var analyticsLearnMore: String { return L10n.tr("Localizable", "native_home.system.analytics_learn_more") }
      /// You need to enable basic analytics for this option to be available
      public static var analyticsNeedBase: String { return L10n.tr("Localizable", "native_home.system.analytics_need_base") }
      /// Statistical data
      public static var analyticsStatistics: String { return L10n.tr("Localizable", "native_home.system.analytics_statistics") }
      /// Counts containing total number of datapoints
      public static var analyticsStatisticsDescription: String { return L10n.tr("Localizable", "native_home.system.analytics_statistics_description") }
      /// Analytics
      public static var analyticsTitle: String { return L10n.tr("Localizable", "native_home.system.analytics_title") }
      /// Usage
      public static var analyticsUsage: String { return L10n.tr("Localizable", "native_home.system.analytics_usage") }
      /// Details of what you use with Home Assistant
      public static var analyticsUsageDescription: String { return L10n.tr("Localizable", "native_home.system.analytics_usage_description") }
      /// Enter sentences and see how they will be parsed by Home Assistant. Each line will be processed as an individual sentence. Intents will not be executed on your instance.
      public static var assistDescription: String { return L10n.tr("Localizable", "native_home.system.assist_description") }
      /// Intent
      public static var assistIntent: String { return L10n.tr("Localizable", "native_home.system.assist_intent") }
      /// No intent matched
      public static var assistNoMatch: String { return L10n.tr("Localizable", "native_home.system.assist_no_match") }
      /// Parse sentences
      public static var assistParse: String { return L10n.tr("Localizable", "native_home.system.assist_parse") }
      /// Sentences
      public static var assistSentences: String { return L10n.tr("Localizable", "native_home.system.assist_sentences") }
      /// Sentences parser
      public static var assistTitle: String { return L10n.tr("Localizable", "native_home.system.assist_title") }
      /// Apps
      public static var backupApps: String { return L10n.tr("Localizable", "native_home.system.backup_apps") }
      /// Automatic backup
      public static var backupAutomatic: String { return L10n.tr("Localizable", "native_home.system.backup_automatic") }
      /// Create a backup with the data and locations you have configured.
      public static var backupAutomaticDescription: String { return L10n.tr("Localizable", "native_home.system.backup_automatic_description") }
      /// Created
      public static var backupCreated: String { return L10n.tr("Localizable", "native_home.system.backup_created") }
      /// Backup
      public static var backupDetailsTitle: String { return L10n.tr("Localizable", "native_home.system.backup_details_title") }
      /// Encrypted
      public static var backupEncrypted: String { return L10n.tr("Localizable", "native_home.system.backup_encrypted") }
      /// Backup failed
      public static var backupFailed: String { return L10n.tr("Localizable", "native_home.system.backup_failed") }
      /// The last automatic backup triggered %@ wasn't successful.
      public static func backupFailedDescription(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.backup_failed_description", String(describing: p1))
      }
      /// Last automatic backup failed
      public static var backupFailedHeading: String { return L10n.tr("Localizable", "native_home.system.backup_failed_heading") }
      /// Local apps folder
      public static var backupLocalApps: String { return L10n.tr("Localizable", "native_home.system.backup_local_apps") }
      /// Locations
      public static var backupLocations: String { return L10n.tr("Localizable", "native_home.system.backup_locations") }
      /// Manual backup
      public static var backupManual: String { return L10n.tr("Localizable", "native_home.system.backup_manual") }
      /// Media
      public static var backupMedia: String { return L10n.tr("Localizable", "native_home.system.backup_media") }
      /// My backups
      public static var backupMyBackups: String { return L10n.tr("Localizable", "native_home.system.backup_my_backups") }
      /// Next automatic backup %1$@ at %2$@
      public static func backupNextAutomatic(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.backup_next_automatic", String(describing: p1), String(describing: p2))
      }
      /// No automatic backups scheduled
      public static var backupNoAutomatic: String { return L10n.tr("Localizable", "native_home.system.backup_no_automatic") }
      /// You have no automatic backups yet.
      public static var backupNoBackupDescription: String { return L10n.tr("Localizable", "native_home.system.backup_no_backup_description") }
      /// No automatic backup available
      public static var backupNoBackupHeading: String { return L10n.tr("Localizable", "native_home.system.backup_no_backup_heading") }
      /// Backup now
      public static var backupNow: String { return L10n.tr("Localizable", "native_home.system.backup_now") }
      /// Settings
      public static var backupSettings: String { return L10n.tr("Localizable", "native_home.system.backup_settings") }
      /// Settings and history
      public static var backupSettingsAndHistory: String { return L10n.tr("Localizable", "native_home.system.backup_settings_and_history") }
      /// Share folder
      public static var backupShareFolder: String { return L10n.tr("Localizable", "native_home.system.backup_share_folder") }
      /// Size
      public static var backupSize: String { return L10n.tr("Localizable", "native_home.system.backup_size") }
      /// SSL certificates
      public static var backupSsl: String { return L10n.tr("Localizable", "native_home.system.backup_ssl") }
      /// Backed up
      public static var backupSuccessHeading: String { return L10n.tr("Localizable", "native_home.system.backup_success_heading") }
      /// This system
      public static var backupThisSystem: String { return L10n.tr("Localizable", "native_home.system.backup_this_system") }
      /// today
      public static var backupToday: String { return L10n.tr("Localizable", "native_home.system.backup_today") }
      /// tomorrow
      public static var backupTomorrow: String { return L10n.tr("Localizable", "native_home.system.backup_tomorrow") }
      /// Type
      public static var backupType: String { return L10n.tr("Localizable", "native_home.system.backup_type") }
      /// Automatic
      public static var backupTypeAutomatic: String { return L10n.tr("Localizable", "native_home.system.backup_type_automatic") }
      /// Manual
      public static var backupTypeManual: String { return L10n.tr("Localizable", "native_home.system.backup_type_manual") }
      /// Unencrypted
      public static var backupUnencrypted: String { return L10n.tr("Localizable", "native_home.system.backup_unencrypted") }
      /// Last backup %@
      public static func backupsDescription(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.backups_description", String(describing: p1))
      }
      /// Manage backups and restore Home Assistant to a previous state
      public static var backupsDescriptionNoBackup: String { return L10n.tr("Localizable", "native_home.system.backups_description_no_backup") }
      /// Backups
      public static var backupsTitle: String { return L10n.tr("Localizable", "native_home.system.backups_title") }
      /// Copied to clipboard
      public static var copied: String { return L10n.tr("Localizable", "native_home.system.copied") }
      /// Add dashboard
      public static var dashboardsAdd: String { return L10n.tr("Localizable", "native_home.system.dashboards_add") }
      /// Admin-only
      public static var dashboardsAdminOnly: String { return L10n.tr("Localizable", "native_home.system.dashboards_admin_only") }
      /// Built-in
      public static var dashboardsBuiltIn: String { return L10n.tr("Localizable", "native_home.system.dashboards_built_in") }
      /// In sidebar
      public static var dashboardsInSidebar: String { return L10n.tr("Localizable", "native_home.system.dashboards_in_sidebar") }
      /// Dashboards
      public static var dashboardsTitle: String { return L10n.tr("Localizable", "native_home.system.dashboards_title") }
      /// User created
      public static var dashboardsUserCreated: String { return L10n.tr("Localizable", "native_home.system.dashboards_user_created") }
      /// YAML
      public static var dashboardsYaml: String { return L10n.tr("Localizable", "native_home.system.dashboards_yaml") }
      /// Analyzing the database, this can take a while on a large database...
      public static var databaseAnalyzing: String { return L10n.tr("Localizable", "native_home.system.database_analyzing") }
      /// as of %@
      public static func databaseAsOf(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.database_as_of", String(describing: p1))
      }
      /// Calculate
      public static var databaseCalculate: String { return L10n.tr("Localizable", "native_home.system.database_calculate") }
      /// See which tables, entities and statistics use the most space in the database.
      public static var databaseDescription: String { return L10n.tr("Localizable", "native_home.system.database_description") }
      /// Recalculate
      public static var databaseRecalculate: String { return L10n.tr("Localizable", "native_home.system.database_recalculate") }
      /// Size
      public static var databaseSize: String { return L10n.tr("Localizable", "native_home.system.database_size") }
      /// Database
      public static var databaseTitle: String { return L10n.tr("Localizable", "native_home.system.database_title") }
      /// Without a known entity or statistic
      public static var databaseUnknown: String { return L10n.tr("Localizable", "native_home.system.database_unknown") }
      /// Unused space
      public static var databaseUnusedSpace: String { return L10n.tr("Localizable", "native_home.system.database_unused_space") }
      /// plus %@ write-ahead log
      public static func databaseWal(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.database_wal", String(describing: p1))
      }
      /// Home battery storage
      public static var energyBattery: String { return L10n.tr("Localizable", "native_home.system.energy_battery") }
      /// Individual electrical devices
      public static var energyDevices: String { return L10n.tr("Localizable", "native_home.system.energy_devices") }
      /// Energy imported from grid
      public static var energyFromGrid: String { return L10n.tr("Localizable", "native_home.system.energy_from_grid") }
      /// Gas consumption
      public static var energyGas: String { return L10n.tr("Localizable", "native_home.system.energy_gas") }
      /// Let Home Assistant monitor your gas usage.
      public static var energyGasDescription: String { return L10n.tr("Localizable", "native_home.system.energy_gas_description") }
      /// Individual gas devices
      public static var energyGasDevices: String { return L10n.tr("Localizable", "native_home.system.energy_gas_devices") }
      /// Electricity grid
      public static var energyGrid: String { return L10n.tr("Localizable", "native_home.system.energy_grid") }
      /// Energy charged into the battery
      public static var energyIntoBattery: String { return L10n.tr("Localizable", "native_home.system.energy_into_battery") }
      /// After setting up a new device, it can take up to 2 hours for new data to arrive in your energy dashboard.
      public static var energyNewDeviceInfo: String { return L10n.tr("Localizable", "native_home.system.energy_new_device_info") }
      /// Energy discharged from the battery
      public static var energyOutOfBattery: String { return L10n.tr("Localizable", "native_home.system.energy_out_of_battery") }
      /// Solar panels
      public static var energySolar: String { return L10n.tr("Localizable", "native_home.system.energy_solar") }
      /// Let Home Assistant monitor your solar panels and give you insight on their performance.
      public static var energySolarDescription: String { return L10n.tr("Localizable", "native_home.system.energy_solar_description") }
      /// Energy
      public static var energyTitle: String { return L10n.tr("Localizable", "native_home.system.energy_title") }
      /// Energy exported to grid
      public static var energyToGrid: String { return L10n.tr("Localizable", "native_home.system.energy_to_grid") }
      /// Water consumption
      public static var energyWater: String { return L10n.tr("Localizable", "native_home.system.energy_water") }
      /// Let Home Assistant monitor your water usage.
      public static var energyWaterDescription: String { return L10n.tr("Localizable", "native_home.system.energy_water_description") }
      /// Individual water devices
      public static var energyWaterDevices: String { return L10n.tr("Localizable", "native_home.system.energy_water_devices") }
      /// Manage the format of newly created entity IDs
      public static var entityIdFormatDescription: String { return L10n.tr("Localizable", "native_home.system.entity_id_format_description") }
      /// Entity ID format
      public static var entityIdFormatTitle: String { return L10n.tr("Localizable", "native_home.system.entity_id_format_title") }
      /// Clear events
      public static var eventsClear: String { return L10n.tr("Localizable", "native_home.system.events_clear") }
      /// Event data (YAML, optional)
      public static var eventsData: String { return L10n.tr("Localizable", "native_home.system.events_data") }
      /// Fire an event on the event bus.
      public static var eventsDescription: String { return L10n.tr("Localizable", "native_home.system.events_description") }
      /// Event %1$@ fired at %2$@
      public static func eventsEventFired(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.events_event_fired", String(describing: p1), String(describing: p2))
      }
      /// Fire event
      public static var eventsFire: String { return L10n.tr("Localizable", "native_home.system.events_fire") }
      /// Event %@ successfully fired!
      public static func eventsFired(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.events_fired", String(describing: p1))
      }
      /// Listen to events
      public static var eventsListen: String { return L10n.tr("Localizable", "native_home.system.events_listen") }
      /// Start listening
      public static var eventsStartListening: String { return L10n.tr("Localizable", "native_home.system.events_start_listening") }
      /// Stop listening
      public static var eventsStopListening: String { return L10n.tr("Localizable", "native_home.system.events_stop_listening") }
      /// Subscribe to an event type above to see events here.
      public static var eventsSubscribePrompt: String { return L10n.tr("Localizable", "native_home.system.events_subscribe_prompt") }
      /// Event to subscribe to
      public static var eventsSubscribeTo: String { return L10n.tr("Localizable", "native_home.system.events_subscribe_to") }
      /// Event type
      public static var eventsType: String { return L10n.tr("Localizable", "native_home.system.events_type") }
      /// Could not load this page.
      public static var failedToLoad: String { return L10n.tr("Localizable", "native_home.system.failed_to_load") }
      /// Country
      public static var generalCountry: String { return L10n.tr("Localizable", "native_home.system.general_country") }
      /// Currency
      public static var generalCurrency: String { return L10n.tr("Localizable", "native_home.system.general_currency") }
      /// Name, location, and regional settings
      public static var generalDescription: String { return L10n.tr("Localizable", "native_home.system.general_description") }
      /// Location can be changed in zone settings
      public static var generalEditLocationDescription: String { return L10n.tr("Localizable", "native_home.system.general_edit_location_description") }
      /// You cannot change these settings in the UI, as you have config stored in 'configuration.yaml' under the 'homeassistant' key.
      public static var generalEditRequiresStorage: String { return L10n.tr("Localizable", "native_home.system.general_edit_requires_storage") }
      /// Elevation above sea level
      public static var generalElevation: String { return L10n.tr("Localizable", "native_home.system.general_elevation") }
      /// meters
      public static var generalElevationMeters: String { return L10n.tr("Localizable", "native_home.system.general_elevation_meters") }
      /// Home name
      public static var generalHomeName: String { return L10n.tr("Localizable", "native_home.system.general_home_name") }
      /// Language
      public static var generalLanguage: String { return L10n.tr("Localizable", "native_home.system.general_language") }
      /// Latitude
      public static var generalLatitude: String { return L10n.tr("Localizable", "native_home.system.general_latitude") }
      /// Location
      public static var generalLocation: String { return L10n.tr("Localizable", "native_home.system.general_location") }
      /// Longitude
      public static var generalLongitude: String { return L10n.tr("Localizable", "native_home.system.general_longitude") }
      /// Celsius, kilograms
      public static var generalMetricExample: String { return L10n.tr("Localizable", "native_home.system.general_metric_example") }
      /// Name
      public static var generalName: String { return L10n.tr("Localizable", "native_home.system.general_name") }
      /// Region
      public static var generalRegion: String { return L10n.tr("Localizable", "native_home.system.general_region") }
      /// Save
      public static var generalSave: String { return L10n.tr("Localizable", "native_home.system.general_save") }
      /// Time zone
      public static var generalTimeZone: String { return L10n.tr("Localizable", "native_home.system.general_time_zone") }
      /// Home information
      public static var generalTitle: String { return L10n.tr("Localizable", "native_home.system.general_title") }
      /// Unit system
      public static var generalUnitSystem: String { return L10n.tr("Localizable", "native_home.system.general_unit_system") }
      /// Metric
      public static var generalUnitSystemMetric: String { return L10n.tr("Localizable", "native_home.system.general_unit_system_metric") }
      /// US customary
      public static var generalUnitSystemUsCustomary: String { return L10n.tr("Localizable", "native_home.system.general_unit_system_us_customary") }
      /// Fahrenheit, pounds
      public static var generalUsCustomaryExample: String { return L10n.tr("Localizable", "native_home.system.general_us_customary_example") }
      /// Attributes
      public static var hardwareAttributes: String { return L10n.tr("Localizable", "native_home.system.hardware_attributes") }
      /// Configure your hub and connected hardware
      public static var hardwareDescription: String { return L10n.tr("Localizable", "native_home.system.hardware_description") }
      /// Device path
      public static var hardwareDevicePath: String { return L10n.tr("Localizable", "native_home.system.hardware_device_path") }
      /// Documentation
      public static var hardwareDocumentation: String { return L10n.tr("Localizable", "native_home.system.hardware_documentation") }
      /// Find extra information about your device
      public static var hardwareDocumentationDescription: String { return L10n.tr("Localizable", "native_home.system.hardware_documentation_description") }
      /// Generic hardware
      public static var hardwareGeneric: String { return L10n.tr("Localizable", "native_home.system.hardware_generic") }
      /// ID
      public static var hardwareId: String { return L10n.tr("Localizable", "native_home.system.hardware_id") }
      /// Name
      public static var hardwareName: String { return L10n.tr("Localizable", "native_home.system.hardware_name") }
      /// Search hardware
      public static var hardwareSearch: String { return L10n.tr("Localizable", "native_home.system.hardware_search") }
      /// Subsystem
      public static var hardwareSubsystem: String { return L10n.tr("Localizable", "native_home.system.hardware_subsystem") }
      /// System hardware
      public static var hardwareSystemHardware: String { return L10n.tr("Localizable", "native_home.system.hardware_system_hardware") }
      /// Hardware
      public static var hardwareTitle: String { return L10n.tr("Localizable", "native_home.system.hardware_title") }
      /// Preview new features
      public static var labsDescription: String { return L10n.tr("Localizable", "native_home.system.labs_description") }
      /// Labs
      public static var labsTitle: String { return L10n.tr("Localizable", "native_home.system.labs_title") }
      /// Loading
      public static var loading: String { return L10n.tr("Localizable", "native_home.system.loading") }
      /// Clear
      public static var logsClear: String { return L10n.tr("Localizable", "native_home.system.logs_clear") }
      /// Copy log entry
      public static var logsCopy: String { return L10n.tr("Localizable", "native_home.system.logs_copy") }
      /// custom integration
      public static var logsCustomIntegration: String { return L10n.tr("Localizable", "native_home.system.logs_custom_integration") }
      /// View and search logs to diagnose issues
      public static var logsDescription: String { return L10n.tr("Localizable", "native_home.system.logs_description") }
      /// Log details (%@)
      public static func logsDetails(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.logs_details", String(describing: p1))
      }
      /// This log entry is from a custom integration.
      public static var logsErrorFromCustomIntegration: String { return L10n.tr("Localizable", "native_home.system.logs_error_from_custom_integration") }
      /// First occurred
      public static var logsFirstOccurred: String { return L10n.tr("Localizable", "native_home.system.logs_first_occurred") }
      /// Integration
      public static var logsIntegration: String { return L10n.tr("Localizable", "native_home.system.logs_integration") }
      /// Last logged
      public static var logsLastLogged: String { return L10n.tr("Localizable", "native_home.system.logs_last_logged") }
      /// CRITICAL
      public static var logsLevelCritical: String { return L10n.tr("Localizable", "native_home.system.logs_level_critical") }
      /// DEBUG
      public static var logsLevelDebug: String { return L10n.tr("Localizable", "native_home.system.logs_level_debug") }
      /// ERROR
      public static var logsLevelError: String { return L10n.tr("Localizable", "native_home.system.logs_level_error") }
      /// Level
      public static var logsLevelFilter: String { return L10n.tr("Localizable", "native_home.system.logs_level_filter") }
      /// INFO
      public static var logsLevelInfo: String { return L10n.tr("Localizable", "native_home.system.logs_level_info") }
      /// WARNING
      public static var logsLevelWarning: String { return L10n.tr("Localizable", "native_home.system.logs_level_warning") }
      /// Loading log…
      public static var logsLoadingLog: String { return L10n.tr("Localizable", "native_home.system.logs_loading_log") }
      /// Logger
      public static var logsLogger: String { return L10n.tr("Localizable", "native_home.system.logs_logger") }
      /// message first occurred at %1$@ and shows up %2$li times
      public static func logsMultipleMessages(_ p1: Any, _ p2: Int) -> String {
        return L10n.tr("Localizable", "native_home.system.logs_multiple_messages", String(describing: p1), p2)
      }
      /// There are no new issues!
      public static var logsNoIssues: String { return L10n.tr("Localizable", "native_home.system.logs_no_issues") }
      /// Search logs
      public static var logsSearch: String { return L10n.tr("Localizable", "native_home.system.logs_search") }
      /// Show raw logs
      public static var logsShowRaw: String { return L10n.tr("Localizable", "native_home.system.logs_show_raw") }
      /// Source
      public static var logsSource: String { return L10n.tr("Localizable", "native_home.system.logs_source") }
      /// Logs
      public static var logsTitle: String { return L10n.tr("Localizable", "native_home.system.logs_title") }
      /// Network adapter
      public static var networkAdapter: String { return L10n.tr("Localizable", "native_home.system.network_adapter") }
      /// Configure which network adapters integrations will use. A restart is required for these settings to apply.
      public static var networkAdapterInfo: String { return L10n.tr("Localizable", "native_home.system.network_adapter_info") }
      /// Autoconfigure
      public static var networkAutoConfigure: String { return L10n.tr("Localizable", "native_home.system.network_auto_configure") }
      /// Automatic
      public static var networkAutomatic: String { return L10n.tr("Localizable", "native_home.system.network_automatic") }
      /// External access %@
      public static func networkDescription(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.network_description", String(describing: p1))
      }
      /// Detected
      public static var networkDetected: String { return L10n.tr("Localizable", "native_home.system.network_detected") }
      /// DHCP browser
      public static var networkDhcp: String { return L10n.tr("Localizable", "native_home.system.network_dhcp") }
      /// Show devices detected using methods like DHCP, ARP+PTR lookups, and router-based device trackers.
      public static var networkDhcpInfo: String { return L10n.tr("Localizable", "native_home.system.network_dhcp_info") }
      /// disabled
      public static var networkDisabled: String { return L10n.tr("Localizable", "native_home.system.network_disabled") }
      /// Explore what data Home Assistant can see on the network.
      public static var networkDiscoveryDescription: String { return L10n.tr("Localizable", "native_home.system.network_discovery_description") }
      /// Network discovery
      public static var networkDiscoveryTitle: String { return L10n.tr("Localizable", "native_home.system.network_discovery_title") }
      /// enabled
      public static var networkEnabled: String { return L10n.tr("Localizable", "native_home.system.network_enabled") }
      /// Internet
      public static var networkExternalUrl: String { return L10n.tr("Localizable", "native_home.system.network_external_url") }
      /// Local network
      public static var networkInternalUrl: String { return L10n.tr("Localizable", "native_home.system.network_internal_url") }
      /// IP information
      public static var networkIpInformation: String { return L10n.tr("Localizable", "native_home.system.network_ip_information") }
      /// SSDP browser
      public static var networkSsdp: String { return L10n.tr("Localizable", "native_home.system.network_ssdp") }
      /// Show devices discovered using SSDP/UPnP.
      public static var networkSsdpInfo: String { return L10n.tr("Localizable", "native_home.system.network_ssdp_info") }
      /// Network
      public static var networkTitle: String { return L10n.tr("Localizable", "native_home.system.network_title") }
      /// Home Assistant URL
      public static var networkUrlTitle: String { return L10n.tr("Localizable", "native_home.system.network_url_title") }
      /// Use Home Assistant Link
      public static var networkUseCloud: String { return L10n.tr("Localizable", "native_home.system.network_use_cloud") }
      /// Zeroconf browser
      public static var networkZeroconf: String { return L10n.tr("Localizable", "native_home.system.network_zeroconf") }
      /// Show services discovered using mDNS. Does not include services unknown to Home Assistant.
      public static var networkZeroconfInfo: String { return L10n.tr("Localizable", "native_home.system.network_zeroconf_info") }
      /// Refresh
      public static var refresh: String { return L10n.tr("Localizable", "native_home.system.refresh") }
      /// Find and fix issues with your Home Assistant instance
      public static var repairsDescription: String { return L10n.tr("Localizable", "native_home.system.repairs_description") }
      /// Repairs
      public static var repairsTitle: String { return L10n.tr("Localizable", "native_home.system.repairs_title") }
      /// Restart
      public static var restartConfirmAction: String { return L10n.tr("Localizable", "native_home.system.restart_confirm_action") }
      /// All integrations will be reloaded.
      public static var restartConfirmDescription: String { return L10n.tr("Localizable", "native_home.system.restart_confirm_description") }
      /// Restart Home Assistant?
      public static var restartConfirmTitle: String { return L10n.tr("Localizable", "native_home.system.restart_confirm_title") }
      /// Interrupts all running automations and scripts.
      public static var restartDescription: String { return L10n.tr("Localizable", "native_home.system.restart_description") }
      /// Restart Home Assistant
      public static var restartHomeAssistant: String { return L10n.tr("Localizable", "native_home.system.restart_home_assistant") }
      /// Quick reload
      public static var restartQuickReload: String { return L10n.tr("Localizable", "native_home.system.restart_quick_reload") }
      /// Loads new YAML configurations without a restart.
      public static var restartQuickReloadDescription: String { return L10n.tr("Localizable", "native_home.system.restart_quick_reload_description") }
      /// Search
      public static var search: String { return L10n.tr("Localizable", "native_home.system.search") }
      /// Attributes
      public static var statesAttributes: String { return L10n.tr("Localizable", "native_home.system.states_attributes") }
      /// Copy ID to clipboard
      public static var statesCopyId: String { return L10n.tr("Localizable", "native_home.system.states_copy_id") }
      /// Entity
      public static var statesEntity: String { return L10n.tr("Localizable", "native_home.system.states_entity") }
      /// Filter entities
      public static var statesFilter: String { return L10n.tr("Localizable", "native_home.system.states_filter") }
      /// Last changed
      public static var statesLastChanged: String { return L10n.tr("Localizable", "native_home.system.states_last_changed") }
      /// Last updated
      public static var statesLastUpdated: String { return L10n.tr("Localizable", "native_home.system.states_last_updated") }
      /// More info
      public static var statesMoreInfo: String { return L10n.tr("Localizable", "native_home.system.states_more_info") }
      /// No entities
      public static var statesNoEntities: String { return L10n.tr("Localizable", "native_home.system.states_no_entities") }
      /// State
      public static var statesState: String { return L10n.tr("Localizable", "native_home.system.states_state") }
      /// Statistic ID
      public static var statisticsId: String { return L10n.tr("Localizable", "native_home.system.statistics_id") }
      /// Issue
      public static var statisticsIssue: String { return L10n.tr("Localizable", "native_home.system.statistics_issue") }
      /// No issue
      public static var statisticsNoIssue: String { return L10n.tr("Localizable", "native_home.system.statistics_no_issue") }
      /// No statistics found.
      public static var statisticsNone: String { return L10n.tr("Localizable", "native_home.system.statistics_none") }
      /// Source
      public static var statisticsSource: String { return L10n.tr("Localizable", "native_home.system.statistics_source") }
      /// Statistics unit
      public static var statisticsUnit: String { return L10n.tr("Localizable", "native_home.system.statistics_unit") }
      /// %1$@ used - %2$@ free
      public static func storageDescription(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.storage_description", String(describing: p1), String(describing: p2))
      }
      /// %1$@ of %2$@ used
      public static func storageDetailed(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.storage_detailed", String(describing: p1), String(describing: p2))
      }
      /// Free space
      public static var storageFree: String { return L10n.tr("Localizable", "native_home.system.storage_free") }
      /// Lifetime
      public static var storageLifetime: String { return L10n.tr("Localizable", "native_home.system.storage_lifetime") }
      /// %@ used
      public static func storageLifetimeDescription(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.system.storage_lifetime_description", String(describing: p1))
      }
      /// The drive’s wear level is shown as a percentage, based on endurance indicators reported by the device via NVMe SMART or eMMC lifetime estimate fields.
      public static var storageLifetimeInfo: String { return L10n.tr("Localizable", "native_home.system.storage_lifetime_info") }
      /// How full the disk is can only be read on Home Assistant OS.
      public static var storageNoSupervisor: String { return L10n.tr("Localizable", "native_home.system.storage_no_supervisor") }
      /// Storage
      public static var storageTitle: String { return L10n.tr("Localizable", "native_home.system.storage_title") }
      /// Used space
      public static var storageUsed: String { return L10n.tr("Localizable", "native_home.system.storage_used") }
      /// Storage
      public static var storageUsedSpace: String { return L10n.tr("Localizable", "native_home.system.storage_used_space") }
      /// Show all repairs
      public static var summaryShowAllRepairs: String { return L10n.tr("Localizable", "native_home.system.summary_show_all_repairs") }
      /// Show all updates
      public static var summaryShowAllUpdates: String { return L10n.tr("Localizable", "native_home.system.summary_show_all_updates") }
      /// System
      public static var systemTitle: String { return L10n.tr("Localizable", "native_home.system.system_title") }
      /// Templates let you generate dynamic content from your Home Assistant data, such as a notification that lists which lights are on, or a sensor whose value is calculated from several other entities.
      public static var templateDescription: String { return L10n.tr("Localizable", "native_home.system.template_description") }
      /// Template editor
      public static var templateEditor: String { return L10n.tr("Localizable", "native_home.system.template_editor") }
      /// Reset to demo template
      public static var templateReset: String { return L10n.tr("Localizable", "native_home.system.template_reset") }
      /// Result
      public static var templateResult: String { return L10n.tr("Localizable", "native_home.system.template_result") }
      /// Your template result will appear here.
      public static var templateResultPlaceholder: String { return L10n.tr("Localizable", "native_home.system.template_result_placeholder") }
      /// Action history
      public static var toolsActionHistory: String { return L10n.tr("Localizable", "native_home.system.tools_action_history") }
      /// Actions
      public static var toolsActions: String { return L10n.tr("Localizable", "native_home.system.tools_actions") }
      /// Assist
      public static var toolsAssist: String { return L10n.tr("Localizable", "native_home.system.tools_assist") }
      /// Debug console
      public static var toolsDebugConsole: String { return L10n.tr("Localizable", "native_home.system.tools_debug_console") }
      /// Events
      public static var toolsEvents: String { return L10n.tr("Localizable", "native_home.system.tools_events") }
      /// States
      public static var toolsStates: String { return L10n.tr("Localizable", "native_home.system.tools_states") }
      /// Statistics
      public static var toolsStatistics: String { return L10n.tr("Localizable", "native_home.system.tools_statistics") }
      /// Template
      public static var toolsTemplate: String { return L10n.tr("Localizable", "native_home.system.tools_template") }
      /// Tools
      public static var toolsTitle: String { return L10n.tr("Localizable", "native_home.system.tools_title") }
      /// YAML
      public static var toolsYaml: String { return L10n.tr("Localizable", "native_home.system.tools_yaml") }
      /// Manage updates of Home Assistant, apps, and devices
      public static var updatesDescription: String { return L10n.tr("Localizable", "native_home.system.updates_description") }
      /// Updates
      public static var updatesTitle: String { return L10n.tr("Localizable", "native_home.system.updates_title") }
      /// Add assistant
      public static var voiceAddAssistant: String { return L10n.tr("Localizable", "native_home.system.voice_add_assistant") }
      /// Assistants
      public static var voiceAssistants: String { return L10n.tr("Localizable", "native_home.system.voice_assistants") }
      /// Conversation agent
      public static var voiceConversationAgent: String { return L10n.tr("Localizable", "native_home.system.voice_conversation_agent") }
      /// The conversation agent is the brains of your assistant and will process the incoming text commands.
      public static var voiceConversationDescription: String { return L10n.tr("Localizable", "native_home.system.voice_conversation_description") }
      /// Expose
      public static var voiceExpose: String { return L10n.tr("Localizable", "native_home.system.voice_expose") }
      /// Language
      public static var voiceLanguage: String { return L10n.tr("Localizable", "native_home.system.voice_language") }
      /// Name
      public static var voiceName: String { return L10n.tr("Localizable", "native_home.system.voice_name") }
      /// Preferred assistant
      public static var voicePreferred: String { return L10n.tr("Localizable", "native_home.system.voice_preferred") }
      /// Speech-to-text
      public static var voiceSpeechToText: String { return L10n.tr("Localizable", "native_home.system.voice_speech_to_text") }
      /// Text-to-speech
      public static var voiceTextToSpeech: String { return L10n.tr("Localizable", "native_home.system.voice_text_to_speech") }
      /// Voice assistants
      public static var voiceTitle: String { return L10n.tr("Localizable", "native_home.system.voice_title") }
      /// Wake word engine
      public static var voiceWakeWord: String { return L10n.tr("Localizable", "native_home.system.voice_wake_word") }
      /// Check configuration
      public static var yamlCheckConfig: String { return L10n.tr("Localizable", "native_home.system.yaml_check_config") }
      /// Check and restart
      public static var yamlCheckHeading: String { return L10n.tr("Localizable", "native_home.system.yaml_check_heading") }
      /// A basic validation of the configuration is automatically done before restarting. The basic validation ensures the YAML configuration doesn't have errors which will prevent Home Assistant or any integration from starting. It's also possible to only do the basic validation check without restarting.
      public static var yamlCheckIntroduction: String { return L10n.tr("Localizable", "native_home.system.yaml_check_introduction") }
      /// Configuration errors
      public static var yamlErrors: String { return L10n.tr("Localizable", "native_home.system.yaml_errors") }
      /// Configuration invalid!
      public static var yamlInvalid: String { return L10n.tr("Localizable", "native_home.system.yaml_invalid") }
      /// All YAML configuration
      public static var yamlReloadAll: String { return L10n.tr("Localizable", "native_home.system.yaml_reload_all") }
      /// Location & customizations
      public static var yamlReloadCore: String { return L10n.tr("Localizable", "native_home.system.yaml_reload_core") }
      /// YAML configuration reloading
      public static var yamlReloadHeading: String { return L10n.tr("Localizable", "native_home.system.yaml_reload_heading") }
      /// Some parts of Home Assistant can reload without requiring a restart. Selecting one of the options below will unload their current YAML configuration and load the new one.
      public static var yamlReloadIntroduction: String { return L10n.tr("Localizable", "native_home.system.yaml_reload_introduction") }
      /// Configuration will not prevent Home Assistant from starting!
      public static var yamlValid: String { return L10n.tr("Localizable", "native_home.system.yaml_valid") }
      /// Configuration warnings
      public static var yamlWarnings: String { return L10n.tr("Localizable", "native_home.system.yaml_warnings") }
      public enum BackupLastSuccessful {
        /// Last successful automatic backup %1$@ and stored in %2$li location.
        public static func one(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.backup_last_successful.one", String(describing: p1), p2)
        }
        /// Last successful automatic backup %1$@ and stored in %2$li locations.
        public static func other(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.backup_last_successful.other", String(describing: p1), p2)
        }
      }
      public enum DashboardsPanel {
        /// Climate
        public static var climate: String { return L10n.tr("Localizable", "native_home.system.dashboards_panel.climate") }
        /// Energy
        public static var energy: String { return L10n.tr("Localizable", "native_home.system.dashboards_panel.energy") }
        /// Overview
        public static var home: String { return L10n.tr("Localizable", "native_home.system.dashboards_panel.home") }
        /// Lights
        public static var light: String { return L10n.tr("Localizable", "native_home.system.dashboards_panel.light") }
        /// Maintenance
        public static var maintenance: String { return L10n.tr("Localizable", "native_home.system.dashboards_panel.maintenance") }
        /// Security
        public static var security: String { return L10n.tr("Localizable", "native_home.system.dashboards_panel.security") }
      }
      public enum LogsOccurrences {
        /// %li occurrence
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.logs_occurrences.one", p1)
        }
        /// %li occurrences
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.logs_occurrences.other", p1)
        }
      }
      public enum StatisticsIssue {
        /// This entity is no longer being recorded.
        public static var entityNoLongerRecorded: String { return L10n.tr("Localizable", "native_home.system.statistics_issue.entity_no_longer_recorded") }
        /// This entity is excluded from being recorded.
        public static var entityNotRecorded: String { return L10n.tr("Localizable", "native_home.system.statistics_issue.entity_not_recorded") }
        /// The mean type of this entity changed.
        public static var meanTypeChanged: String { return L10n.tr("Localizable", "native_home.system.statistics_issue.mean_type_changed") }
        /// There is no state available for this entity.
        public static var noState: String { return L10n.tr("Localizable", "native_home.system.statistics_issue.no_state") }
        /// This entity no longer has a state class
        public static var stateClassRemoved: String { return L10n.tr("Localizable", "native_home.system.statistics_issue.state_class_removed") }
        /// The unit of this entity changed.
        public static var unitsChanged: String { return L10n.tr("Localizable", "native_home.system.statistics_issue.units_changed") }
      }
      public enum SummaryRepairs {
        /// %li repair
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.summary_repairs.one", p1)
        }
        /// %li repairs
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.summary_repairs.other", p1)
        }
      }
      public enum SummaryUpdates {
        /// %li update
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.summary_updates.one", p1)
        }
        /// %li updates
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.summary_updates.other", p1)
        }
      }
      public enum VoiceExposedEntities {
        /// %li entity exposed
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.voice_exposed_entities.one", p1)
        }
        /// %li entities exposed
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.system.voice_exposed_entities.other", p1)
        }
      }
      public enum YamlReload {
        /// Automations
        public static var automation: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.automation") }
        /// Command line entities
        public static var commandLine: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.command_line") }
        /// File size entities
        public static var filesize: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.filesize") }
        /// Filter entities
        public static var filter: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.filter") }
        /// Generic IP camera entities
        public static var generic: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.generic") }
        /// Generic thermostat entities
        public static var genericThermostat: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.generic_thermostat") }
        /// Groups, group entities, and notify services
        public static var group: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.group") }
        /// History stats entities
        public static var historyStats: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.history_stats") }
        /// HomeKit
        public static var homekit: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.homekit") }
        /// Input booleans
        public static var inputBoolean: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.input_boolean") }
        /// Input buttons
        public static var inputButton: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.input_button") }
        /// Input datetimes
        public static var inputDatetime: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.input_datetime") }
        /// Input numbers
        public static var inputNumber: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.input_number") }
        /// Input selects
        public static var inputSelect: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.input_select") }
        /// Input texts
        public static var inputText: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.input_text") }
        /// Min/max entities
        public static var minMax: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.min_max") }
        /// Manually configured MQTT entities
        public static var mqtt: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.mqtt") }
        /// People
        public static var person: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.person") }
        /// Ping binary sensor entities
        public static var ping: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.ping") }
        /// REST entities and notify services
        public static var rest: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.rest") }
        /// Raspberry Pi GPIO entities
        public static var rpiGpio: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.rpi_gpio") }
        /// Scenes
        public static var scene: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.scene") }
        /// Scripts
        public static var script: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.script") }
        /// SMTP notify services
        public static var smtp: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.smtp") }
        /// Statistics entities
        public static var statistics: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.statistics") }
        /// Telegram notify services
        public static var telegram: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.telegram") }
        /// Template entities
        public static var template: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.template") }
        /// Themes
        public static var themes: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.themes") }
        /// Timers
        public static var timer: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.timer") }
        /// Trend entities
        public static var trend: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.trend") }
        /// Universal media player entities
        public static var universal: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.universal") }
        /// Zones
        public static var zone: String { return L10n.tr("Localizable", "native_home.system.yaml_reload.zone") }
      }
    }
    public enum Tile {
      /// Details
      public static var details: String { return L10n.tr("Localizable", "native_home.tile.details") }
    }
    public enum Todo {
      /// Active
      public static var active: String { return L10n.tr("Localizable", "native_home.todo.active") }
      /// Add item
      public static var addItem: String { return L10n.tr("Localizable", "native_home.todo.add_item") }
      /// The completed items will be permanently removed from the to-do list.
      public static var clearConfirmMessage: String { return L10n.tr("Localizable", "native_home.todo.clear_confirm_message") }
      /// Remove completed items?
      public static var clearConfirmTitle: String { return L10n.tr("Localizable", "native_home.todo.clear_confirm_title") }
      /// Remove completed items
      public static var clearItems: String { return L10n.tr("Localizable", "native_home.todo.clear_items") }
      /// Completed
      public static var completed: String { return L10n.tr("Localizable", "native_home.todo.completed") }
      /// Do you want to delete this item?
      public static var deleteConfirm: String { return L10n.tr("Localizable", "native_home.todo.delete_confirm") }
      /// Delete item
      public static var deleteItem: String { return L10n.tr("Localizable", "native_home.todo.delete_item") }
      /// Description
      public static var description: String { return L10n.tr("Localizable", "native_home.todo.description") }
      /// Due date
      public static var due: String { return L10n.tr("Localizable", "native_home.todo.due") }
      /// Edit item
      public static var editItem: String { return L10n.tr("Localizable", "native_home.todo.edit_item") }
      /// You have no to-do items!
      public static var noItems: String { return L10n.tr("Localizable", "native_home.todo.no_items") }
      /// There are no to-do lists.
      public static var noLists: String { return L10n.tr("Localizable", "native_home.todo.no_lists") }
      /// Save item
      public static var save: String { return L10n.tr("Localizable", "native_home.todo.save") }
      /// Task name
      public static var summary: String { return L10n.tr("Localizable", "native_home.todo.summary") }
      /// Today
      public static var today: String { return L10n.tr("Localizable", "native_home.todo.today") }
    }
    public enum Unavailable {
      /// Creating a zone
      public static var createZone: String { return L10n.tr("Localizable", "native_home.unavailable.create_zone") }
      /// The page of a device
      public static var devicePage: String { return L10n.tr("Localizable", "native_home.unavailable.device_page") }
      /// Editing a dashboard
      public static var editDashboard: String { return L10n.tr("Localizable", "native_home.unavailable.edit_dashboard") }
      /// Copying favorites to other entities
      public static var favoritesCopy: String { return L10n.tr("Localizable", "native_home.unavailable.favorites_copy") }
      /// Editing favorites
      public static var favoritesEdit: String { return L10n.tr("Localizable", "native_home.unavailable.favorites_edit") }
      /// Resetting favorites
      public static var favoritesReset: String { return L10n.tr("Localizable", "native_home.unavailable.favorites_reset") }
      /// Labels
      public static var labels: String { return L10n.tr("Localizable", "native_home.unavailable.labels") }
      /// The keypad of a lock
      public static var lockCode: String { return L10n.tr("Localizable", "native_home.unavailable.lock_code") }
      /// The media browser
      public static var mediaBrowser: String { return L10n.tr("Localizable", "native_home.unavailable.media_browser") }
      /// Joining media players
      public static var mediaJoin: String { return L10n.tr("Localizable", "native_home.unavailable.media_join") }
      /// Running a script that asks for values
      public static var scriptFields: String { return L10n.tr("Localizable", "native_home.unavailable.script_fields") }
      /// Mapping a vacuum's segments to areas
      public static var vacuumAreaMapping: String { return L10n.tr("Localizable", "native_home.unavailable.vacuum_area_mapping") }
      /// Voice assistants settings
      public static var voiceAssistants: String { return L10n.tr("Localizable", "native_home.unavailable.voice_assistants") }
      public enum Page {
        /// This page has no native version yet.
        public static var message: String { return L10n.tr("Localizable", "native_home.unavailable.page.message") }
        /// This dashboard is generated by a strategy that has no native version yet.
        public static var strategyDashboard: String { return L10n.tr("Localizable", "native_home.unavailable.page.strategy_dashboard") }
      }
    }
    public enum Unsupported {
      /// The “%@” action has no native version yet.
      public static func action(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.unsupported.action", String(describing: p1))
      }
      /// The “%@” feature has no native version yet.
      public static func cardFeature(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.unsupported.card_feature", String(describing: p1))
      }
      /// “%@” has no native details yet.
      public static func details(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.unsupported.details", String(describing: p1))
      }
      /// “%@” is not available natively yet.
      public static func feature(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.unsupported.feature", String(describing: p1))
      }
      /// The page “%@” is not available natively yet.
      public static func page(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.unsupported.page", String(describing: p1))
      }
      /// Not available natively yet
      public static var title: String { return L10n.tr("Localizable", "native_home.unsupported.title") }
    }
    public enum UnsupportedCard {
      /// The "%@" card has no native version yet.
      public static func message(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.unsupported_card.message", String(describing: p1))
      }
      /// Card not available
      public static var title: String { return L10n.tr("Localizable", "native_home.unsupported_card.title") }
    }
    public enum UnsupportedRow {
      /// Row not available
      public static var title: String { return L10n.tr("Localizable", "native_home.unsupported_row.title") }
    }
    public enum Updates {
      /// Check for updates
      public static var check: String { return L10n.tr("Localizable", "native_home.updates.check") }
      /// Apps
      public static var groupApps: String { return L10n.tr("Localizable", "native_home.updates.group_apps") }
      /// Home Assistant
      public static var groupSystem: String { return L10n.tr("Localizable", "native_home.updates.group_system") }
      /// Installing
      public static var installing: String { return L10n.tr("Localizable", "native_home.updates.installing") }
      /// No area
      public static var noArea: String { return L10n.tr("Localizable", "native_home.updates.no_area") }
      /// No new updates found
      public static var noNewUpdates: String { return L10n.tr("Localizable", "native_home.updates.no_new_updates") }
      /// No updates available
      public static var noUpdates: String { return L10n.tr("Localizable", "native_home.updates.no_updates") }
      /// Up to date
      public static var `none`: String { return L10n.tr("Localizable", "native_home.updates.none") }
      /// Not installable
      public static var notInstallableTitle: String { return L10n.tr("Localizable", "native_home.updates.not_installable_title") }
      /// Show skipped updates
      public static var showSkipped: String { return L10n.tr("Localizable", "native_home.updates.show_skipped") }
      /// Skipped
      public static var skipped: String { return L10n.tr("Localizable", "native_home.updates.skipped") }
      /// Skipped updates
      public static var skippedTitle: String { return L10n.tr("Localizable", "native_home.updates.skipped_title") }
      /// Updates
      public static var title: String { return L10n.tr("Localizable", "native_home.updates.title") }
      /// Update
      public static var update: String { return L10n.tr("Localizable", "native_home.updates.update") }
      /// Update all
      public static var updateAll: String { return L10n.tr("Localizable", "native_home.updates.update_all") }
      public enum Count {
        /// %li update available
        public static func one(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.updates.count.one", p1)
        }
        /// %li updates available
        public static func other(_ p1: Int) -> String {
          return L10n.tr("Localizable", "native_home.updates.count.other", p1)
        }
      }
      public enum NoUpdateEntities {
        /// You do not have any integrations that provide updates.
        public static var message: String { return L10n.tr("Localizable", "native_home.updates.no_update_entities.message") }
        /// Unable to check for updates
        public static var title: String { return L10n.tr("Localizable", "native_home.updates.no_update_entities.title") }
      }
      public enum NotLoaded {
        /// The integrations that provide updates are not loaded. Try again later.
        public static var message: String { return L10n.tr("Localizable", "native_home.updates.not_loaded.message") }
      }
    }
    public enum Weather {
      /// Air pressure
      public static var airPressure: String { return L10n.tr("Localizable", "native_home.weather.air_pressure") }
      /// Daily
      public static var daily: String { return L10n.tr("Localizable", "native_home.weather.daily") }
      /// Day
      public static var day: String { return L10n.tr("Localizable", "native_home.weather.day") }
      /// Forecast
      public static var forecast: String { return L10n.tr("Localizable", "native_home.weather.forecast") }
      /// Hourly
      public static var hourly: String { return L10n.tr("Localizable", "native_home.weather.hourly") }
      /// Humidity
      public static var humidity: String { return L10n.tr("Localizable", "native_home.weather.humidity") }
      /// Night
      public static var night: String { return L10n.tr("Localizable", "native_home.weather.night") }
      /// Twice daily
      public static var twiceDaily: String { return L10n.tr("Localizable", "native_home.weather.twice_daily") }
      /// Visibility
      public static var visibility: String { return L10n.tr("Localizable", "native_home.weather.visibility") }
      /// Wind speed
      public static var windSpeed: String { return L10n.tr("Localizable", "native_home.weather.wind_speed") }
      public enum CardinalDirection {
        /// E
        public static var e: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.e") }
        /// ENE
        public static var ene: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.ene") }
        /// ESE
        public static var ese: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.ese") }
        /// N
        public static var n: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.n") }
        /// NE
        public static var ne: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.ne") }
        /// NNE
        public static var nne: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.nne") }
        /// NNW
        public static var nnw: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.nnw") }
        /// NW
        public static var nw: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.nw") }
        /// S
        public static var s: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.s") }
        /// SE
        public static var se: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.se") }
        /// SSE
        public static var sse: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.sse") }
        /// SSW
        public static var ssw: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.ssw") }
        /// SW
        public static var sw: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.sw") }
        /// W
        public static var w: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.w") }
        /// WNW
        public static var wnw: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.wnw") }
        /// WSW
        public static var wsw: String { return L10n.tr("Localizable", "native_home.weather.cardinal_direction.wsw") }
      }
    }
    public enum Web {
      public enum Error {
        /// The interface of this add-on could not be opened. Check that the add-on is running.
        public static var addon: String { return L10n.tr("Localizable", "native_home.web.error.addon") }
        /// The address this page is set to cannot be shown here.
        public static var address: String { return L10n.tr("Localizable", "native_home.web.error.address") }
        /// This page could not be loaded
        public static var title: String { return L10n.tr("Localizable", "native_home.web.error.title") }
      }
    }
    public enum Welcome {
      /// Add new device
      public static var addDevice: String { return L10n.tr("Localizable", "native_home.welcome.add_device") }
      /// Add lights, switches, sensors, or other smart home devices to get started.
      public static var content: String { return L10n.tr("Localizable", "native_home.welcome.content") }
      /// Edit areas
      public static var editAreas: String { return L10n.tr("Localizable", "native_home.welcome.edit_areas") }
      /// No devices here yet
      public static var title: String { return L10n.tr("Localizable", "native_home.welcome.title") }
      /// Welcome %@
      public static func user(_ p1: Any) -> String {
        return L10n.tr("Localizable", "native_home.welcome.user", String(describing: p1))
      }
    }
  }

  public enum NavBar {
    /// Close
    public static var close: String { return L10n.tr("Localizable", "navBar.close") }
  }

  public enum Network {
    public enum Error {
      public enum NoActiveUrl {
        /// Open companion app settings and check your server settings, internal URL will only be used if local network is defined (SSID), if you are using VPN try setting your external URL as the same as internal URL.
        public static var body: String { return L10n.tr("Localizable", "network.error.no_active_url.body") }
        /// “%@” has no URL this device can use right now.
        public static func description(_ p1: Any) -> String {
          return L10n.tr("Localizable", "network.error.no_active_url.description", String(describing: p1))
        }
        /// No URL available to load
        public static var title: String { return L10n.tr("Localizable", "network.error.no_active_url.title") }
      }
    }
  }

  public enum Nfc {
    /// Tag Read
    public static var genericTagRead: String { return L10n.tr("Localizable", "nfc.generic_tag_read") }
    /// NFC is not available on this device
    public static var notAvailable: String { return L10n.tr("Localizable", "nfc.not_available") }
    /// NFC Tag Read
    public static var tagRead: String { return L10n.tr("Localizable", "nfc.tag_read") }
    public enum Detail {
      /// Copy to Pasteboard
      public static var copy: String { return L10n.tr("Localizable", "nfc.detail.copy") }
      /// Create a Duplicate
      public static var duplicate: String { return L10n.tr("Localizable", "nfc.detail.duplicate") }
      /// Example Trigger
      public static var exampleTrigger: String { return L10n.tr("Localizable", "nfc.detail.example_trigger") }
      /// Fire Event
      public static var fire: String { return L10n.tr("Localizable", "nfc.detail.fire") }
      /// Share Identifier
      public static var share: String { return L10n.tr("Localizable", "nfc.detail.share") }
      /// Tag Identifier
      public static var tagValue: String { return L10n.tr("Localizable", "nfc.detail.tag_value") }
      /// NFC Tag
      public static var title: String { return L10n.tr("Localizable", "nfc.detail.title") }
    }
    public enum List {
      /// NFC tags written by the app will show a notification when you bring your device near them. Activating the notification will launch the app and fire an event.
      /// 
      /// Tags will work on any device with Home Assistant installed which has hardware support to read them.
      public static var description: String { return L10n.tr("Localizable", "nfc.list.description") }
      /// Learn More
      public static var learnMore: String { return L10n.tr("Localizable", "nfc.list.learn_more") }
      /// Read Tag
      public static var readTag: String { return L10n.tr("Localizable", "nfc.list.read_tag") }
      /// NFC Read/Write
      public static var title: String { return L10n.tr("Localizable", "nfc.list.title") }
      /// Write Tag
      public static var writeTag: String { return L10n.tr("Localizable", "nfc.list.write_tag") }
    }
    public enum Read {
      /// Hold your %@ near an NFC tag
      public static func startMessage(_ p1: Any) -> String {
        return L10n.tr("Localizable", "nfc.read.start_message", String(describing: p1))
      }
      public enum Error {
        /// Failed to read tag
        public static var genericFailure: String { return L10n.tr("Localizable", "nfc.read.error.generic_failure") }
        /// NFC tag is not a Home Assistant tag
        public static var notHomeAssistant: String { return L10n.tr("Localizable", "nfc.read.error.not_home_assistant") }
        /// NFC tag is invalid
        public static var tagInvalid: String { return L10n.tr("Localizable", "nfc.read.error.tag_invalid") }
      }
    }
    public enum TagApproval {
      /// Allow Always
      public static var allowAlways: String { return L10n.tr("Localizable", "nfc.tag_approval.allow_always") }
      /// Allow Once
      public static var allowOnce: String { return L10n.tr("Localizable", "nfc.tag_approval.allow_once") }
      /// Copy tag
      public static var copyTag: String { return L10n.tr("Localizable", "nfc.tag_approval.copy_tag") }
      /// Send this tag to Home Assistant to trigger linked automations.
      public static var description: String { return L10n.tr("Localizable", "nfc.tag_approval.description") }
      /// Allow tag?
      public static var title: String { return L10n.tr("Localizable", "nfc.tag_approval.title") }
      public enum TagId {
        /// Tag identifier
        public static var title: String { return L10n.tr("Localizable", "nfc.tag_approval.tag_id.title") }
      }
    }
    public enum Write {
      /// Hold your %@ near a writable NFC tag
      public static func startMessage(_ p1: Any) -> String {
        return L10n.tr("Localizable", "nfc.write.start_message", String(describing: p1))
      }
      /// Tag Written!
      public static var successMessage: String { return L10n.tr("Localizable", "nfc.write.success_message") }
      public enum Deeplink {
        /// Bring an NFC tag near your %@ to create a deeplink to this entity
        public static func startMessage(_ p1: Any) -> String {
          return L10n.tr("Localizable", "nfc.write.deeplink.start_message", String(describing: p1))
        }
      }
      public enum Error {
        /// NFC tag has insufficient capacity: needs %ld but only has %ld
        public static func capacity(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Localizable", "nfc.write.error.capacity", p1, p2)
        }
        /// NFC tag is not NDEF format
        public static var invalidFormat: String { return L10n.tr("Localizable", "nfc.write.error.invalid_format") }
        /// This link cannot be written to an NFC tag
        public static var invalidUrl: String { return L10n.tr("Localizable", "nfc.write.error.invalid_url") }
        /// NFC tag is read-only
        public static var notWritable: String { return L10n.tr("Localizable", "nfc.write.error.not_writable") }
      }
      public enum IdentifierChoice {
        /// Manual
        public static var manual: String { return L10n.tr("Localizable", "nfc.write.identifier_choice.manual") }
        /// The identifier helps differentiate various tags.
        public static var message: String { return L10n.tr("Localizable", "nfc.write.identifier_choice.message") }
        /// Random (Recommended)
        public static var random: String { return L10n.tr("Localizable", "nfc.write.identifier_choice.random") }
        /// What kind of tag identifier?
        public static var title: String { return L10n.tr("Localizable", "nfc.write.identifier_choice.title") }
      }
      public enum ManualInput {
        /// What identifier for the tag?
        public static var title: String { return L10n.tr("Localizable", "nfc.write.manual_input.title") }
      }
    }
  }

  public enum NotificationActionFailed {
    /// Your choice may not have reached Home Assistant. Check your connection and try again.
    public static var body: String { return L10n.tr("Localizable", "notification_action_failed.body") }
    /// “%@” may not have reached Home Assistant. Check your connection and try again.
    public static func bodyWithAction(_ p1: Any) -> String {
      return L10n.tr("Localizable", "notification_action_failed.body_with_action", String(describing: p1))
    }
    /// Notification action failed
    public static var title: String { return L10n.tr("Localizable", "notification_action_failed.title") }
  }

  public enum NotificationService {
    /// Failed to load attachment
    public static var failedToLoad: String { return L10n.tr("Localizable", "notification_service.failed_to_load") }
    /// Loading Actions…
    public static var loadingDynamicActions: String { return L10n.tr("Localizable", "notification_service.loading_dynamic_actions") }
    public enum Parser {
      public enum Camera {
        /// entity_id provided was invalid.
        public static var invalidEntity: String { return L10n.tr("Localizable", "notification_service.parser.camera.invalid_entity") }
      }
      public enum Url {
        /// The given URL was invalid.
        public static var invalidUrl: String { return L10n.tr("Localizable", "notification_service.parser.url.invalid_url") }
        /// No URL was provided.
        public static var noUrl: String { return L10n.tr("Localizable", "notification_service.parser.url.no_url") }
      }
    }
  }

  public enum NotificationTapActions {
    /// Actions
    public static var title: String { return L10n.tr("Localizable", "notification_tap_actions.title") }
  }

  public enum NotificationsConfigurator {
    /// Identifier
    public static var identifier: String { return L10n.tr("Localizable", "notifications_configurator.identifier") }
    public enum Action {
      public enum ExampleTrigger {
        /// Example Trigger
        public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.example_trigger.title") }
      }
      public enum Rows {
        public enum AuthenticationRequired {
          /// When the user selects an action with this option, the system prompts the user to unlock the device. After unlocking, Home Assistant will be notified of the selected action.
          public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.authentication_required.footer") }
          /// Authentication Required
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.authentication_required.title") }
        }
        public enum Destructive {
          /// When enabled, the action button is displayed with special highlighting to indicate that it performs a destructive task.
          public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.destructive.footer") }
          /// Destructive
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.destructive.title") }
        }
        public enum Foreground {
          /// Enabling this will cause the app to launch if it's in the background when tapping a notification
          public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.foreground.footer") }
          /// Launch app
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.foreground.title") }
        }
        public enum TextInputButtonTitle {
          /// Button Title
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.text_input_button_title.title") }
        }
        public enum TextInputPlaceholder {
          /// Placeholder
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.text_input_placeholder.title") }
        }
        public enum Title {
          /// Title
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.rows.title.title") }
        }
      }
      public enum TextInput {
        /// Text Input
        public static var title: String { return L10n.tr("Localizable", "notifications_configurator.action.text_input.title") }
      }
    }
    public enum Category {
      public enum ExampleCall {
        /// Example Service Call
        public static var title: String { return L10n.tr("Localizable", "notifications_configurator.category.example_call.title") }
      }
      public enum NavigationBar {
        /// Category Configurator
        public static var title: String { return L10n.tr("Localizable", "notifications_configurator.category.navigation_bar.title") }
      }
      public enum PreviewNotification {
        /// This is a test notification for the %@ notification category
        public static func body(_ p1: Any) -> String {
          return L10n.tr("Localizable", "notifications_configurator.category.preview_notification.body", String(describing: p1))
        }
        /// Test notification
        public static var title: String { return L10n.tr("Localizable", "notifications_configurator.category.preview_notification.title") }
      }
      public enum Rows {
        public enum Actions {
          /// Categories can have a maximum of 10 actions.
          public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.actions.footer") }
          /// Actions
          public static var header: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.actions.header") }
        }
        public enum CategorySummary {
          /// %%u notifications in %%@
          public static var `default`: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.category_summary.default") }
          /// A format string for the summary description used when the system groups the category’s notifications. You can optionally use '%%u' to show the number of notifications in the group and '%%@' to show the summary argument provided in the push payload.
          public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.category_summary.footer") }
          /// Category Summary
          public static var header: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.category_summary.header") }
        }
        public enum HiddenPreviewPlaceholder {
          /// %%u notifications
          public static var `default`: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.hidden_preview_placeholder.default") }
          /// This text is only displayed if you have notification previews hidden. Use '%%u' for the number of messages with the same thread identifier.
          public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.hidden_preview_placeholder.footer") }
          /// Hidden Preview Placeholder
          public static var header: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.hidden_preview_placeholder.header") }
        }
        public enum Name {
          /// Name
          public static var title: String { return L10n.tr("Localizable", "notifications_configurator.category.rows.name.title") }
        }
      }
    }
    public enum NewAction {
      /// New Action
      public static var title: String { return L10n.tr("Localizable", "notifications_configurator.new_action.title") }
    }
    public enum Settings {
      /// Identifier must contain only letters and underscores and be uppercase. It must be globally unique to the app.
      public static var footer: String { return L10n.tr("Localizable", "notifications_configurator.settings.footer") }
      /// Settings
      public static var header: String { return L10n.tr("Localizable", "notifications_configurator.settings.header") }
    }
  }

  public enum OhfBranding {
    /// A PROJECT FROM THE
    public static var caption: String { return L10n.tr("Localizable", "ohf_branding.caption") }
  }

  public enum Onboarding {
    public enum ClientCertificate {
      /// This server requires a client certificate (mTLS) for authentication. Please import your certificate file (.p12 or .pfx).
      public static var description: String { return L10n.tr("Localizable", "onboarding.client_certificate.description") }
      /// Select Certificate File
      public static var selectFileButton: String { return L10n.tr("Localizable", "onboarding.client_certificate.select_file_button") }
      /// Client Certificate Required
      public static var title: String { return L10n.tr("Localizable", "onboarding.client_certificate.title") }
      public enum Error {
        /// Unable to access the selected file
        public static var fileAccess: String { return L10n.tr("Localizable", "onboarding.client_certificate.error.file_access") }
      }
      public enum PasswordPrompt {
        /// Import
        public static var importButton: String { return L10n.tr("Localizable", "onboarding.client_certificate.password_prompt.import_button") }
        /// Enter the password for this certificate
        public static var message: String { return L10n.tr("Localizable", "onboarding.client_certificate.password_prompt.message") }
        /// Password
        public static var placeholder: String { return L10n.tr("Localizable", "onboarding.client_certificate.password_prompt.placeholder") }
        /// Certificate Password
        public static var title: String { return L10n.tr("Localizable", "onboarding.client_certificate.password_prompt.title") }
      }
    }
    public enum Connect {
      /// Connecting to %@
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "onboarding.connect.title", String(describing: p1))
      }
      public enum MacSafariWarning {
        /// Try restarting Safari if the login form does not open.
        public static var message: String { return L10n.tr("Localizable", "onboarding.connect.mac_safari_warning.message") }
        /// Launching Safari
        public static var title: String { return L10n.tr("Localizable", "onboarding.connect.mac_safari_warning.title") }
      }
    }
    public enum ConnectionError {
      /// More Info
      public static var moreInfoButton: String { return L10n.tr("Localizable", "onboarding.connection_error.more_info_button") }
      /// Failed to Connect
      public static var title: String { return L10n.tr("Localizable", "onboarding.connection_error.title") }
    }
    public enum ConnectionTestResult {
      /// Error Code:
      public static var errorCode: String { return L10n.tr("Localizable", "onboarding.connection_test_result.error_code") }
      public enum AuthenticationUnsupported {
        /// Authentication type is unsupported%@.
        public static func description(_ p1: Any) -> String {
          return L10n.tr("Localizable", "onboarding.connection_test_result.authentication_unsupported.description", String(describing: p1))
        }
      }
      public enum BasicAuth {
        /// HTTP Basic Authentication is unsupported.
        public static var description: String { return L10n.tr("Localizable", "onboarding.connection_test_result.basic_auth.description") }
      }
      public enum CertificateError {
        /// Don't Trust
        public static var actionDontTrust: String { return L10n.tr("Localizable", "onboarding.connection_test_result.certificate_error.action_dont_trust") }
        /// Trust Certificate
        public static var actionTrust: String { return L10n.tr("Localizable", "onboarding.connection_test_result.certificate_error.action_trust") }
        /// Failed to connect securely
        public static var title: String { return L10n.tr("Localizable", "onboarding.connection_test_result.certificate_error.title") }
      }
      public enum ClientCertificate {
        /// Client Certificate Authentication is not supported.
        public static var description: String { return L10n.tr("Localizable", "onboarding.connection_test_result.client_certificate.description") }
      }
      public enum LocalNetworkPermission {
        /// "Local Network" privacy permission may have been denied. You can change this in the system Settings app.
        public static var description: String { return L10n.tr("Localizable", "onboarding.connection_test_result.local_network_permission.description") }
      }
    }
    public enum DeviceNameCheck {
      public enum Error {
        /// What device name should be used instead?
        public static var prompt: String { return L10n.tr("Localizable", "onboarding.device_name_check.error.prompt") }
        /// A device already exists with the name '%1$@'
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "onboarding.device_name_check.error.title", String(describing: p1))
        }
        /// Couldn't reach Home Assistant to check the device name. Check your connection and try again.
        public static var unreachable: String { return L10n.tr("Localizable", "onboarding.device_name_check.error.unreachable") }
      }
    }
    public enum Invitation {
      /// Accept
      public static var acceptButton: String { return L10n.tr("Localizable", "onboarding.invitation.accept_button") }
      /// Home Assistant address
      public static var addressTitle: String { return L10n.tr("Localizable", "onboarding.invitation.address_title") }
      /// Home Assistant is open source home automation that puts local control and privacy first.
      public static var description: String { return L10n.tr("Localizable", "onboarding.invitation.description") }
      /// Reject
      public static var rejectButton: String { return L10n.tr("Localizable", "onboarding.invitation.reject_button") }
      /// You've been invited
      public static var screenTitle: String { return L10n.tr("Localizable", "onboarding.invitation.screen_title") }
      /// Only accept this invite if you trust the person who shared it. Connecting to an unknown server could give it access to data you enter or is sent by the app, such as your location and device information.
      public static var securityWarning: String { return L10n.tr("Localizable", "onboarding.invitation.security_warning") }
      /// Home Assistant Invite
      public static var title: String { return L10n.tr("Localizable", "onboarding.invitation.title") }
    }
    public enum LocalAccess {
      /// If this app knows when you’re away from home, it can choose a more secure way to connect to your Home Assistant system. This requires location services to be enabled.
      public static var description: String { return L10n.tr("Localizable", "onboarding.local_access.description") }
      /// Next
      public static var nextButton: String { return L10n.tr("Localizable", "onboarding.local_access.next_button") }
      /// This data will never be shared with the Home Assistant project or third parties.
      public static var privacyDisclaimer: String { return L10n.tr("Localizable", "onboarding.local_access.privacy_disclaimer") }
      /// Let us help secure your remote connection
      public static var title: String { return L10n.tr("Localizable", "onboarding.local_access.title") }
      public enum LessSecureOption {
        /// Less secure: Do not allow this app to know when you're home
        public static var title: String { return L10n.tr("Localizable", "onboarding.local_access.less_secure_option.title") }
      }
      public enum SecureOption {
        /// Most secure: Allow this app to know when you're home
        public static var title: String { return L10n.tr("Localizable", "onboarding.local_access.secure_option.title") }
      }
    }
    public enum LocalOnlyDisclaimer {
      /// Your Home Assistant is only accessible on your home network. To control your smart home from anywhere, you can set up remote access later in your settings.
      public static var primaryDescription: String { return L10n.tr("Localizable", "onboarding.local_only_disclaimer.primary_description") }
      /// For now, you're securely connected to your local network.
      public static var secondaryDescription: String { return L10n.tr("Localizable", "onboarding.local_only_disclaimer.secondary_description") }
      /// Local by default.
      /// Remote when you're ready.
      public static var title: String { return L10n.tr("Localizable", "onboarding.local_only_disclaimer.title") }
      public enum PrimaryButton {
        /// Got it
        public static var title: String { return L10n.tr("Localizable", "onboarding.local_only_disclaimer.primary_button.title") }
      }
    }
    public enum LocationAccess {
      /// Location sharing enables powerful automations, such as turning off the heating when you leave home. This option shares the device’s location only with your Home Assistant system.
      public static var primaryDescription: String { return L10n.tr("Localizable", "onboarding.location_access.primary_description") }
      /// This data stays in your home and is never sent to third parties. It also helps strengthen the security of your connection to Home Assistant.
      public static var secondaryDescription: String { return L10n.tr("Localizable", "onboarding.location_access.secondary_description") }
      /// Use this device's location for automations
      public static var title: String { return L10n.tr("Localizable", "onboarding.location_access.title") }
      public enum PrimaryAction {
        /// Share my location
        public static var title: String { return L10n.tr("Localizable", "onboarding.location_access.primary_action.title") }
      }
      public enum SecondaryAction {
        /// Do not share my location
        public static var title: String { return L10n.tr("Localizable", "onboarding.location_access.secondary_action.title") }
      }
    }
    public enum ManualSetup {
      /// Connect
      public static var connect: String { return L10n.tr("Localizable", "onboarding.manual_setup.connect") }
      /// The URL of your Home Assistant server. Make sure it includes the protocol and port.
      public static var description: String { return L10n.tr("Localizable", "onboarding.manual_setup.description") }
      /// Enter URL
      public static var title: String { return L10n.tr("Localizable", "onboarding.manual_setup.title") }
      public enum CouldntMakeUrl {
        /// The value '%@' was not a valid URL.
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "onboarding.manual_setup.couldnt_make_url.message", String(describing: p1))
        }
        /// Could not create a URL
        public static var title: String { return L10n.tr("Localizable", "onboarding.manual_setup.couldnt_make_url.title") }
      }
      public enum HelperSection {
        /// Did you mean...
        public static var title: String { return L10n.tr("Localizable", "onboarding.manual_setup.helper_section.title") }
      }
      public enum InputError {
        /// Make sure you have entered a valid URL.
        public static var message: String { return L10n.tr("Localizable", "onboarding.manual_setup.input_error.message") }
        /// Invalid URL
        public static var title: String { return L10n.tr("Localizable", "onboarding.manual_setup.input_error.title") }
      }
      public enum NoScheme {
        /// Should we try connecting using http:// or https://?
        public static var message: String { return L10n.tr("Localizable", "onboarding.manual_setup.no_scheme.message") }
        /// URL entered without scheme
        public static var title: String { return L10n.tr("Localizable", "onboarding.manual_setup.no_scheme.title") }
      }
      public enum TextField {
        /// e.g. http://homeassistant.local:8123
        public static var placeholder: String { return L10n.tr("Localizable", "onboarding.manual_setup.text_field.placeholder") }
        /// Your Home Assistant URL
        public static var title: String { return L10n.tr("Localizable", "onboarding.manual_setup.text_field.title") }
      }
    }
    public enum ManualUrlEntry {
      /// What is your Home Assistant address?
      public static var title: String { return L10n.tr("Localizable", "onboarding.manual_url_entry.title") }
      public enum PrimaryAction {
        /// Connect
        public static var title: String { return L10n.tr("Localizable", "onboarding.manual_url_entry.primary_action.title") }
      }
    }
    public enum NetworkInput {
      /// For the best experience, Home Assistant needs to know when you’re connected to your home network.
      public static var primaryDescription: String { return L10n.tr("Localizable", "onboarding.network_input.primary_description") }
      /// What is your home network?
      public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.title") }
      public enum Disclaimer {
        /// Adding public Wi-Fi networks or using multiple ethernet/VPN connections may unintentionally expose information about or access to your app or server.
        public static var body: String { return L10n.tr("Localizable", "onboarding.network_input.disclaimer.body") }
        /// Make sure to set up your home network correctly.
        public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.disclaimer.title") }
      }
      public enum Hardware {
        public enum InputField {
          /// Hardware Address
          public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.hardware.input_field.title") }
        }
      }
      public enum InputField {
        /// Network name
        public static var placeholder: String { return L10n.tr("Localizable", "onboarding.network_input.input_field.placeholder") }
        /// Name of the Wi-Fi network at home
        public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.input_field.title") }
      }
      public enum NoNetwork {
        public enum Alert {
          /// Please enter a network name to continue.
          public static var body: String { return L10n.tr("Localizable", "onboarding.network_input.no_network.alert.body") }
          /// Network name required
          public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.no_network.alert.title") }
        }
        public enum Skip {
          public enum Alert {
            /// You haven't set a home network. You can set it up later in the app settings, until that we will only use your remote connection (if it exists) to access Home Assistant.
            public static var body: String { return L10n.tr("Localizable", "onboarding.network_input.no_network.skip.alert.body") }
            /// Are you sure?
            public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.no_network.skip.alert.title") }
            public enum PrimaryButton {
              /// Cancel
              public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.no_network.skip.alert.primary_button.title") }
            }
            public enum SecondaryButton {
              /// Skip
              public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.no_network.skip.alert.secondary_button.title") }
            }
          }
        }
      }
      public enum PrimaryButton {
        /// Next
        public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.primary_button.title") }
      }
      public enum SecondaryButton {
        /// Skip
        public static var title: String { return L10n.tr("Localizable", "onboarding.network_input.secondary_button.title") }
      }
    }
    public enum Permission {
      public enum Location {
        /// To identify if you are at home and connect locally to Home Assistant, Apple requires that we ask for your location permission.
        public static var description: String { return L10n.tr("Localizable", "onboarding.permission.location.description") }
        public enum Deny {
          public enum Alert {
            /// If you are sure, please continue and tap 'Deny' on the next popup as well, in case you don't have a remote connection configured, the App will use your local connection configuration to access Home Assistant.
            public static var body: String { return L10n.tr("Localizable", "onboarding.permission.location.deny.alert.body") }
            /// Information
            public static var header: String { return L10n.tr("Localizable", "onboarding.permission.location.deny.alert.header") }
            /// Without location permission future versions of the App may deny access to your local Home Assistant server due to privacy concerns. If you are sure, please continue and tap 'Deny' on the next popup as well. By doing that we recommend you use your internal URL as external, since it is the only URL the app will try to access.
            public static var message: String { return L10n.tr("Localizable", "onboarding.permission.location.deny.alert.message") }
            /// Are you sure?
            public static var title: String { return L10n.tr("Localizable", "onboarding.permission.location.deny.alert.title") }
          }
        }
      }
    }
    public enum Permissions {
      /// Allow
      public static var allow: String { return L10n.tr("Localizable", "onboarding.permissions.allow") }
      /// Done
      public static var allowed: String { return L10n.tr("Localizable", "onboarding.permissions.allowed") }
      /// Back
      public static var back: String { return L10n.tr("Localizable", "onboarding.permissions.back") }
      /// You can change this permission later in Settings
      public static var changeLaterNote: String { return L10n.tr("Localizable", "onboarding.permissions.change_later_note") }
      public enum Focus {
        /// Allow whether you are in focus mode to be sent to Home Assistant
        public static var description: String { return L10n.tr("Localizable", "onboarding.permissions.focus.description") }
        /// Allow focus permission to create sensors for your focus status, also known as do-not-disturb.
        public static var grantDescription: String { return L10n.tr("Localizable", "onboarding.permissions.focus.grant_description") }
        /// Focus
        public static var title: String { return L10n.tr("Localizable", "onboarding.permissions.focus.title") }
        public enum Bullet {
          /// Focus-based automations
          public static var automations: String { return L10n.tr("Localizable", "onboarding.permissions.focus.bullet.automations") }
          /// Instant updates when status changes
          public static var instant: String { return L10n.tr("Localizable", "onboarding.permissions.focus.bullet.instant") }
        }
      }
      public enum Location {
        /// Enable location services to allow presence detection automations.
        public static var description: String { return L10n.tr("Localizable", "onboarding.permissions.location.description") }
        /// Allow location permission to create a device_tracker for your device.
        public static var grantDescription: String { return L10n.tr("Localizable", "onboarding.permissions.location.grant_description") }
        /// Location
        public static var title: String { return L10n.tr("Localizable", "onboarding.permissions.location.title") }
        public enum Bullet {
          /// Presence-based automations
          public static var automations: String { return L10n.tr("Localizable", "onboarding.permissions.location.bullet.automations") }
          /// Track location history
          public static var history: String { return L10n.tr("Localizable", "onboarding.permissions.location.bullet.history") }
          /// Internal URL at home
          public static var wifi: String { return L10n.tr("Localizable", "onboarding.permissions.location.bullet.wifi") }
        }
      }
      public enum Motion {
        /// Allow motion activity and pedometer data to be sent to Home Assistant
        public static var description: String { return L10n.tr("Localizable", "onboarding.permissions.motion.description") }
        /// Allow motion permission to create sensors for motion and pedometer data.
        public static var grantDescription: String { return L10n.tr("Localizable", "onboarding.permissions.motion.grant_description") }
        /// Motion & Pedometer
        public static var title: String { return L10n.tr("Localizable", "onboarding.permissions.motion.title") }
        public enum Bullet {
          /// Sensor for current activity type
          public static var activity: String { return L10n.tr("Localizable", "onboarding.permissions.motion.bullet.activity") }
          /// Sensor for distance moved
          public static var distance: String { return L10n.tr("Localizable", "onboarding.permissions.motion.bullet.distance") }
          /// Sensor for step counts
          public static var steps: String { return L10n.tr("Localizable", "onboarding.permissions.motion.bullet.steps") }
        }
      }
      public enum Notification {
        /// Allow push notifications to be sent from your Home Assistant
        public static var description: String { return L10n.tr("Localizable", "onboarding.permissions.notification.description") }
        /// Allow notification permission to create a notify service for your device.
        public static var grantDescription: String { return L10n.tr("Localizable", "onboarding.permissions.notification.grant_description") }
        /// Notifications
        public static var title: String { return L10n.tr("Localizable", "onboarding.permissions.notification.title") }
        public enum Bullet {
          /// Get alerted from notifications
          public static var alert: String { return L10n.tr("Localizable", "onboarding.permissions.notification.bullet.alert") }
          /// Update app icon badge
          public static var badge: String { return L10n.tr("Localizable", "onboarding.permissions.notification.bullet.badge") }
          /// Send commands to your device
          public static var commands: String { return L10n.tr("Localizable", "onboarding.permissions.notification.bullet.commands") }
        }
      }
    }
    public enum Privacy {
      /// Every server has its own choices, and this one is new. Pick what this device sends to it, you can change this later in the server settings.
      public static var description: String { return L10n.tr("Localizable", "onboarding.privacy.description") }
      /// Choose what to share with this server
      public static var title: String { return L10n.tr("Localizable", "onboarding.privacy.title") }
      public enum Location {
        /// Send this device's precise location.
        public static var exactDescription: String { return L10n.tr("Localizable", "onboarding.privacy.location.exact_description") }
        /// Never send this device's location.
        public static var neverDescription: String { return L10n.tr("Localizable", "onboarding.privacy.location.never_description") }
        /// Only send which of your zones this device is in.
        public static var zoneOnlyDescription: String { return L10n.tr("Localizable", "onboarding.privacy.location.zone_only_description") }
      }
      public enum Sensors {
        /// Send the sensors you switch on for this device.
        public static var allDescription: String { return L10n.tr("Localizable", "onboarding.privacy.sensors.all_description") }
        /// Do not send any sensor data.
        public static var noneDescription: String { return L10n.tr("Localizable", "onboarding.privacy.sensors.none_description") }
      }
    }
    public enum Scanning {
      /// Discovered: %@
      public static func discoveredAnnouncement(_ p1: Any) -> String {
        return L10n.tr("Localizable", "onboarding.scanning.discovered_announcement", String(describing: p1))
      }
      /// Enter Address Manually
      public static var manual: String { return L10n.tr("Localizable", "onboarding.scanning.manual") }
      /// Scanning for Servers
      public static var title: String { return L10n.tr("Localizable", "onboarding.scanning.title") }
      public enum Manual {
        public enum Button {
          /// Enter address manually
          public static var title: String { return L10n.tr("Localizable", "onboarding.scanning.manual.button.title") }
          public enum Divider {
            /// or
            public static var title: String { return L10n.tr("Localizable", "onboarding.scanning.manual.button.divider.title") }
          }
        }
      }
    }
    public enum ServerIdentity {
      /// Add as a separate server
      public static var addSeparate: String { return L10n.tr("Localizable", "onboarding.server_identity.add_separate") }
      /// %1$@ reports the same ID as %2$@ but is at a different address.
      public static func body(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "onboarding.server_identity.body", String(describing: p1), String(describing: p2))
      }
      /// Replace %1$@
      public static func replace(_ p1: Any) -> String {
        return L10n.tr("Localizable", "onboarding.server_identity.replace", String(describing: p1))
      }
      /// Is this the same server?
      public static var title: String { return L10n.tr("Localizable", "onboarding.server_identity.title") }
      /// Why am I seeing this?
      public static var why: String { return L10n.tr("Localizable", "onboarding.server_identity.why") }
    }
    public enum ServerImport {
      /// Hang tight, we’re rounding up your servers.
      public static var message: String { return L10n.tr("Localizable", "onboarding.server_import.message") }
      /// Importing Home Assistant
      public static var title: String { return L10n.tr("Localizable", "onboarding.server_import.title") }
      public enum Reauthenticate {
        /// Continue
        public static var continueButton: String { return L10n.tr("Localizable", "onboarding.server_import.reauthenticate.continue_button") }
        /// Sign in was cancelled.
        public static var errorsCancelled: String { return L10n.tr("Localizable", "onboarding.server_import.reauthenticate.errors_cancelled") }
        /// One more step: sign in again to finish restoring %@.
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "onboarding.server_import.reauthenticate.message", String(describing: p1))
        }
        /// Reconnect Home Assistant
        public static var title: String { return L10n.tr("Localizable", "onboarding.server_import.reauthenticate.title") }
        /// Choose a connection
        public static var urlPickerTitle: String { return L10n.tr("Localizable", "onboarding.server_import.reauthenticate.url_picker_title") }
      }
    }
    public enum Servers {
      /// Searching on home network
      public static var title: String { return L10n.tr("Localizable", "onboarding.servers.title") }
      public enum AutoConnect {
        /// Connect
        public static var button: String { return L10n.tr("Localizable", "onboarding.servers.auto_connect.button") }
      }
      public enum Docs {
        /// Read documentation
        public static var read: String { return L10n.tr("Localizable", "onboarding.servers.docs.read") }
      }
      public enum Search {
        /// Looking for servers nearby...
        public static var message: String { return L10n.tr("Localizable", "onboarding.servers.search.message") }
        public enum Loader {
          /// Check that your Home Assistant is powered on and you're connected to the same network. You can enter the address manually if you know it.
          public static var text: String { return L10n.tr("Localizable", "onboarding.servers.search.loader.text") }
        }
      }
    }
    public enum Welcome {
      /// Allows you to access your Home Assistant installation on the go. It runs locally in your home via a device like the Home Assistant Green or Raspberry Pi.
      public static var body: String { return L10n.tr("Localizable", "onboarding.welcome.body") }
      /// This app connects to your Home Assistant server and allows integrating data about you and your phone.
      /// 
      /// Home Assistant is free and open source home automation software with a focus on local control and privacy.
      public static var description: String { return L10n.tr("Localizable", "onboarding.welcome.description") }
      /// Home Assistant Companion App
      public static var header: String { return L10n.tr("Localizable", "onboarding.welcome.header") }
      /// Learn more
      public static var learnMore: String { return L10n.tr("Localizable", "onboarding.welcome.learn_more") }
      /// Connect to my Home Assistant
      public static var primaryButton: String { return L10n.tr("Localizable", "onboarding.welcome.primary_button") }
      /// Connect
      public static var primaryButtonCompact: String { return L10n.tr("Localizable", "onboarding.welcome.primary_button_compact") }
      /// Getting started
      public static var secondaryButton: String { return L10n.tr("Localizable", "onboarding.welcome.secondary_button") }
      /// Welcome to Home Assistant %@!
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "onboarding.welcome.title", String(describing: p1))
      }
      /// Transfer from your existing app
      public static var transferButton: String { return L10n.tr("Localizable", "onboarding.welcome.transfer_button") }
      public enum Logo {
        /// Home Assistant logo
        public static var accessibilityLabel: String { return L10n.tr("Localizable", "onboarding.welcome.logo.accessibility_label") }
      }
      public enum TransferNotice {
        /// Transfer your setup
        public static var link: String { return L10n.tr("Localizable", "onboarding.welcome.transfer_notice.link") }
        /// Home Assistant has moved to a new App Store listing. Install it to keep getting updates. Your data will come with you.
        public static var movedBody: String { return L10n.tr("Localizable", "onboarding.welcome.transfer_notice.moved_body") }
      }
      public enum Updated {
        /// Access your Home Assistant server on the go. 
        /// 
        /// Home Assistant is open source, advocates for privacy and runs locally in your home.
        public static var body: String { return L10n.tr("Localizable", "onboarding.welcome.updated.body") }
        /// Learn more
        public static var secondaryButton: String { return L10n.tr("Localizable", "onboarding.welcome.updated.secondary_button") }
      }
    }
  }

  public enum Permission {
    public enum Notification {
      /// Enable notifications and get what's happening in your home, from detecting leaks to doors left open, you have full control over what it tells you.
      public static var body: String { return L10n.tr("Localizable", "permission.notification.body") }
      /// Allow notifications
      public static var primaryButton: String { return L10n.tr("Localizable", "permission.notification.primary_button") }
      /// Do not allow
      public static var secondaryButton: String { return L10n.tr("Localizable", "permission.notification.secondary_button") }
      /// Allow notifications?
      public static var title: String { return L10n.tr("Localizable", "permission.notification.title") }
    }
    public enum Screen {
      public enum Bluetooth {
        /// Skip
        public static var secondaryButton: String { return L10n.tr("Localizable", "permission.screen.bluetooth.secondary_button") }
        /// The Home Assistant app can find devices using Bluetooth of this device. Allow Bluetooth access for the Home Assistant app.
        public static var subtitle: String { return L10n.tr("Localizable", "permission.screen.bluetooth.subtitle") }
        /// Search devices
        public static var title: String { return L10n.tr("Localizable", "permission.screen.bluetooth.title") }
      }
    }
  }

  public enum PostOnboarding {
    public enum Permission {
      public enum Notification {
        /// Notifications can be useful in your automations. Tap the icon to allow or deny.
        public static var message: String { return L10n.tr("Localizable", "post_onboarding.permission.notification.message") }
        /// Do you want to receive notifications?
        public static var title: String { return L10n.tr("Localizable", "post_onboarding.permission.notification.title") }
      }
    }
  }

  public enum RemindersSync {
    public enum Add {
      /// Sync direction
      public static var direction: String { return L10n.tr("Localizable", "reminders_sync.add.direction") }
      /// These lists are already being synced.
      public static var duplicateWarning: String { return L10n.tr("Localizable", "reminders_sync.add.duplicate_warning") }
      /// The first sync links items that appear in both lists under the same title. Everything else is copied according to the sync direction. Completed items are not copied.
      public static var listsFooter: String { return L10n.tr("Localizable", "reminders_sync.add.lists_footer") }
      /// Lists to sync
      public static var listsHeader: String { return L10n.tr("Localizable", "reminders_sync.add.lists_header") }
      /// Apple Reminders list
      public static var remindersList: String { return L10n.tr("Localizable", "reminders_sync.add.reminders_list") }
      /// Server
      public static var server: String { return L10n.tr("Localizable", "reminders_sync.add.server") }
      /// New List Sync
      public static var title: String { return L10n.tr("Localizable", "reminders_sync.add.title") }
      /// Home Assistant to-do list
      public static var todoList: String { return L10n.tr("Localizable", "reminders_sync.add.todo_list") }
      public enum DirectionFooter {
        /// Changes in either list are applied to the other. If the same item changes in both apps, the Conflicts setting chooses which side is kept.
        public static var bothWays: String { return L10n.tr("Localizable", "reminders_sync.add.direction_footer.both_ways") }
        /// Apple Reminders is the source of truth. Its items and changes overwrite the Home Assistant list. Items that only exist in Home Assistant are left alone.
        public static var toHomeAssistant: String { return L10n.tr("Localizable", "reminders_sync.add.direction_footer.to_home_assistant") }
        /// Home Assistant is the source of truth. Its items and changes overwrite the Apple Reminders list. Items that only exist in Reminders are left alone.
        public static var toReminders: String { return L10n.tr("Localizable", "reminders_sync.add.direction_footer.to_reminders") }
      }
      public enum NoTodoLists {
        /// To sync with Apple Reminders, create a to-do list in Home Assistant first, then come back here.
        public static var message: String { return L10n.tr("Localizable", "reminders_sync.add.no_todo_lists.message") }
        /// No to-do lists
        public static var title: String { return L10n.tr("Localizable", "reminders_sync.add.no_todo_lists.title") }
      }
    }
    public enum Conflict {
      /// Home Assistant
      public static var homeAssistant: String { return L10n.tr("Localizable", "reminders_sync.conflict.home_assistant") }
      /// Apple Reminders
      public static var reminders: String { return L10n.tr("Localizable", "reminders_sync.conflict.reminders") }
    }
    public enum Direction {
      /// Two-way
      public static var bothWays: String { return L10n.tr("Localizable", "reminders_sync.direction.both_ways") }
      /// Reminders → Home Assistant
      public static var toHomeAssistant: String { return L10n.tr("Localizable", "reminders_sync.direction.to_home_assistant") }
      /// Home Assistant → Reminders
      public static var toReminders: String { return L10n.tr("Localizable", "reminders_sync.direction.to_reminders") }
    }
    public enum History {
      /// Clear
      public static var clear: String { return L10n.tr("Localizable", "reminders_sync.history.clear") }
      /// Syncs that change something will appear here.
      public static var empty: String { return L10n.tr("Localizable", "reminders_sync.history.empty") }
      /// Sync history
      public static var title: String { return L10n.tr("Localizable", "reminders_sync.history.title") }
      public enum ClearConfirm {
        /// Clear History
        public static var button: String { return L10n.tr("Localizable", "reminders_sync.history.clear_confirm.button") }
        /// Clear all sync history? This can’t be undone.
        public static var title: String { return L10n.tr("Localizable", "reminders_sync.history.clear_confirm.title") }
      }
      public enum Detail {
        /// Created Home Assistant item “%@”
        public static func createdItem(_ p1: Any) -> String {
          return L10n.tr("Localizable", "reminders_sync.history.detail.created_item_%@", String(describing: p1))
        }
        /// Created reminder “%@”
        public static func createdReminder(_ p1: Any) -> String {
          return L10n.tr("Localizable", "reminders_sync.history.detail.created_reminder_%@", String(describing: p1))
        }
        /// Deleted Home Assistant item “%@”
        public static func deletedItem(_ p1: Any) -> String {
          return L10n.tr("Localizable", "reminders_sync.history.detail.deleted_item_%@", String(describing: p1))
        }
        /// Deleted reminder “%@”
        public static func deletedReminder(_ p1: Any) -> String {
          return L10n.tr("Localizable", "reminders_sync.history.detail.deleted_reminder_%@", String(describing: p1))
        }
        /// Updated Home Assistant item “%@”
        public static func updatedItem(_ p1: Any) -> String {
          return L10n.tr("Localizable", "reminders_sync.history.detail.updated_item_%@", String(describing: p1))
        }
        /// Updated reminder “%@”
        public static func updatedReminder(_ p1: Any) -> String {
          return L10n.tr("Localizable", "reminders_sync.history.detail.updated_reminder_%@", String(describing: p1))
        }
      }
    }
    public enum Settings {
      /// Add
      public static var addList: String { return L10n.tr("Localizable", "reminders_sync.settings.add_list") }
      /// Last synced %@
      public static func lastSynced(_ p1: Any) -> String {
        return L10n.tr("Localizable", "reminders_sync.settings.last_synced_%@", String(describing: p1))
      }
      /// Not synced yet
      public static var neverSynced: String { return L10n.tr("Localizable", "reminders_sync.settings.never_synced") }
      /// Open Settings
      public static var openSettings: String { return L10n.tr("Localizable", "reminders_sync.settings.open_settings") }
      /// Keep Apple Reminders lists and Home Assistant to-do lists in sync.
      public static var subtitle: String { return L10n.tr("Localizable", "reminders_sync.settings.subtitle") }
      /// Sync now
      public static var syncNow: String { return L10n.tr("Localizable", "reminders_sync.settings.sync_now") }
      /// Syncing…
      public static var syncing: String { return L10n.tr("Localizable", "reminders_sync.settings.syncing") }
      public enum AccessDenied {
        /// Allow full access to Reminders in the system Settings app to sync your lists.
        public static var body: String { return L10n.tr("Localizable", "reminders_sync.settings.access_denied.body") }
        /// Reminders access needed
        public static var title: String { return L10n.tr("Localizable", "reminders_sync.settings.access_denied.title") }
      }
      public enum Completed {
        /// Items that were already completed before syncing started normally stay where they are. Turn this on to copy them to the other list as completed, so checked-off items are known on both sides. A list with a long history can gain many completed items on the first sync.
        public static var footer: String { return L10n.tr("Localizable", "reminders_sync.settings.completed.footer") }
        /// Completed items
        public static var header: String { return L10n.tr("Localizable", "reminders_sync.settings.completed.header") }
        /// Include completed items
        public static var title: String { return L10n.tr("Localizable", "reminders_sync.settings.completed.title") }
      }
      public enum Conflicts {
        /// This only matters for two-way syncs. If the same item was edited in both apps since the last sync, the version from the side you pick here is kept.
        public static var footer: String { return L10n.tr("Localizable", "reminders_sync.settings.conflicts.footer") }
        /// Conflicts
        public static var header: String { return L10n.tr("Localizable", "reminders_sync.settings.conflicts.header") }
        /// Keep changes from
        public static var title: String { return L10n.tr("Localizable", "reminders_sync.settings.conflicts.title") }
      }
      public enum Empty {
        /// No lists are synced yet. Pick an Apple Reminders list and a Home Assistant to-do list to keep in sync.
        public static var body: String { return L10n.tr("Localizable", "reminders_sync.settings.empty.body") }
      }
      public enum Refresh {
        /// Ask iOS to sync every
        public static var background: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.background") }
        /// Nothing syncs while the app is closed or in the background. Changes from Apple Reminders and Home Assistant wait until the app runs again. This setting asks iOS to briefly wake the app to sync, but iOS decides if and when that happens based on battery, Low Power Mode and how often you use the app.
        public static var backgroundFooter: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.background_footer") }
        /// While the app is closed
        public static var backgroundHeader: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.background_header") }
        /// Check Home Assistant every
        public static var foreground: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.foreground") }
        /// Changes made in Apple Reminders sync right away while the app is open. Home Assistant can’t notify the app about its changes, so they are fetched when you open the app, when you sync manually, and on this schedule.
        public static var foregroundFooter: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.foreground_footer") }
        /// While the app is open
        public static var header: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.header") }
        /// Off
        public static var off: String { return L10n.tr("Localizable", "reminders_sync.settings.refresh.off") }
      }
      public enum SyncedLists {
        /// Synced lists
        public static var header: String { return L10n.tr("Localizable", "reminders_sync.settings.synced_lists.header") }
      }
    }
  }

  public enum RestoredRegistrations {
    /// Setting up as a new device signs in to each server again and registers this device on its own, leaving the other device as it is. Replacing the old device keeps everything as it is, for when that device is no longer in use.
    public static var choices: String { return L10n.tr("Localizable", "restored_registrations.choices") }
    /// This device was set up from a backup of another one. It still signs in and reports to Home Assistant as that device, so both would share one device there, with its sensors, location and notifications.
    public static var explanation: String { return L10n.tr("Localizable", "restored_registrations.explanation") }
    /// Set up as a new device
    public static var newDevice: String { return L10n.tr("Localizable", "restored_registrations.new_device") }
    /// %li of %li set up
    public static func progress(_ p1: Int, _ p2: Int) -> String {
      return L10n.tr("Localizable", "restored_registrations.progress", p1, p2)
    }
    /// Replace the old device
    public static var replaceDevice: String { return L10n.tr("Localizable", "restored_registrations.replace_device") }
    /// Setting up…
    public static var settingUp: String { return L10n.tr("Localizable", "restored_registrations.setting_up") }
    /// Restored from another device?
    public static var title: String { return L10n.tr("Localizable", "restored_registrations.title") }
    /// Try again
    public static var tryAgain: String { return L10n.tr("Localizable", "restored_registrations.try_again") }
    public enum Errors {
      /// %@ asks for a client certificate. Re-authenticate it from its server settings to add one, then try again.
      public static func clientCertificateRequired(_ p1: Any) -> String {
        return L10n.tr("Localizable", "restored_registrations.errors.client_certificate_required", String(describing: p1))
      }
      /// This device can't be told apart from others until it has been unlocked. Unlock it and try again.
      public static var noDeviceIdentifier: String { return L10n.tr("Localizable", "restored_registrations.errors.no_device_identifier") }
      /// This server still knows this device as another one. Open the app to register it as a new device or keep that registration.
      public static var registeredByAnotherDevice: String { return L10n.tr("Localizable", "restored_registrations.errors.registered_by_another_device") }
    }
    public enum HeldBackNotification {
      /// This device was set up from a backup of another one, so its location and sensors aren't sent to %@. Open the app to choose how it connects.
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Localizable", "restored_registrations.held_back_notification.body", String(describing: p1))
      }
      /// Home Assistant isn't getting updates from this device
      public static var title: String { return L10n.tr("Localizable", "restored_registrations.held_back_notification.title") }
    }
    public enum Login {
      /// Server %li of %li
      public static func progress(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "restored_registrations.login.progress", p1, p2)
      }
      /// Sign in to %@
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "restored_registrations.login.title", String(describing: p1))
      }
    }
    public enum Next {
      /// The page that opens next is the login of %@. Signing in there registers this device with it as a new device.
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Localizable", "restored_registrations.next.body", String(describing: p1))
      }
      /// Continue
      public static var `continue`: String { return L10n.tr("Localizable", "restored_registrations.next.continue") }
      /// Next: sign in to %@
      public static func title(_ p1: Any) -> String {
        return L10n.tr("Localizable", "restored_registrations.next.title", String(describing: p1))
      }
    }
    public enum Replace {
      /// Replace
      public static var confirm: String { return L10n.tr("Localizable", "restored_registrations.replace.confirm") }
      /// If you still have the other device, remove the Home Assistant app from it. Otherwise both devices keep reporting to Home Assistant as one.
      public static var message: String { return L10n.tr("Localizable", "restored_registrations.replace.message") }
      /// Replace the old device?
      public static var title: String { return L10n.tr("Localizable", "restored_registrations.replace.title") }
    }
    public enum Status {
      /// Set up as a new device
      public static var done: String { return L10n.tr("Localizable", "restored_registrations.status.done") }
      /// Couldn't register: %@
      public static func failed(_ p1: Any) -> String {
        return L10n.tr("Localizable", "restored_registrations.status.failed", String(describing: p1))
      }
      /// Registering…
      public static var registering: String { return L10n.tr("Localizable", "restored_registrations.status.registering") }
      /// Signing in…
      public static var signingIn: String { return L10n.tr("Localizable", "restored_registrations.status.signing_in") }
      /// Not set up yet. Asked again on the next launch.
      public static var skipped: String { return L10n.tr("Localizable", "restored_registrations.status.skipped") }
      /// Waiting
      public static var waiting: String { return L10n.tr("Localizable", "restored_registrations.status.waiting") }
    }
  }

  public enum RoomView {
    public enum Section {
      /// Hidden
      public static var hidden: String { return L10n.tr("Localizable", "room_view.section.hidden") }
      /// Visible
      public static var visible: String { return L10n.tr("Localizable", "room_view.section.visible") }
    }
  }

  public enum Sensors {
    public enum Active {
      public enum Setting {
        /// Time Until Idle
        public static var timeUntilIdle: String { return L10n.tr("Localizable", "sensors.active.setting.time_until_idle") }
      }
    }
    public enum Camera {
      /// Higher frame rates may impact performance and make the device run hotter.
      public static var frameRateWarning: String { return L10n.tr("Localizable", "sensors.camera.frame_rate_warning") }
    }
    public enum CameraMotion {
      public enum Setting {
        /// Changed area threshold
        public static var changedAreaThreshold: String { return L10n.tr("Localizable", "sensors.camera_motion.setting.changed_area_threshold") }
        /// Clear delay
        public static var clearDelay: String { return L10n.tr("Localizable", "sensors.camera_motion.setting.clear_delay") }
        /// Frame rate
        public static var frameRate: String { return L10n.tr("Localizable", "sensors.camera_motion.setting.frame_rate") }
      }
    }
    public enum CameraStream {
      /// To watch this camera in Home Assistant, add the “MJPEG IP Camera” integration and use the stream URL above. The stream is plain HTTP with no encryption; set a username and password in the settings above to require authentication, otherwise anyone on your local network can view it. It is only available while the app is open in the foreground.
      public static var detailFooter: String { return L10n.tr("Localizable", "sensors.camera_stream.detail_footer") }
      /// To watch this camera in Home Assistant, add the “MJPEG IP Camera” integration and use the stream URL above. The stream is plain HTTP with no encryption; set a username and password below to require authentication, otherwise anyone on your local network can view it. It is only available while the app is open in the foreground.
      public static var footer: String { return L10n.tr("Localizable", "sensors.camera_stream.footer") }
      public enum Setting {
        /// Leave both blank to allow anyone on your network to view the stream. When set, configure the MJPEG integration in Home Assistant with the same username and password.
        public static var credentialsFooter: String { return L10n.tr("Localizable", "sensors.camera_stream.setting.credentials_footer") }
        /// Optional
        public static var credentialsPlaceholder: String { return L10n.tr("Localizable", "sensors.camera_stream.setting.credentials_placeholder") }
        /// Frame rate
        public static var frameRate: String { return L10n.tr("Localizable", "sensors.camera_stream.setting.frame_rate") }
        /// Password
        public static var password: String { return L10n.tr("Localizable", "sensors.camera_stream.setting.password") }
        /// Stream port
        public static var streamPort: String { return L10n.tr("Localizable", "sensors.camera_stream.setting.stream_port") }
        /// Username
        public static var username: String { return L10n.tr("Localizable", "sensors.camera_stream.setting.username") }
      }
    }
    public enum GeocodedLocation {
      public enum Setting {
        /// Use Zone Name
        public static var useZones: String { return L10n.tr("Localizable", "sensors.geocoded_location.setting.use_zones") }
      }
    }
  }

  public enum ServerCertificate {
    public enum Summary {
      /// SHA-256 fingerprint: %@
      public static func fingerprint(_ p1: Any) -> String {
        return L10n.tr("Localizable", "server_certificate.summary.fingerprint", String(describing: p1))
      }
      /// Issued by: %@
      public static func issuer(_ p1: Any) -> String {
        return L10n.tr("Localizable", "server_certificate.summary.issuer", String(describing: p1))
      }
      /// Issued to: %@
      public static func subject(_ p1: Any) -> String {
        return L10n.tr("Localizable", "server_certificate.summary.subject", String(describing: p1))
      }
    }
  }

  public enum ServerIdentity {
    public enum About {
      /// About server identity
      public static var title: String { return L10n.tr("Localizable", "server_identity.about.title") }
      public enum Conflicting {
        /// Servers sharing an ID
        public static var header: String { return L10n.tr("Localizable", "server_identity.about.conflicting.header") }
      }
      public enum Fix {
        /// Give one of the servers a new ID. On the same network Home Assistant offers this in Settings › Repairs. Otherwise remove the file .storage/core.uuid on one server and restart it. Data and configuration are not affected.
        public static var body: String { return L10n.tr("Localizable", "server_identity.about.fix.body") }
        /// How to fix it
        public static var title: String { return L10n.tr("Localizable", "server_identity.about.fix.title") }
      }
      public enum OneEntry {
        /// Each server reports its own ID, and the app uses it to recognize a server that is already added. Adding the same server twice updates the existing entry rather than creating a second one.
        public static var body: String { return L10n.tr("Localizable", "server_identity.about.one_entry.body") }
        /// One server, one entry
        public static var title: String { return L10n.tr("Localizable", "server_identity.about.one_entry.title") }
      }
      public enum SameId {
        /// A server set up from a backup of another one carries the same ID. The app cannot tell them apart by ID alone, so it asks which situation applies.
        public static var body: String { return L10n.tr("Localizable", "server_identity.about.same_id.body") }
        /// Two servers with the same ID
        public static var title: String { return L10n.tr("Localizable", "server_identity.about.same_id.title") }
      }
    }
  }

  public enum ServersSelection {
    /// Servers
    public static var title: String { return L10n.tr("Localizable", "servers_selection.title") }
  }

  public enum Settings {
    public enum Alerts {
      /// Important notices from the Home Assistant project, such as security vulnerabilities.
      public static var body: String { return L10n.tr("Localizable", "settings.alerts.body") }
      /// There are no alerts.
      public static var empty: String { return L10n.tr("Localizable", "settings.alerts.empty") }
      /// Alerts couldn't be loaded. Check your connection and try again.
      public static var error: String { return L10n.tr("Localizable", "settings.alerts.error") }
      /// Alerts
      public static var title: String { return L10n.tr("Localizable", "settings.alerts.title") }
    }
    public enum AppIconShortcuts {
      /// This item is already in your shortcuts.
      public static var duplicateError: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.duplicate_error") }
      /// Choose items to display when long pressing the app icon.
      public static var subtitle: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.subtitle") }
      /// App Icon Shortcuts
      public static var title: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.title") }
      public enum AddItem {
        /// Add item
        public static var title: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.add_item.title") }
      }
      public enum Footer {
        /// iOS shows up to four shortcuts from the app icon quick actions menu.
        public static var title: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.footer.title") }
      }
      public enum Items {
        /// Items
        public static var title: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.items.title") }
      }
      public enum Reset {
        /// Reset App Icon Shortcuts?
        public static var confirmationTitle: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.reset.confirmation_title") }
        /// Reset App Icon Shortcuts
        public static var title: String { return L10n.tr("Localizable", "settings.app_icon_shortcuts.reset.title") }
      }
    }
    public enum AppLabs {
      /// There are no experimental features available on this device right now.
      public static var emptyState: String { return L10n.tr("Localizable", "settings.app_labs.empty_state") }
      /// App Labs
      public static var title: String { return L10n.tr("Localizable", "settings.app_labs.title") }
      public enum FeaturesSection {
        /// Experimental features
        public static var header: String { return L10n.tr("Localizable", "settings.app_labs.features_section.header") }
      }
      public enum Header {
        /// App Labs are experimental features that can change or be removed at any time. Use them at your own risk.
        public static var subtitle: String { return L10n.tr("Localizable", "settings.app_labs.header.subtitle") }
      }
      public enum IosNativeTabBar {
        /// Replaces the Home Assistant sidebar with a native tab bar. Choose up to three tabs from the More tab. The page reloads when you change this setting.
        public static var footer: String { return L10n.tr("Localizable", "settings.app_labs.ios_native_tab_bar.footer") }
        /// Replaces the Home Assistant sidebar with a native tab bar. The first four entries of the More tab's list are the tabs; reorder or hide them from the More tab. The page reloads when you change this setting.
        public static var summary: String { return L10n.tr("Localizable", "settings.app_labs.ios_native_tab_bar.summary") }
        /// Native tab bar
        public static var title: String { return L10n.tr("Localizable", "settings.app_labs.ios_native_tab_bar.title") }
      }
      public enum MacNativeSidebar {
        /// Replaces the Home Assistant sidebar with a native macOS sidebar. The page reloads when you change this setting.
        public static var footer: String { return L10n.tr("Localizable", "settings.app_labs.mac_native_sidebar.footer") }
        /// Native sidebar
        public static var title: String { return L10n.tr("Localizable", "settings.app_labs.mac_native_sidebar.title") }
      }
      public enum NativeHome {
        /// Configure
        public static var configure: String { return L10n.tr("Localizable", "settings.app_labs.native_home.configure") }
        /// Draws the Home dashboard and your own dashboards with native controls, with no web view at all. A card or a page with no native version yet shows a placeholder, and anything else that is not available natively yet says so in an alert. Replaces the Home Assistant sidebar with the native tab bar.
        public static var summary: String { return L10n.tr("Localizable", "settings.app_labs.native_home.summary") }
        /// Native UI
        public static var title: String { return L10n.tr("Localizable", "settings.app_labs.native_home.title") }
        public enum Warning {
          /// Turn on Native UI
          public static var confirm: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.confirm") }
          /// Before you turn on Native UI
          public static var title: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.title") }
          public enum AdvancedUsers {
            /// We don't recommend it yet if your dashboards are heavily customized.
            public static var body: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.advanced_users.body") }
            /// Not for advanced users
            public static var title: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.advanced_users.title") }
          }
          public enum CustomCards {
            /// Custom cards, like the ones from the Marketplace, aren't supported.
            public static var body: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.custom_cards.body") }
            /// No custom cards
            public static var title: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.custom_cards.title") }
          }
          public enum Experiment {
            /// It's still being built and can change or break at any time.
            public static var body: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.experiment.body") }
            /// It's an experiment
            public static var title: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.experiment.title") }
          }
          public enum MissingFeatures {
            /// Some Home Assistant features aren't available yet.
            public static var body: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.missing_features.body") }
            /// Not everything is here
            public static var title: String { return L10n.tr("Localizable", "settings.app_labs.native_home.warning.missing_features.title") }
          }
        }
      }
      public enum SettingsRow {
        /// TestFlight-only experiments. They have no planned release and can be removed at any time.
        public static var subtitle: String { return L10n.tr("Localizable", "settings.app_labs.settings_row.subtitle") }
      }
      public enum TestflightOnly {
        /// App Labs is only available on TestFlight builds.
        public static var body: String { return L10n.tr("Localizable", "settings.app_labs.testflight_only.body") }
      }
    }
    public enum ConnectionSection {
      /// Activate
      public static var activateServer: String { return L10n.tr("Localizable", "settings.connection_section.activate_server") }
      /// Add Server
      public static var addServer: String { return L10n.tr("Localizable", "settings.connection_section.add_server") }
      /// When connecting via %@, the External URL will not be used. You do not need to configure one unless you want to disable it.
      public static func cloudLinkOverridesExternal(_ p1: Any) -> String {
        return L10n.tr("Localizable", "settings.connection_section.cloud_link_overrides_external", String(describing: p1))
      }
      /// Details
      public static var details: String { return L10n.tr("Localizable", "settings.connection_section.details") }
      /// Connection
      public static var header: String { return L10n.tr("Localizable", "settings.connection_section.header") }
      /// Directly connect to the Home Assistant server for push notifications when on internal SSIDs.
      public static var localPushDescription: String { return L10n.tr("Localizable", "settings.connection_section.local_push_description") }
      /// Make default
      public static var makeDefault: String { return L10n.tr("Localizable", "settings.connection_section.make_default") }
      /// Open
      public static var openServer: String { return L10n.tr("Localizable", "settings.connection_section.open_server") }
      /// Update server information
      public static var refreshServer: String { return L10n.tr("Localizable", "settings.connection_section.refresh_server") }
      /// Server Details
      public static var serverDetailsTitle: String { return L10n.tr("Localizable", "settings.connection_section.server_details_title") }
      /// Home Assistant %@
      public static func serverVersionFooter(_ p1: Any) -> String {
        return L10n.tr("Localizable", "settings.connection_section.server_version_footer", String(describing: p1))
      }
      /// Servers
      public static var servers: String { return L10n.tr("Localizable", "settings.connection_section.servers") }
      /// Servers
      public static var serversHeader: String { return L10n.tr("Localizable", "settings.connection_section.servers_header") }
      /// Drag to reorder your servers. The one at the top is used as the default server.
      public static var serversReorderFooter: String { return L10n.tr("Localizable", "settings.connection_section.servers_reorder_footer") }
      /// Two servers share the same ID
      public static var sharedInstanceIdWarning: String { return L10n.tr("Localizable", "settings.connection_section.shared_instance_id_warning") }
      /// Sync
      public static var syncServer: String { return L10n.tr("Localizable", "settings.connection_section.sync_server") }
      /// Troubleshooting
      public static var troubleshooting: String { return L10n.tr("Localizable", "settings.connection_section.troubleshooting") }
      public enum AlwaysFallbackInternal {
        /// Enabling this with an unsecure URL (http) may compromise your security on public networks.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.always_fallback_internal.footer") }
        /// Always fallback to internal URL
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.always_fallback_internal.title") }
        public enum Confirmation {
          /// If you have an unsecure connection this can expose your authentication token on public networks.
          public static var message: String { return L10n.tr("Localizable", "settings.connection_section.always_fallback_internal.confirmation.message") }
          /// Are you sure?
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.always_fallback_internal.confirmation.title") }
        }
      }
      public enum ClientCertificate {
        /// Certificate expired
        public static var expired: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.expired") }
        /// Expires %@
        public static func expiresAt(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.connection_section.client_certificate.expires_at", String(describing: p1))
        }
        /// Import a PKCS#12 (.p12) certificate for mutual TLS authentication. Required when your Home Assistant server requires client certificates.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.footer") }
        /// Client Certificate
        public static var header: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.header") }
        /// Import Certificate
        public static var `import`: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.import") }
        /// Importing...
        public static var importing: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.importing") }
        /// Not configured
        public static var notConfigured: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.not_configured") }
        /// Remove Certificate
        public static var remove: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.remove") }
        public enum ImportError {
          /// Import Failed
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.import_error.title") }
        }
        public enum PasswordPrompt {
          /// Import
          public static var importButton: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.password_prompt.import_button") }
          /// Enter the password for the certificate file
          public static var message: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.password_prompt.message") }
          /// Password
          public static var placeholder: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.password_prompt.placeholder") }
          /// Certificate Password
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.password_prompt.title") }
        }
        public enum RemoveConfirmation {
          /// The certificate will be removed from the device. You will need to import it again to use mTLS authentication.
          public static var message: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.remove_confirmation.message") }
          /// Remove
          public static var remove: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.remove_confirmation.remove") }
          /// Remove Certificate?
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.client_certificate.remove_confirmation.title") }
        }
      }
      public enum Cloudhook {
        /// Treat this URL as sensitive. Anyone with it can send requests to this mobile app webhook.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.cloudhook.footer") }
        /// Cloudhook
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.cloudhook.title") }
        public enum CheckReachability {
          /// Reachable
          public static var reachable: String { return L10n.tr("Localizable", "settings.connection_section.cloudhook.check_reachability.reachable") }
          /// Reachable (HTTP %li)
          public static func reachableStatusCode(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings.connection_section.cloudhook.check_reachability.reachable_status_code", p1)
          }
          /// Result
          public static var result: String { return L10n.tr("Localizable", "settings.connection_section.cloudhook.check_reachability.result") }
          /// Check reachability
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.cloudhook.check_reachability.title") }
          /// Unreachable: %@
          public static func unreachable(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings.connection_section.cloudhook.check_reachability.unreachable", String(describing: p1))
          }
        }
        public enum Status {
          /// Not configured
          public static var notConfigured: String { return L10n.tr("Localizable", "settings.connection_section.cloudhook.status.not_configured") }
        }
      }
      public enum ConnectionAccessSecurityLevel {
        /// Protects your internal URL when you are not at home.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.connection_access_security_level.footer") }
        /// Connection security level
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.connection_access_security_level.title") }
        public enum LessSecure {
          /// Less secure
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.connection_access_security_level.less_secure.title") }
        }
        public enum MostSecure {
          /// Most secure
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.connection_access_security_level.most_secure.title") }
        }
        public enum Undefined {
          /// Not configured
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.connection_access_security_level.undefined.title") }
        }
      }
      public enum DeleteServer {
        /// Are you sure you wish to delete this server?
        public static var message: String { return L10n.tr("Localizable", "settings.connection_section.delete_server.message") }
        /// Deleting Server…
        public static var progress: String { return L10n.tr("Localizable", "settings.connection_section.delete_server.progress") }
        /// Delete Server
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.delete_server.title") }
      }
      public enum Errors {
        /// You cannot remove only available URL.
        public static var cannotRemoveLastUrl: String { return L10n.tr("Localizable", "settings.connection_section.errors.cannot_remove_last_url") }
      }
      public enum ExternalBaseUrl {
        /// Used when this device is away from home.
        public static var headerSubtitle: String { return L10n.tr("Localizable", "settings.connection_section.external_base_url.header_subtitle") }
        /// https://homeassistant.myhouse.com
        public static var placeholder: String { return L10n.tr("Localizable", "settings.connection_section.external_base_url.placeholder") }
        /// External URL
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.external_base_url.title") }
      }
      public enum HomeAssistantCloud {
        /// Home Assistant Cloud
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.home_assistant_cloud.title") }
      }
      public enum HomeNetwork {
        /// Home network
        public static var header: String { return L10n.tr("Localizable", "settings.connection_section.home_network.header") }
      }
      public enum InternalBaseUrl {
        /// Used only while this device is on your home network.
        public static var headerSubtitle: String { return L10n.tr("Localizable", "settings.connection_section.internal_base_url.header_subtitle") }
        /// e.g. http://homeassistant.local:8123/
        public static var placeholder: String { return L10n.tr("Localizable", "settings.connection_section.internal_base_url.placeholder") }
        /// Internal URL
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.internal_base_url.title") }
        public enum RequiresSetup {
          /// Requires setup
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.internal_base_url.requires_setup.title") }
        }
        public enum SsidBssidRequired {
          /// To use internal URL you need to specify your Wifi network name (SSID) or hardware addresses, otherwise the App will always default to external URL.
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.internal_base_url.ssid_bssid_required.title") }
        }
        public enum SsidRequired {
          /// To use internal URL you need to specify your Wifi network name (SSID), otherwise the App will always default to external URL.
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.internal_base_url.ssid_required.title") }
        }
      }
      public enum InternalUrlHardwareAddresses {
        /// Add New Hardware Address
        public static var addNewSsid: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_hardware_addresses.add_new_ssid") }
        /// Internal URL will be used when the primary network interface has a MAC address matching one of these hardware addresses.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_hardware_addresses.footer") }
        /// Hardware Addresses
        public static var header: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_hardware_addresses.header") }
        /// Hardware addresses must look like aa:bb:cc:dd:ee:ff
        public static var invalid: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_hardware_addresses.invalid") }
        /// Network interface addresses
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_hardware_addresses.title") }
      }
      public enum InternalUrlSsids {
        /// Add new SSID
        public static var addNewSsid: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_ssids.add_new_ssid") }
        /// Internal URL will be used when connected to listed SSIDs
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_ssids.footer") }
        /// SSIDs
        public static var header: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_ssids.header") }
        /// MyFunnyNetworkName
        public static var placeholder: String { return L10n.tr("Localizable", "settings.connection_section.internal_url_ssids.placeholder") }
      }
      public enum LocalAccessSecurityLevel {
        /// Local access security
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.local_access_security_level.title") }
        public enum LessSecure {
          /// Less secure
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.local_access_security_level.less_secure.title") }
        }
        public enum MostSecure {
          /// Most secure
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.local_access_security_level.most_secure.title") }
        }
        public enum Undefined {
          /// Not configured
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.local_access_security_level.undefined.title") }
        }
      }
      public enum LocationSendType {
        /// Location Sent
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.location_send_type.title") }
        public enum Setting {
          /// Exact
          public static var exact: String { return L10n.tr("Localizable", "settings.connection_section.location_send_type.setting.exact") }
          /// Never
          public static var never: String { return L10n.tr("Localizable", "settings.connection_section.location_send_type.setting.never") }
          /// Zone only
          public static var zoneOnly: String { return L10n.tr("Localizable", "settings.connection_section.location_send_type.setting.zone_only") }
        }
      }
      public enum NetworkDetectionPermission {
        /// Allow
        public static var allow: String { return L10n.tr("Localizable", "settings.connection_section.network_detection_permission.allow") }
        /// Detecting your home network means reading its Wi-Fi name, which iOS only shares with apps that have location access. The Precise Location switch is what makes the name readable at all, including while you are using the app. The Always option is needed on top of it to keep reading the name while the app is in the background, for sensors and notifications. Tap here to change your settings.
        public static var message: String { return L10n.tr("Localizable", "settings.connection_section.network_detection_permission.message") }
        /// Location access needed
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.network_detection_permission.title") }
      }
      public enum NoBaseUrl {
        /// No URL
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.no_base_url.title") }
      }
      public enum Reauthenticate {
        /// Couldn't re-authenticate
        public static var errorTitle: String { return L10n.tr("Localizable", "settings.connection_section.reauthenticate.error_title") }
        /// Sign in to this server again, for example after changing your password or to use a different user. Your server's URLs and settings stay as they are.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.reauthenticate.footer") }
        /// Re-authenticating…
        public static var progress: String { return L10n.tr("Localizable", "settings.connection_section.reauthenticate.progress") }
        /// Re-authenticate
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.reauthenticate.title") }
        /// Sign in using
        public static var urlPickerTitle: String { return L10n.tr("Localizable", "settings.connection_section.reauthenticate.url_picker_title") }
      }
      public enum RegisterAsNewDevice {
        /// Use this when another device restored from a backup of this one shares its registration, so each gets its own sensors, location and notifications.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.register_as_new_device.footer") }
        /// Registering…
        public static var progress: String { return L10n.tr("Localizable", "settings.connection_section.register_as_new_device.progress") }
        /// This server knows this device as the one its backup came from, so it isn't sent this device's location and sensors. Register as a new device, or replace the old device if this one took its place.
        public static var restoredFooter: String { return L10n.tr("Localizable", "settings.connection_section.register_as_new_device.restored_footer") }
        /// You sign in to this server again and this device gets a registration of its own. The current one stays in Home Assistant for any other device still using it. Remove it there once no device does.
        public static var signInMessage: String { return L10n.tr("Localizable", "settings.connection_section.register_as_new_device.sign_in_message") }
        /// Register as new device
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.register_as_new_device.title") }
      }
      public enum RemoteUiUrl {
        /// Remote UI URL
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.remote_ui_url.title") }
      }
      public enum SensorSendType {
        /// Sensors Sent
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.sensor_send_type.title") }
        public enum Setting {
          /// All
          public static var all: String { return L10n.tr("Localizable", "settings.connection_section.sensor_send_type.setting.all") }
          /// None
          public static var `none`: String { return L10n.tr("Localizable", "settings.connection_section.sensor_send_type.setting.none") }
        }
      }
      public enum UpdateDatabase {
        /// Server information updated
        public static var finished: String { return L10n.tr("Localizable", "settings.connection_section.update_database.finished") }
        public enum Progress {
          /// Updating areas
          public static var areas: String { return L10n.tr("Localizable", "settings.connection_section.update_database.progress.areas") }
          /// Updating calendars
          public static var calendars: String { return L10n.tr("Localizable", "settings.connection_section.update_database.progress.calendars") }
          /// Updating devices
          public static var devices: String { return L10n.tr("Localizable", "settings.connection_section.update_database.progress.devices") }
          /// Updating entities
          public static var entities: String { return L10n.tr("Localizable", "settings.connection_section.update_database.progress.entities") }
        }
      }
      public enum UrlAddress {
        /// Address
        public static var header: String { return L10n.tr("Localizable", "settings.connection_section.url_address.header") }
      }
      public enum UrlsHowItWorks {
        /// Your Home Assistant can be reached in two ways: directly on your home network, or over the internet. The app picks one for every request, and the choice can change as you move.
        public static var intro: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.intro") }
        /// Understand Internal vs External URLs
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.title") }
        public enum Active {
          /// In use right now
          public static var header: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.active.header") }
          /// No URL can be used with the current settings
          public static var `none`: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.active.none") }
        }
        public enum Away {
          /// When no listed network matches, the Home Assistant Cloud URL is used if cloud is turned on, and the external URL otherwise.
          public static var body: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.away.body") }
          /// When no listed network matches, the %@ URL is used if it is turned on, and the external URL otherwise.
          public static func bodyLink(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.away.body_link", String(describing: p1))
          }
          /// Anywhere else
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.away.title") }
        }
        public enum Background {
          /// Sensor updates, notification actions and local push keep running with the app closed. In the background iOS only shares the network name when location access is set to Always rather than While Using the App, so without it your home network goes unrecognised and these connect the same way they do when you are away.
          public static var body: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.background.body") }
          /// While the app is in the background
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.background.title") }
        }
        public enum Criteria {
          /// Location access is set to Always
          public static var alwaysLocation: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.always_location") }
          /// The Precise Location switch is needed whenever the Wi-Fi name is read. The Always option only adds the background, so without it the internal URL is still used while the app is open. When your network cannot be matched, the app falls back as described above.
          public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.footer") }
          /// At least one hardware address listed
          public static var hardwareAddresses: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.hardware_addresses") }
          /// On this device
          public static var header: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.header") }
          /// Internal URL is set
          public static var internalUrl: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.internal_url") }
          /// Connected to a listed network
          public static var listedNetwork: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.listed_network") }
          /// Met
          public static var met: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.met") }
          /// Not met
          public static var notMet: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.not_met") }
          /// Precise Location switch is on
          public static var preciseLocation: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.precise_location") }
          /// At least one Wi-Fi network listed
          public static var ssids: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.criteria.ssids") }
        }
        public enum Foreground {
          /// You get home and open the app. The Wi-Fi name is read right then, it matches a listed network, and the dashboard loads over the internal URL. This already needs the Precise Location switch turned on: with it off iOS hands out an approximate position and never the network name, so the app stays on the external URL even at home.
          public static var body: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.foreground.body") }
          /// While you are using the app
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.foreground.title") }
        }
        public enum Home {
          /// When this device is connected to one of the Wi-Fi networks you listed for this Home Assistant, the internal URL is used. On Mac, a listed hardware address does the same.
          public static var body: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.home.body") }
          /// On your home network
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.home.title") }
        }
        public enum SecurityLevel {
          /// This only decides what happens when the internal URL is the only URL this Home Assistant has and it is not HTTPS. Most secure leaves it unused away from your listed networks, so the app does not connect at all from elsewhere. Less secure lets it be used anywhere. Not configured behaves like Less secure until you choose, and an HTTPS internal URL is used either way.
          public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.urls_how_it_works.security_level.footer") }
        }
      }
      public enum ValidateError {
        /// Edit URL
        public static var editUrl: String { return L10n.tr("Localizable", "settings.connection_section.validate_error.edit_url") }
        /// Error Saving URL
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.validate_error.title") }
        /// Use Anyway
        public static var useAnyway: String { return L10n.tr("Localizable", "settings.connection_section.validate_error.use_anyway") }
      }
      public enum Webhook {
        /// The app sends sensor, location and other updates to this webhook. Home Assistant Cloud provides a cloudhook, which is used whenever you are away from home. Without it, the app builds the webhook URL from the internal, remote or external URL of this server instead.
        public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.webhook.footer") }
        /// The app sends sensor, location and other updates to this webhook. %@ provides a cloudhook, which is used whenever you are away from home. Without it, the app builds the webhook URL from the internal, remote or external URL of this server instead.
        public static func footerLink(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.connection_section.webhook.footer_link", String(describing: p1))
        }
        /// In use
        public static var inUse: String { return L10n.tr("Localizable", "settings.connection_section.webhook.in_use") }
        /// Webhook
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.webhook.title") }
        public enum Active {
          /// Currently used
          public static var title: String { return L10n.tr("Localizable", "settings.connection_section.webhook.active.title") }
          /// No URL available
          public static var unavailable: String { return L10n.tr("Localizable", "settings.connection_section.webhook.active.unavailable") }
        }
        public enum Endpoints {
          /// Treat these URLs as sensitive. Anyone with them can send requests to this mobile app webhook.
          public static var footer: String { return L10n.tr("Localizable", "settings.connection_section.webhook.endpoints.footer") }
        }
      }
      public enum Websocket {
        /// WebSocket
        public static var title: String { return L10n.tr("Localizable", "settings.connection_section.websocket.title") }
        public enum Status {
          /// Authenticating
          public static var authenticating: String { return L10n.tr("Localizable", "settings.connection_section.websocket.status.authenticating") }
          /// Connected
          public static var connected: String { return L10n.tr("Localizable", "settings.connection_section.websocket.status.connected") }
          /// Connecting
          public static var connecting: String { return L10n.tr("Localizable", "settings.connection_section.websocket.status.connecting") }
          public enum Disconnected {
            /// Error: %1$@
            public static func error(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.connection_section.websocket.status.disconnected.error", String(describing: p1))
            }
            /// Next Retry: %1$@
            public static func nextRetry(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.connection_section.websocket.status.disconnected.next_retry", String(describing: p1))
            }
            /// Retry Count: %1$li
            public static func retryCount(_ p1: Int) -> String {
              return L10n.tr("Localizable", "settings.connection_section.websocket.status.disconnected.retry_count", p1)
            }
            /// Disconnected
            public static var title: String { return L10n.tr("Localizable", "settings.connection_section.websocket.status.disconnected.title") }
          }
          public enum Rejected {
            /// Rejected
            public static var title: String { return L10n.tr("Localizable", "settings.connection_section.websocket.status.rejected.title") }
          }
        }
      }
    }
    public enum DatabaseExplorer {
      /// +%li more fields
      public static func moreFields(_ p1: Int) -> String {
        return L10n.tr("Localizable", "settings.database_explorer.more_fields", p1)
      }
      /// No entries found
      public static var noEntries: String { return L10n.tr("Localizable", "settings.database_explorer.no_entries") }
      /// Row Details
      public static var rowDetail: String { return L10n.tr("Localizable", "settings.database_explorer.row_detail") }
      /// Database Explorer
      public static var title: String { return L10n.tr("Localizable", "settings.database_explorer.title") }
    }
    public enum Debugging {
      /// Debugging
      public static var title: String { return L10n.tr("Localizable", "settings.debugging.title") }
      public enum CachedEntityData {
        /// Delete cached entity data?
        public static var alertTitle: String { return L10n.tr("Localizable", "settings.debugging.cached_entity_data.alert_title") }
        /// Delete Entity Data
        public static var deleteButton: String { return L10n.tr("Localizable", "settings.debugging.cached_entity_data.delete_button") }
        /// Removes the app's cached Home Assistant entity records. They will be recreated as the app syncs again.
        public static var message: String { return L10n.tr("Localizable", "settings.debugging.cached_entity_data.message") }
        /// Delete cached entity data
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.cached_entity_data.title") }
      }
      public enum Calendars {
        /// All-day
        public static var allDay: String { return L10n.tr("Localizable", "settings.debugging.calendars.all_day") }
        /// %li calendars
        public static func countD(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings.debugging.calendars.count_%d", p1)
        }
        /// Entity ID
        public static var entityId: String { return L10n.tr("Localizable", "settings.debugging.calendars.entity_id") }
        /// No events on this day
        public static var noEvents: String { return L10n.tr("Localizable", "settings.debugging.calendars.no_events") }
        /// Could not fetch calendars from Home Assistant
        public static var refreshFailed: String { return L10n.tr("Localizable", "settings.debugging.calendars.refresh_failed") }
        /// Calendars
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.calendars.title") }
        public enum Empty {
          /// Pull down to fetch the calendars from Home Assistant.
          public static var subtitle: String { return L10n.tr("Localizable", "settings.debugging.calendars.empty.subtitle") }
          /// No calendars stored
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.calendars.empty.title") }
        }
        public enum ServerSelection {
          /// Select server
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.calendars.server_selection.title") }
        }
        public enum SupportedFeatures {
          /// Create events
          public static var create: String { return L10n.tr("Localizable", "settings.debugging.calendars.supported_features.create") }
          /// Delete events
          public static var delete: String { return L10n.tr("Localizable", "settings.debugging.calendars.supported_features.delete") }
          /// Supported features
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.calendars.supported_features.title") }
          /// Update events
          public static var update: String { return L10n.tr("Localizable", "settings.debugging.calendars.supported_features.update") }
        }
      }
      public enum ClearAllowedTags {
        /// Clear approved NFC tags?
        public static var alertTitle: String { return L10n.tr("Localizable", "settings.debugging.clear_allowed_tags.alert_title") }
        /// Clear Tags
        public static var clearButton: String { return L10n.tr("Localizable", "settings.debugging.clear_allowed_tags.clear_button") }
        /// Removes all NFC tags that this app has approved. You will need to approve those tags again before using them.
        public static var message: String { return L10n.tr("Localizable", "settings.debugging.clear_allowed_tags.message") }
        /// Clear approved NFC tags
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.clear_allowed_tags.title") }
      }
      public enum ClearWebCache {
        /// Clear web view cache?
        public static var alertTitle: String { return L10n.tr("Localizable", "settings.debugging.clear_web_cache.alert_title") }
        /// Clear Cache
        public static var clearButton: String { return L10n.tr("Localizable", "settings.debugging.clear_web_cache.clear_button") }
        /// Clears cached web content for the Home Assistant frontend. Frontend resources will be reloaded as needed.
        public static var message: String { return L10n.tr("Localizable", "settings.debugging.clear_web_cache.message") }
        /// Clear web view cache
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.clear_web_cache.title") }
      }
      public enum ComponentsLibrary {
        /// Components Library
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.components_library.title") }
      }
      public enum ConfigurationTransfer {
        /// Import/Export configuration
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.title") }
        public enum Actions {
          /// The export is a plain JSON file you can inspect before sharing it. Importing replaces every category listed above and cannot be undone.
          public static var footer: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.actions.footer") }
        }
        public enum Category {
          public enum AppQuickActions {
            /// Shortcuts offered when the app icon is long pressed.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.app_quick_actions.explanation") }
            /// App quick actions
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.app_quick_actions.title") }
          }
          public enum AppSettings {
            /// Gestures, page zoom, full screen, location sources, privacy choices, notification and web view options, and the selected app icon.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.app_settings.explanation") }
            /// App settings
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.app_settings.title") }
          }
          public enum CarplayConfiguration {
            /// Quick access items shown on the CarPlay screen.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.carplay_configuration.explanation") }
            /// CarPlay configuration
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.carplay_configuration.title") }
          }
          public enum CustomWidgets {
            /// Widgets built in the widget editor, with their items.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.custom_widgets.explanation") }
            /// Custom widgets
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.custom_widgets.title") }
          }
          public enum Kiosk {
            /// Kiosk dashboard, screensaver and lock options.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.kiosk.explanation") }
            /// Kiosk mode
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.kiosk.title") }
          }
          public enum MacToolbar {
            /// Entities you added to the Mac window toolbar.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.mac_toolbar.explanation") }
            /// Mac toolbar items
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.mac_toolbar.title") }
          }
          public enum NfcTags {
            /// NFC tags this app has been allowed to read.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.nfc_tags.explanation") }
            /// Approved NFC tags
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.nfc_tags.title") }
          }
          public enum NotificationCategories {
            /// Actionable notification categories and their actions.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.notification_categories.explanation") }
            /// Notification categories
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.notification_categories.title") }
          }
          public enum NotificationSnoozeActions {
            /// Snooze durations offered on notifications.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.notification_snooze_actions.explanation") }
            /// Notification snooze actions
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.notification_snooze_actions.title") }
          }
          public enum RemindersSync {
            /// Pairings between Apple Reminders lists and to-do entities.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.reminders_sync.explanation") }
            /// Reminders sync
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.reminders_sync.title") }
          }
          public enum WatchComplications {
            /// Complications configured for the Apple Watch face.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.watch_complications.explanation") }
            /// Watch complications
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.watch_complications.title") }
          }
          public enum WatchConfiguration {
            /// Items and Assist options shown on the Apple Watch.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.watch_configuration.explanation") }
            /// Apple Watch configuration
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.category.watch_configuration.title") }
          }
        }
        public enum Contents {
          /// Everything above is written into a single JSON file. The counts show what is configured on this device right now.
          public static var footer: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.contents.footer") }
          /// Included in the export
          public static var header: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.contents.header") }
        }
        public enum Error {
          /// This is not a full configuration export. Single feature export files are imported from their own settings screen.
          public static var notAConfigurationFile: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.error.not_a_configuration_file") }
          /// Configuration transfer failed
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.error.title") }
          /// Select a JSON configuration export file.
          public static var unsupportedFile: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.error.unsupported_file") }
          /// This file was created by a newer version of the app and cannot be imported.
          public static var unsupportedSchema: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.error.unsupported_schema") }
        }
        public enum Excluded {
          /// Cached entities, areas, panels and registries
          public static var cachedData: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.excluded.cached_data") }
          /// Servers, access tokens and keychain items
          public static var credentials: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.excluded.credentials") }
          /// Logs, client events and location history
          public static var diagnostics: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.excluded.diagnostics") }
          /// Sign in to your servers on the other device before importing: configuration pointing at a server that is missing there is dropped during the import.
          public static var footer: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.excluded.footer") }
          /// Never included
          public static var header: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.excluded.header") }
        }
        public enum Export {
          /// Export
          public static var button: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.export.button") }
        }
        public enum Header {
          /// Save everything you configured in this app to one file, or restore it from one.
          public static var subtitle: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.header.subtitle") }
          /// Configuration
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.header.title") }
        }
        public enum Import {
          /// Import
          public static var button: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.button") }
          public enum Confirmation {
            /// Replace configuration
            public static var button: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.confirmation.button") }
            /// This file contains no configuration.
            public static var emptyFile: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.confirmation.empty_file") }
            /// %1$@ contains:
            /// %2$@
            /// 
            /// Importing replaces every category listed on this screen, including app settings. This cannot be undone.
            public static func message(_ p1: Any, _ p2: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.confirmation.message", String(describing: p1), String(describing: p2))
            }
            /// Replace this app's configuration?
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.confirmation.title") }
          }
          public enum Progress {
            /// Importing configuration
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.progress.title") }
          }
          public enum Success {
            /// Imported %li item(s).
            public static func message(_ p1: Int) -> String {
              return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.success.message", p1)
            }
            /// Configuration imported
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.import.success.title") }
          }
        }
        public enum State {
          /// Included
          public static var included: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.state.included") }
          /// %li item(s)
          public static func itemCount(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings.debugging.configuration_transfer.state.item_count", p1)
          }
          /// Not configured
          public static var notConfigured: String { return L10n.tr("Localizable", "settings.debugging.configuration_transfer.state.not_configured") }
        }
      }
      public enum CriticalSection {
        /// Make sure you are aware that these operations cannot be reverted.
        public static var footer: String { return L10n.tr("Localizable", "settings.debugging.critical_section.footer") }
      }
      public enum DatabaseTransfer {
        /// Imports replace local %@ and remove imported server references that do not exist in this app.
        public static func footer(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.database_transfer.footer", String(describing: p1))
        }
        /// Database Import/Export
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.title") }
        public enum Error {
          /// Database transfer failed
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.error.title") }
          /// Select a Home Assistant feature export file.
          public static var unsupportedFeatureFile: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.error.unsupported_feature_file") }
          /// Select a JSON export file.
          public static var unsupportedFile: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.error.unsupported_file") }
          /// This file contains %@. Import it from %@ settings instead.
          public static func wrongFeatureFile(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Localizable", "settings.debugging.database_transfer.error.wrong_feature_file", String(describing: p1), String(describing: p2))
          }
        }
        public enum Export {
          /// Export
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.export.title") }
          public enum Confirmation {
            /// Export
            public static var button: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.export.confirmation.button") }
            /// Export %@ to a JSON file.
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.export.confirmation.message", String(describing: p1))
            }
            /// Export %@?
            public static func title(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.export.confirmation.title", String(describing: p1))
            }
          }
          public enum Progress {
            /// Exporting %@
            public static func title(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.export.progress.title", String(describing: p1))
            }
          }
          public enum Success {
            /// %@ export file is ready to share.
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.export.success.message", String(describing: p1))
            }
            /// Export ready
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.export.success.title") }
          }
        }
        public enum Import {
          /// Import
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.import.title") }
          public enum Confirmation {
            /// Import
            public static var button: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.import.confirmation.button") }
            /// This replaces local %@ with the selected export file.
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.import.confirmation.message", String(describing: p1))
            }
            /// Import %@?
            public static func title(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.import.confirmation.title", String(describing: p1))
            }
          }
          public enum Progress {
            /// Importing %@
            public static func title(_ p1: Any) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.import.progress.title", String(describing: p1))
            }
          }
          public enum Success {
            /// Imported %li record(s).
            public static func message(_ p1: Int) -> String {
              return L10n.tr("Localizable", "settings.debugging.database_transfer.import.success.message", p1)
            }
            /// Import complete
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.import.success.title") }
          }
        }
        public enum Part {
          /// app quick actions
          public static var appIconShortcuts: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.part.app_icon_shortcuts") }
          /// CarPlay configuration
          public static var carplayConfiguration: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.part.carplay_configuration") }
          /// complications
          public static var complications: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.part.complications") }
          /// custom widgets
          public static var customWidgets: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.part.custom_widgets") }
          /// watch configuration
          public static var watchConfiguration: String { return L10n.tr("Localizable", "settings.debugging.database_transfer.part.watch_configuration") }
        }
      }
      public enum DeleteKeychain {
        /// yyyy-MM-dd
        public static var datePlaceholder: String { return L10n.tr("Localizable", "settings.debugging.delete_keychain.date_placeholder") }
        /// Delete
        public static var deleteButton: String { return L10n.tr("Localizable", "settings.debugging.delete_keychain.delete_button") }
        /// Enter today's date as %@ to continue.
        public static func invalidDateFormat(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.delete_keychain.invalid_date_format", String(describing: p1))
        }
        /// Type today's date (%@) to permanently delete all app keychain data.
        public static func messageFormat(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.delete_keychain.message_format", String(describing: p1))
        }
        /// Delete keychain completely
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.delete_keychain.title") }
      }
      public enum DeleteSavedCredentials {
        /// Delete saved credentials?
        public static var alertTitle: String { return L10n.tr("Localizable", "settings.debugging.delete_saved_credentials.alert_title") }
        /// Delete Credentials
        public static var deleteButton: String { return L10n.tr("Localizable", "settings.debugging.delete_saved_credentials.delete_button") }
        /// Removes saved credentials and keychain items for this app. Type %@ to confirm.
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.delete_saved_credentials.message", String(describing: p1))
        }
        /// Delete saved credentials
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.delete_saved_credentials.title") }
      }
      public enum Header {
        /// Let's fix that 🐞
        public static var subtitle: String { return L10n.tr("Localizable", "settings.debugging.header.subtitle") }
        /// Debug
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.header.title") }
      }
      public enum HoldPrivateWebrtcCandidates {
        /// Hold back private WebRTC candidates when remote
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.hold_private_webrtc_candidates.title") }
      }
      public enum KeychainExplorer {
        /// Access group
        public static var accessGroupLabel: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.access_group_label") }
        /// Accessibility
        public static var accessibilityLabel: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.accessibility_label") }
        /// Account
        public static var accountLabel: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.account_label") }
        /// Base64: %@
        public static func base64Prefix(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.keychain_explorer.base64_prefix", String(describing: p1))
        }
        /// %lld bytes
        public static func bytesFormat(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings.debugging.keychain_explorer.bytes_format", p1)
        }
        /// No generic password items were found in the app keychain.
        public static var emptyState: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.empty_state") }
        /// %lld item(s)
        public static func itemCountFormat(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings.debugging.keychain_explorer.item_count_format", p1)
        }
        /// Failed to load keychain items: %@
        public static func loadErrorFormat(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.keychain_explorer.load_error_format", String(describing: p1))
        }
        /// Metadata
        public static var metadataSection: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.metadata_section") }
        /// Keychain explorer
        public static var navigationTitle: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.navigation_title") }
        /// None
        public static var noneValue: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.none_value") }
        /// Keychain query failed with status %li
        public static func queryErrorFormat(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings.debugging.keychain_explorer.query_error_format", p1)
        }
        /// Service
        public static var serviceLabel: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.service_label") }
        /// Size
        public static var sizeLabel: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.size_label") }
        /// Keychain explorer
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.title") }
        /// Unknown
        public static var unknownValue: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.unknown_value") }
        /// Value
        public static var valueSection: String { return L10n.tr("Localizable", "settings.debugging.keychain_explorer.value_section") }
      }
      public enum KeychainRestartRequired {
        /// The app needs to restart to finish deleting keychain data.
        public static var message: String { return L10n.tr("Localizable", "settings.debugging.keychain_restart_required.message") }
        /// App restart required
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.keychain_restart_required.title") }
      }
      public enum ManageStorage {
        /// Delete %@
        public static func deleteAccessibilityLabel(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.debugging.manage_storage.delete_accessibility_label_%@", String(describing: p1))
        }
        /// Stored inside the app database
        public static var insideAppDatabase: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.inside_app_database") }
        /// See what this app is storing on your device, and clear out anything it can rebuild.
        public static var subtitle: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.subtitle") }
        /// Manage Storage
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.title") }
        public enum Category {
          public enum AppData {
            /// What you configured, and what the app cannot rebuild on its own.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.app_data.explanation") }
            /// App data
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.app_data.title") }
          }
          public enum Caches {
            /// Copies of server data kept so the app can draw something before it finishes syncing.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.caches.explanation") }
            /// Caches
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.caches.title") }
          }
          public enum Downloads {
            /// Files the app saved out of the frontend.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.downloads.explanation") }
            /// Downloads
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.downloads.title") }
          }
          public enum Logs {
            /// Records kept only so the debugging screens have something to show.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.logs.explanation") }
            /// Logs and diagnostics
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.logs.title") }
          }
          public enum Temporary {
            /// Scratch space the system may also clear on its own.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.temporary.explanation") }
            /// Temporary
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.temporary.title") }
          }
          public enum WebContent {
            /// What the web view stored while showing the Home Assistant frontend.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.web_content.explanation") }
            /// Web content
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.category.web_content.title") }
          }
        }
        public enum Confirm {
          /// Delete
          public static var deleteButton: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.confirm.delete_button") }
          /// Delete %@?
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings.debugging.manage_storage.confirm.title_%@", String(describing: p1))
          }
        }
        public enum Empty {
          /// Nothing matches this filter.
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.empty.title") }
        }
        public enum Filter {
          /// All categories
          public static var allCategories: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.filter.all_categories") }
          /// Category
          public static var category: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.filter.category") }
          /// Only what can be deleted
          public static var onlyRemovable: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.filter.only_removable") }
          /// Sort and filter
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.filter.title") }
        }
        public enum Item {
          public enum AppDatabase {
            /// The servers you signed in to, plus the Apple Watch, CarPlay, widget and notification setups you built by hand.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.app_database.explanation") }
            /// App database
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.app_database.title") }
          }
          public enum AppPreferences {
            /// Every switch, picker and preference in this app.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.app_preferences.explanation") }
            /// App settings
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.app_preferences.title") }
          }
          public enum CachedCalendarEvents {
            /// Calendar events kept so widgets can still draw something when a fetch fails.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.cached_calendar_events.explanation") }
            /// Cached calendar events
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.cached_calendar_events.title") }
          }
          public enum CachedEntities {
            /// Entity, device and registry records mirrored from your servers. They are fetched again on the next sync.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.cached_entities.explanation") }
            /// Cached entity data
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.cached_entities.title") }
          }
          public enum ClientEventLog {
            /// The events listed on the event log screen.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.client_event_log.explanation") }
            /// Client event log
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.client_event_log.title") }
          }
          public enum DiskCache {
            /// Profile pictures downloaded for your Home Assistant account. They are fetched again when needed.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.disk_cache.explanation") }
            /// Profile picture cache
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.disk_cache.title") }
          }
          public enum Downloads {
            /// Files downloaded from the frontend.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.downloads.explanation") }
            /// Downloads
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.downloads.title") }
          }
          public enum FrontendAssetCache {
            /// Scripts, styles and images the web view stored for the frontend. They download again on the next load.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.frontend_asset_cache.explanation") }
            /// Frontend asset cache
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.frontend_asset_cache.title") }
          }
          public enum LegacyRealmStore {
            /// The old store zones, notification categories and complications are imported from. It is only kept until that import has run.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.legacy_realm_store.explanation") }
            /// Leftover data from an older version of the app. Nothing uses it anymore.
            public static var leftoverExplanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.legacy_realm_store.leftover_explanation") }
            /// Legacy database
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.legacy_realm_store.title") }
          }
          public enum LocationHistory {
            /// Recorded location updates and their errors, shown on the location history screen.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.location_history.explanation") }
            /// Location history
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.location_history.title") }
          }
          public enum LogFiles {
            /// Rotating app logs, the same ones the export button above shares.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.log_files.explanation") }
            /// Log files
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.log_files.title") }
          }
          public enum NetworkResponseCache {
            /// Responses the system cached for the app's own network requests.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.network_response_cache.explanation") }
            /// Network response cache
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.network_response_cache.title") }
          }
          public enum NotificationHistory {
            /// Recent notifications kept for the notification debugging screen.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.notification_history.explanation") }
            /// Notification history
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.notification_history.title") }
          }
          public enum NotificationIconCache {
            /// Sender images the app downloaded to show on notifications. They are fetched again when needed.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.notification_icon_cache.explanation") }
            /// Notification icon cache
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.notification_icon_cache.title") }
          }
          public enum NotificationSounds {
            /// Sound files you imported for notifications.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.notification_sounds.explanation") }
            /// Notification sounds
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.notification_sounds.title") }
          }
          public enum TemporaryFiles {
            /// Scratch files left behind by uploads, exports and attachment downloads.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.temporary_files.explanation") }
            /// Temporary files
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.temporary_files.title") }
          }
          public enum WatchItemCache {
            /// Names and icons the Apple Watch shows for the items you configured.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.watch_item_cache.explanation") }
            /// Apple Watch item cache
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.watch_item_cache.title") }
          }
          public enum WebsiteData {
            /// Cookies, local storage and databases the frontend keeps in the web view. The app signs in with its own token, so clearing this only resets browser-side preferences.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.website_data.explanation") }
            /// Website data
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.website_data.title") }
          }
          public enum WidgetCache {
            /// The last state each widget rendered, so a widget can draw before its refresh finishes.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.widget_cache.explanation") }
            /// Widget cache
            public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.item.widget_cache.title") }
          }
        }
        public enum Protection {
          public enum EssentialAppData {
            /// Kept: deleting this would sign you out and lose everything you configured.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.protection.essential_app_data.explanation") }
          }
          public enum HoldsProtectedData {
            /// Kept: on this device this folder also holds data the app cannot rebuild.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.protection.holds_protected_data.explanation") }
          }
          public enum OutsideAppControl {
            /// Kept: this is your own Downloads folder, which holds files this app did not create.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.protection.outside_app_control.explanation") }
          }
          public enum PendingMigration {
            /// Kept: records in here have not been imported into the app database yet.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.protection.pending_migration.explanation") }
          }
          public enum UserProvidedContent {
            /// Kept: you added these files yourself and the app cannot get them back.
            public static var explanation: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.protection.user_provided_content.explanation") }
          }
        }
        public enum Sort {
          /// Largest first
          public static var largestFirst: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.sort.largest_first") }
          /// Name
          public static var name: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.sort.name") }
          /// Smallest first
          public static var smallestFirst: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.sort.smallest_first") }
          /// Sort
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.sort.title") }
        }
        public enum Summary {
          /// Protected rows are the ones the app cannot rebuild: the database holding your servers and setups, files you added yourself, and anything still waiting to be imported. Everything else is a copy the app makes again when it needs it.
          public static var footer: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.summary.footer") }
          /// Protected items
          public static var protected: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.summary.protected") }
          /// Protected rows are the ones the app cannot rebuild: the database holding your servers and setups, and files you added yourself. Everything else is a copy the app makes again when it needs it.
          public static var protectedFooter: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.summary.protected_footer") }
          /// Can be freed
          public static var reclaimable: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.summary.reclaimable") }
          /// Total used
          public static var total: String { return L10n.tr("Localizable", "settings.debugging.manage_storage.summary.total") }
        }
      }
      public enum MediaPlayback {
        /// Select which frontend media types require a user action before playback.
        public static var footer: String { return L10n.tr("Localizable", "settings.debugging.media_playback.footer") }
        /// WKWebView Media Playback
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.media_playback.title") }
        public enum RestartRequired {
          /// Force close and reopen the app for this change to take effect.
          public static var message: String { return L10n.tr("Localizable", "settings.debugging.media_playback.restart_required.message") }
          /// Force close required
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.media_playback.restart_required.title") }
        }
      }
      public enum NotifyLocalPushStateChanges {
        /// Notify when local push connects or disconnects
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.notify_local_push_state_changes.title") }
      }
      public enum ReceiveDebugNotifications {
        /// Receive debug notifications
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.receive_debug_notifications.title") }
      }
      public enum RegionEnterMaximumFuzzDistance {
        /// Zone enter accuracy fuzz limit
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.region_enter_maximum_fuzz_distance.title") }
      }
      public enum ResetApp {
        /// Delete all app data?
        public static var alertTitle: String { return L10n.tr("Localizable", "settings.debugging.reset_app.alert_title") }
        /// Deleted all app data from debug settings
        public static var clientEvent: String { return L10n.tr("Localizable", "settings.debugging.reset_app.client_event") }
        /// Delete App Data
        public static var deleteButton: String { return L10n.tr("Localizable", "settings.debugging.reset_app.delete_button") }
        /// Removes servers, tokens, settings, and local app data from this device. This cannot be undone.
        public static var message: String { return L10n.tr("Localizable", "settings.debugging.reset_app.message") }
        /// Delete all app data
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.reset_app.title") }
        public enum Toast {
          /// Clearing local databases and caches
          public static var clearingDatabases: String { return L10n.tr("Localizable", "settings.debugging.reset_app.toast.clearing_databases") }
          /// Disconnecting %@
          public static func disconnecting(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings.debugging.reset_app.toast.disconnecting", String(describing: p1))
          }
          /// Finishing reset
          public static var finishing: String { return L10n.tr("Localizable", "settings.debugging.reset_app.toast.finishing") }
          /// Preparing reset
          public static var preparing: String { return L10n.tr("Localizable", "settings.debugging.reset_app.toast.preparing") }
          /// %@ %li%%
          public static func progress(_ p1: Any, _ p2: Int) -> String {
            return L10n.tr("Localizable", "settings.debugging.reset_app.toast.progress", String(describing: p1), p2)
          }
          /// Removing saved servers
          public static var removingServers: String { return L10n.tr("Localizable", "settings.debugging.reset_app.toast.removing_servers") }
          /// Resetting push registration
          public static var resettingPushRegistration: String { return L10n.tr("Localizable", "settings.debugging.reset_app.toast.resetting_push_registration") }
          /// Revoking token for %@
          public static func revokingToken(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings.debugging.reset_app.toast.revoking_token", String(describing: p1))
          }
          /// Deleting app data
          public static var title: String { return L10n.tr("Localizable", "settings.debugging.reset_app.toast.title") }
        }
      }
      public enum ShakeDisclaimer {
        /// Now when you shake the app you can access debug features.
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.shake_disclaimer.title") }
      }
      public enum ShakeDisclaimerOptional {
        /// Shake the App to open debug
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.shake_disclaimer_optional.title") }
      }
      public enum ShowCameraStreamTypeBadge {
        /// Show camera stream type badge
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.show_camera_stream_type_badge.title") }
      }
      public enum SimulateRestoredDevice {
        /// Simulate a restore from another device?
        public static var alertTitle: String { return L10n.tr("Localizable", "settings.debugging.simulate_restored_device.alert_title") }
        /// Simulate Restore
        public static var confirmButton: String { return L10n.tr("Localizable", "settings.debugging.simulate_restored_device.confirm_button") }
        /// Marks every server as registered by another device, as if this app's data had been restored from a backup of another phone. The next time the app comes to the foreground, it asks whether to keep those registrations or set this device up as a new one. Nothing is sent to your servers until you choose.
        public static var message: String { return L10n.tr("Localizable", "settings.debugging.simulate_restored_device.message") }
        /// Simulate restore from another device
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.simulate_restored_device.title") }
      }
      public enum Thread {
        /// Check what Thread credentials are inside Apple Keychain, you can also import in Home Assistant or delete from Keychain.
        public static var footer: String { return L10n.tr("Localizable", "settings.debugging.thread.footer") }
      }
      public enum WebViewEmptyStateTimeout {
        /// Web view empty state timeout
        public static var title: String { return L10n.tr("Localizable", "settings.debugging.web_view_empty_state_timeout.title") }
      }
    }
    public enum DetailsSection {
      public enum LocationSettingsRow {
        /// Location
        public static var title: String { return L10n.tr("Localizable", "settings.details_section.location_settings_row.title") }
      }
      public enum NotificationSettingsRow {
        /// Notifications
        public static var title: String { return L10n.tr("Localizable", "settings.details_section.notification_settings_row.title") }
      }
      public enum WatchRow {
        /// Apple Watch
        public static var title: String { return L10n.tr("Localizable", "settings.details_section.watch_row.title") }
      }
      public enum WatchRowComplications {
        /// Complications
        public static var title: String { return L10n.tr("Localizable", "settings.details_section.watch_row_complications.title") }
      }
      public enum WatchRowConfiguration {
        /// Configuration
        public static var title: String { return L10n.tr("Localizable", "settings.details_section.watch_row_configuration.title") }
      }
    }
    public enum Developer {
      /// Don't use these if you don't know what you are doing!
      public static var footer: String { return L10n.tr("Localizable", "settings.developer.footer") }
      /// Developer
      public static var header: String { return L10n.tr("Localizable", "settings.developer.header") }
      public enum AnnoyingBackgroundNotifications {
        /// Annoying Background Info
        public static var title: String { return L10n.tr("Localizable", "settings.developer.annoying_background_notifications.title") }
      }
      public enum CameraNotification {
        /// Show camera notification content extension
        public static var title: String { return L10n.tr("Localizable", "settings.developer.camera_notification.title") }
        public enum Notification {
          /// Expand this to show the camera content extension
          public static var body: String { return L10n.tr("Localizable", "settings.developer.camera_notification.notification.body") }
        }
      }
      public enum ClearAllowedTags {
        /// Clear approved tags
        public static var title: String { return L10n.tr("Localizable", "settings.developer.clear_allowed_tags.title") }
        public enum Complete {
          /// Approved tags cleared
          public static var title: String { return L10n.tr("Localizable", "settings.developer.clear_allowed_tags.complete.title") }
        }
      }
      public enum CopyRealm {
        /// Copy Realm from app group to Documents
        public static var title: String { return L10n.tr("Localizable", "settings.developer.copy_realm.title") }
        public enum Alert {
          /// Copied Realm from %@ to %@
          public static func message(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Localizable", "settings.developer.copy_realm.alert.message", String(describing: p1), String(describing: p2))
          }
          /// Copied Realm
          public static var title: String { return L10n.tr("Localizable", "settings.developer.copy_realm.alert.title") }
        }
      }
      public enum CrashlyticsTest {
        public enum Fatal {
          /// Test Crashlytics Fatal Error
          public static var title: String { return L10n.tr("Localizable", "settings.developer.crashlytics_test.fatal.title") }
          public enum Notification {
            /// NOTE: This will not work if the debugger is connected! When you press OK, the app will crash. You must then re-open the app and wait up to 5 minutes for the crash to appear in the console
            public static var body: String { return L10n.tr("Localizable", "settings.developer.crashlytics_test.fatal.notification.body") }
            /// About to crash
            public static var title: String { return L10n.tr("Localizable", "settings.developer.crashlytics_test.fatal.notification.title") }
          }
        }
        public enum NonFatal {
          /// Test Crashlytics Non-Fatal Error
          public static var title: String { return L10n.tr("Localizable", "settings.developer.crashlytics_test.non_fatal.title") }
          public enum Notification {
            /// When you press OK, a non-fatal error will be sent to Crashlytics. It may take up to 5 minutes to appear in the console.
            public static var body: String { return L10n.tr("Localizable", "settings.developer.crashlytics_test.non_fatal.notification.body") }
            /// About to submit a non-fatal error
            public static var title: String { return L10n.tr("Localizable", "settings.developer.crashlytics_test.non_fatal.notification.title") }
          }
        }
      }
      public enum DebugStrings {
        /// Debug strings
        public static var title: String { return L10n.tr("Localizable", "settings.developer.debug_strings.title") }
      }
      public enum ExportLogFiles {
        /// Export log files
        public static var title: String { return L10n.tr("Localizable", "settings.developer.export_log_files.title") }
      }
      public enum MapNotification {
        /// Show map notification content extension
        public static var title: String { return L10n.tr("Localizable", "settings.developer.map_notification.title") }
        public enum Notification {
          /// Expand this to show the map content extension
          public static var body: String { return L10n.tr("Localizable", "settings.developer.map_notification.notification.body") }
        }
      }
      public enum MockThreadCredentialsSharing {
        /// Simulator Thread Credentials Sharing
        public static var title: String { return L10n.tr("Localizable", "settings.developer.mock_thread_credentials_sharing.title") }
      }
      public enum ShowLogFiles {
        /// Show log files in Finder
        public static var title: String { return L10n.tr("Localizable", "settings.developer.show_log_files.title") }
      }
      public enum SimulateSecurityAlert {
        /// This is a simulated security alert. Real alerts ask you to update Home Assistant when a vulnerability affects your version.
        public static var message: String { return L10n.tr("Localizable", "settings.developer.simulate_security_alert.message") }
        /// Simulate security alert
        public static var title: String { return L10n.tr("Localizable", "settings.developer.simulate_security_alert.title") }
      }
      public enum SyncWatchContext {
        /// Sync Watch Context
        public static var title: String { return L10n.tr("Localizable", "settings.developer.sync_watch_context.title") }
      }
      public enum WebViewBelowStatusBar {
        /// Always draw web view below status bar
        public static var title: String { return L10n.tr("Localizable", "settings.developer.web_view_below_status_bar.title") }
      }
    }
    public enum EventLog {
      /// Event Log
      public static var title: String { return L10n.tr("Localizable", "settings.event_log.title") }
    }
    public enum Greetings {
      /// Greetings
      public static var title: String { return L10n.tr("Localizable", "settings.greetings.title") }
      public enum Flight {
        /// Shows a friendly greeting when the app detects you're on a flight, based on in-flight Wi-Fi networks, your speed, and your altitude.
        public static var footer: String { return L10n.tr("Localizable", "settings.greetings.flight.footer") }
        /// Flight
        public static var title: String { return L10n.tr("Localizable", "settings.greetings.flight.title") }
      }
    }
    public enum LocationHistory {
      /// No Location History
      public static var empty: String { return L10n.tr("Localizable", "settings.location_history.empty") }
      /// Location History
      public static var title: String { return L10n.tr("Localizable", "settings.location_history.title") }
      public enum Detail {
        /// The purple circle is your location and its accuracy. Blue circles are your zones. You are inside a zone if the purple circle overlaps a blue circle. Orange circles are additional regions used for sub-100 m zones.
        public static var explanation: String { return L10n.tr("Localizable", "settings.location_history.detail.explanation") }
      }
    }
    public enum MacToolbar {
      /// You haven't added any entities to the toolbar yet.
      public static var emptyState: String { return L10n.tr("Localizable", "settings.mac_toolbar.empty_state") }
      /// Entities you added to the window toolbar for quick access.
      public static var headerSubtitle: String { return L10n.tr("Localizable", "settings.mac_toolbar.header_subtitle") }
      /// Remove
      public static var remove: String { return L10n.tr("Localizable", "settings.mac_toolbar.remove") }
      /// Remove %@
      public static func removeAccessibilityLabel(_ p1: Any) -> String {
        return L10n.tr("Localizable", "settings.mac_toolbar.remove_accessibility_label", String(describing: p1))
      }
      /// Toolbar
      public static var title: String { return L10n.tr("Localizable", "settings.mac_toolbar.title") }
      public enum EntitiesSection {
        /// Added entities
        public static var header: String { return L10n.tr("Localizable", "settings.mac_toolbar.entities_section.header") }
      }
      public enum HowToAdd {
        /// To add an entity, open its more info dialog in Home Assistant, select the "Add to" button, then choose "Mac Toolbar".
        public static var body: String { return L10n.tr("Localizable", "settings.mac_toolbar.how_to_add.body") }
        /// Adding entities
        public static var header: String { return L10n.tr("Localizable", "settings.mac_toolbar.how_to_add.header") }
      }
      public enum RemoveConfirmation {
        /// Remove "%@" from the toolbar?
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.mac_toolbar.remove_confirmation.title", String(describing: p1))
        }
      }
    }
    public enum NavigationBar {
      /// Settings
      public static var title: String { return L10n.tr("Localizable", "settings.navigation_bar.title") }
      public enum AboutButton {
        /// About
        public static var title: String { return L10n.tr("Localizable", "settings.navigation_bar.about_button.title") }
      }
    }
    public enum RemindersSync {
      /// Reminders Sync
      public static var title: String { return L10n.tr("Localizable", "settings.reminders_sync.title") }
    }
    public enum ResetSection {
      public enum ResetAlert {
        /// Your settings will be reset and this device will be unregistered from push notifications as well as removed from your Home Assistant configuration.
        public static var message: String { return L10n.tr("Localizable", "settings.reset_section.reset_alert.message") }
        /// Reset
        public static var title: String { return L10n.tr("Localizable", "settings.reset_section.reset_alert.title") }
      }
      public enum ResetApp {
        /// Reset App (Remove servers and data)
        public static var title: String { return L10n.tr("Localizable", "settings.reset_section.reset_app.title") }
      }
      public enum ResetRow {
        /// Reset
        public static var title: String { return L10n.tr("Localizable", "settings.reset_section.reset_row.title") }
      }
      public enum ResetWebCache {
        /// Reset frontend cache
        public static var title: String { return L10n.tr("Localizable", "settings.reset_section.reset_web_cache.title") }
      }
    }
    public enum Search {
      /// Search settings
      public static var prompt: String { return L10n.tr("Localizable", "settings.search.prompt") }
      public enum NoResults {
        /// Check the spelling or try a different search.
        public static var subtitle: String { return L10n.tr("Localizable", "settings.search.no_results.subtitle") }
        /// No results for “%@”
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.search.no_results.title", String(describing: p1))
        }
      }
    }
    public enum SearchKeywords {
      /// security, vulnerability, advisory, warning, notice
      public static var alerts: String { return L10n.tr("Localizable", "settings.search_keywords.alerts") }
      /// quick actions, home screen, long press, launcher
      public static var appIconShortcuts: String { return L10n.tr("Localizable", "settings.search_keywords.app_icon_shortcuts") }
      /// experimental, beta, labs, features, testflight, sidebar
      public static var appLabs: String { return L10n.tr("Localizable", "settings.search_keywords.app_labs") }
      /// car, vehicle, driving, dashboard
      public static var carPlay: String { return L10n.tr("Localizable", "settings.search_keywords.car_play") }
      /// watch face, apple watch, glance
      public static var complications: String { return L10n.tr("Localizable", "settings.search_keywords.complications") }
      /// logs, diagnostics, export, database, troubleshooting, reset
      public static var debugging: String { return L10n.tr("Localizable", "settings.search_keywords.debugging") }
      /// focus filter, do not disturb, sleep, work, driving, personal
      public static var focus: String { return L10n.tr("Localizable", "settings.search_keywords.focus") }
      /// appearance, theme, app icon, browser, links, display, launch
      public static var general: String { return L10n.tr("Localizable", "settings.search_keywords.general") }
      /// swipe, tap, navigation, shortcuts
      public static var gestures: String { return L10n.tr("Localizable", "settings.search_keywords.gestures") }
      /// flight, airplane, plane, travel, welcome
      public static var greetings: String { return L10n.tr("Localizable", "settings.search_keywords.greetings") }
      /// documentation, support, guide, companion
      public static var help: String { return L10n.tr("Localizable", "settings.search_keywords.help") }
      /// wall mount, tablet, screen, always on, auto lock
      public static var kiosk: String { return L10n.tr("Localizable", "settings.search_keywords.kiosk") }
      /// dynamic island, lock screen, timers
      public static var liveActivities: String { return L10n.tr("Localizable", "settings.search_keywords.live_activities") }
      /// gps, zones, tracking, presence, background updates
      public static var location: String { return L10n.tr("Localizable", "settings.search_keywords.location") }
      /// menu bar, entities, mac, desktop
      public static var macToolbar: String { return L10n.tr("Localizable", "settings.search_keywords.mac_toolbar") }
      /// tags, stickers, scan, automation
      public static var nfc: String { return L10n.tr("Localizable", "settings.search_keywords.nfc") }
      /// push, alerts, sounds, badge, critical, categories
      public static var notifications: String { return L10n.tr("Localizable", "settings.search_keywords.notifications") }
      /// permissions, access, camera, microphone, location, bluetooth, notifications, motion, speech, focus
      public static var permissions: String { return L10n.tr("Localizable", "settings.search_keywords.permissions") }
      /// analytics, crash reports, data collection, consent
      public static var privacy: String { return L10n.tr("Localizable", "settings.search_keywords.privacy") }
      /// reminders, todo, to-do, tasks, lists, shopping list, sync
      public static var remindersSync: String { return L10n.tr("Localizable", "settings.search_keywords.reminders_sync") }
      /// battery, motion, pedometer, focus, device data
      public static var sensors: String { return L10n.tr("Localizable", "settings.search_keywords.sensors") }
      /// connection, url, account, instance, add server
      public static var servers: String { return L10n.tr("Localizable", "settings.search_keywords.servers") }
      /// siri, shortcuts, spotlight, voice, assistant
      public static var siri: String { return L10n.tr("Localizable", "settings.search_keywords.siri") }
      /// wyoming, speech, voice, assist, speech to text, text to speech, stt, tts, microphone, dictation
      public static var voiceToolsServer: String { return L10n.tr("Localizable", "settings.search_keywords.voice_tools_server") }
      /// apple watch, watchos, configuration
      public static var watch: String { return L10n.tr("Localizable", "settings.search_keywords.watch") }
      /// home screen, lock screen, custom widgets
      public static var widgets: String { return L10n.tr("Localizable", "settings.search_keywords.widgets") }
    }
    public enum Sections {
      public enum CustomizeExperience {
        /// Customize your experience
        public static var header: String { return L10n.tr("Localizable", "settings.sections.customize_experience.header") }
      }
      public enum HelpSupport {
        /// Help & support
        public static var header: String { return L10n.tr("Localizable", "settings.sections.help_support.header") }
      }
      public enum OtherDevices {
        /// Apple Watch & CarPlay
        public static var header: String { return L10n.tr("Localizable", "settings.sections.other_devices.header") }
      }
      public enum PrivacySecurity {
        /// Privacy & security
        public static var header: String { return L10n.tr("Localizable", "settings.sections.privacy_security.header") }
      }
      public enum QuickAccess {
        /// Quick access
        public static var header: String { return L10n.tr("Localizable", "settings.sections.quick_access.header") }
      }
      public enum ShareFromDevice {
        /// Share from this device
        public static var header: String { return L10n.tr("Localizable", "settings.sections.share_from_device.header") }
      }
      public enum StayInformed {
        /// Stay informed
        public static var header: String { return L10n.tr("Localizable", "settings.sections.stay_informed.header") }
      }
    }
    public enum ServerSelect {
      /// Server
      public static var title: String { return L10n.tr("Localizable", "settings.server_select.title") }
    }
    public enum ServerSwitching {
      /// Switched to %@
      public static func switchedToast(_ p1: Any) -> String {
        return L10n.tr("Localizable", "settings.server_switching.switched_toast", String(describing: p1))
      }
      /// Server Switching
      public static var title: String { return L10n.tr("Localizable", "settings.server_switching.title") }
      public enum AutomaticSwitching {
        /// Automatic switching
        public static var title: String { return L10n.tr("Localizable", "settings.server_switching.automatic_switching.title") }
      }
      public enum ByLocation {
        /// When you open the app, it checks whether you are at one of your homes, either connected to its Wi-Fi network or inside its Home zone. If that home belongs to another server, that server is opened automatically. Checks happen only on this device while the app is in use, and your location is never stored.
        public static var footer: String { return L10n.tr("Localizable", "settings.server_switching.by_location.footer") }
        /// Switch Server by Location
        public static var title: String { return L10n.tr("Localizable", "settings.server_switching.by_location.title") }
      }
      public enum ClosestServer {
        /// Closest Server
        public static var title: String { return L10n.tr("Localizable", "settings.server_switching.closest_server.title") }
        public enum Source {
          public enum Location {
            /// Based on your current location
            public static var accessibilityLabel: String { return L10n.tr("Localizable", "settings.server_switching.closest_server.source.location.accessibility_label") }
            /// Location
            public static var title: String { return L10n.tr("Localizable", "settings.server_switching.closest_server.source.location.title") }
          }
          public enum Network {
            /// Based on the Wi-Fi network you are connected to
            public static var accessibilityLabel: String { return L10n.tr("Localizable", "settings.server_switching.closest_server.source.network.accessibility_label") }
            /// Wi-Fi network
            public static var title: String { return L10n.tr("Localizable", "settings.server_switching.closest_server.source.network.title") }
          }
        }
      }
      public enum HowItWorks {
        /// With multiple homes, the app can figure out which server matters right now and switch to it for you. Walk into your second home and its dashboard is already there.
        public static var intro: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.intro") }
        /// How it works?
        public static var title: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.title") }
        public enum Location {
          /// Otherwise, your location is compared with each server's Home zone, and the nearest one is considered closest.
          public static var body: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.location.body") }
          /// Then your location
          public static var title: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.location.title") }
        }
        public enum Privacy {
          /// Network and location checks happen only on this device, only while the app is in use. Your location is never stored or shared.
          public static var body: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.privacy.body") }
          /// Your privacy
          public static var title: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.privacy.title") }
        }
        public enum Switching {
          /// When you open the app at another server's home, on its Wi-Fi network or inside its Home zone, that server is opened automatically. The server you are viewing always wins when homes overlap. If you switch manually, your choice is respected until you leave or stop using the app for a while.
          public static var body: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.switching.body") }
          /// Automatic switching
          public static var title: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.switching.title") }
        }
        public enum Wifi {
          /// If this device is connected to a Wi-Fi network that belongs to one of your servers, that server is considered closest. No location check is needed.
          public static var body: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.wifi.body") }
          /// Home network first
          public static var title: String { return L10n.tr("Localizable", "settings.server_switching.how_it_works.wifi.title") }
        }
      }
    }
    public enum Siri {
      /// Choose which servers Siri can use
      public static var subtitle: String { return L10n.tr("Localizable", "settings.siri.subtitle") }
      /// Siri
      public static var title: String { return L10n.tr("Localizable", "settings.siri.title") }
      public enum Configure {
        /// None
        public static var defaultNone: String { return L10n.tr("Localizable", "settings.siri.configure.default_none") }
        /// Default
        public static var defaultTitle: String { return L10n.tr("Localizable", "settings.siri.configure.default_title") }
        /// Reload from Home Assistant
        public static var reload: String { return L10n.tr("Localizable", "settings.siri.configure.reload") }
        public enum Calendars {
          /// No calendars stored
          public static var empty: String { return L10n.tr("Localizable", "settings.siri.configure.calendars.empty") }
          /// Siri only offers the calendars switched on. The default calendar is used when you don't name one.
          public static var footer: String { return L10n.tr("Localizable", "settings.siri.configure.calendars.footer") }
          /// Calendars
          public static var header: String { return L10n.tr("Localizable", "settings.siri.configure.calendars.header") }
        }
        public enum Lists {
          /// No to-do lists stored
          public static var empty: String { return L10n.tr("Localizable", "settings.siri.configure.lists.empty") }
          /// Siri only offers the to-do lists switched on. Reminders go to the default list when you don't name one.
          public static var footer: String { return L10n.tr("Localizable", "settings.siri.configure.lists.footer") }
          /// To-do lists
          public static var header: String { return L10n.tr("Localizable", "settings.siri.configure.lists.header") }
        }
      }
      public enum Servers {
        /// Configure
        public static var configure: String { return L10n.tr("Localizable", "settings.siri.servers.configure") }
        /// No servers yet
        public static var empty: String { return L10n.tr("Localizable", "settings.siri.servers.empty") }
        /// Turning a server off removes its entities from Siri, from Spotlight search, and from the Shortcuts app. Shortcuts you already built with those entities will stop finding them. Widgets and controls are not affected.
        public static var footer: String { return L10n.tr("Localizable", "settings.siri.servers.footer") }
        /// Servers
        public static var header: String { return L10n.tr("Localizable", "settings.siri.servers.header") }
      }
    }
    public enum StatusSection {
      /// Status
      public static var header: String { return L10n.tr("Localizable", "settings.status_section.header") }
      public enum LocationNameRow {
        /// My Home Assistant
        public static var placeholder: String { return L10n.tr("Localizable", "settings.status_section.location_name_row.placeholder") }
        /// Name
        public static var title: String { return L10n.tr("Localizable", "settings.status_section.location_name_row.title") }
      }
      public enum VersionRow {
        /// 0.92.0
        public static var placeholder: String { return L10n.tr("Localizable", "settings.status_section.version_row.placeholder") }
        /// Version
        public static var title: String { return L10n.tr("Localizable", "settings.status_section.version_row.title") }
      }
    }
    public enum TemplateEdit {
      /// Edit Template
      public static var title: String { return L10n.tr("Localizable", "settings.template_edit.title") }
    }
    public enum TestFlightCommunication {
      /// Beta Tester Updates
      public static var title: String { return L10n.tr("Localizable", "settings.test_flight_communication.title") }
    }
    public enum TransferToNewApp {
      /// Transfer to the Open Home Foundation app
      public static var title: String { return L10n.tr("Localizable", "settings.transfer_to_new_app.title") }
    }
    public enum VoiceToolsServer {
      /// Home Assistant can use this device to turn speech into text and text into speech, so a voice pipeline runs on hardware you already own.
      public static var body: String { return L10n.tr("Localizable", "settings.voice_tools_server.body") }
      /// In Home Assistant, add the Wyoming integration and point it at this device, or accept it when it is discovered on your network.
      /// 
      /// The server only answers while the app is open, and stops when you leave it.
      public static var enabledFooter: String { return L10n.tr("Localizable", "settings.voice_tools_server.enabled_footer") }
      /// Speech is recognized and spoken on this device. Only the text and the finished audio travel over your local network.
      public static var footer: String { return L10n.tr("Localizable", "settings.voice_tools_server.footer") }
      /// Port
      public static var port: String { return L10n.tr("Localizable", "settings.voice_tools_server.port") }
      /// Speech recognition permission has not been granted, so this device can only answer text-to-speech requests. Allow it in the Settings app to use speech-to-text too.
      public static var speechPermission: String { return L10n.tr("Localizable", "settings.voice_tools_server.speech_permission") }
      /// Status
      public static var statusTitle: String { return L10n.tr("Localizable", "settings.voice_tools_server.status_title") }
      /// Voice tools server
      public static var title: String { return L10n.tr("Localizable", "settings.voice_tools_server.title") }
      /// Enable voice tools server
      public static var toggle: String { return L10n.tr("Localizable", "settings.voice_tools_server.toggle") }
      public enum Languages {
        /// This device has no languages available for on-device speech recognition.
        public static var empty: String { return L10n.tr("Localizable", "settings.voice_tools_server.languages.empty") }
        /// Speech in these languages is recognized entirely on this device. A dictation language added in the Settings app appears here once it supports on-device recognition.
        public static var footer: String { return L10n.tr("Localizable", "settings.voice_tools_server.languages.footer") }
        /// Speech-to-text languages
        public static var title: String { return L10n.tr("Localizable", "settings.voice_tools_server.languages.title") }
      }
      public enum OnDevice {
        /// Home Assistant can pick any of these for a voice pipeline that uses this device.
        public static var footer: String { return L10n.tr("Localizable", "settings.voice_tools_server.on_device.footer") }
        /// Available on this device
        public static var header: String { return L10n.tr("Localizable", "settings.voice_tools_server.on_device.header") }
      }
      public enum Status {
        /// Listening on port %@
        public static func running(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.voice_tools_server.status.running", String(describing: p1))
        }
        /// Starting...
        public static var starting: String { return L10n.tr("Localizable", "settings.voice_tools_server.status.starting") }
        /// Stopped
        public static var stopped: String { return L10n.tr("Localizable", "settings.voice_tools_server.status.stopped") }
      }
      public enum Voices {
        /// This device has no text-to-speech voices installed.
        public static var empty: String { return L10n.tr("Localizable", "settings.voice_tools_server.voices.empty") }
        /// Speech is spoken with these voices, all installed on this device. Voices downloaded in the Settings app, under Accessibility, appear here too.
        public static var footer: String { return L10n.tr("Localizable", "settings.voice_tools_server.voices.footer") }
        /// Text-to-speech voices
        public static var title: String { return L10n.tr("Localizable", "settings.voice_tools_server.voices.title") }
      }
    }
    public enum WhatsNew {
      /// What's new?
      public static var title: String { return L10n.tr("Localizable", "settings.whats_new.title") }
    }
    public enum Widgets {
      /// Widgets
      public static var title: String { return L10n.tr("Localizable", "settings.widgets.title") }
      public enum Create {
        /// Create widget
        public static var title: String { return L10n.tr("Localizable", "settings.widgets.create.title") }
        public enum AddItem {
          /// Add item
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.create.add_item.title") }
        }
        public enum Footer {
          /// While the widget preview only displays one widget size, your custom widget will be available on multiple sizes respecting the limit of items per size.
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.create.footer.title") }
        }
        public enum Items {
          /// Items
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.create.items.title") }
        }
        public enum Name {
          /// e.g. Living room favorites
          public static var placeholder: String { return L10n.tr("Localizable", "settings.widgets.create.name.placeholder") }
          /// Name
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.create.name.title") }
        }
        public enum NoItems {
          /// No items
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.create.no_items.title") }
        }
      }
      public enum Custom {
        public enum DeleteAll {
          /// Reset all custom widgets
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.custom.delete_all.title") }
        }
      }
      public enum Select {
        /// Add to Widget
        public static var title: String { return L10n.tr("Localizable", "settings.widgets.select.title") }
        public enum Empty {
          /// Create your first widget to add this entity.
          public static var subtitle: String { return L10n.tr("Localizable", "settings.widgets.select.empty.subtitle") }
          /// No Widgets Yet
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.select.empty.title") }
        }
        public enum Footer {
          /// Select a widget to add this entity to.
          public static var title: String { return L10n.tr("Localizable", "settings.widgets.select.footer.title") }
        }
        public enum ItemCount {
          /// %li items
          public static func title(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings.widgets.select.item_count.title", p1)
          }
        }
      }
      public enum TileActions {
        /// What entity tiles on every widget do when their tap behaviors are left on Default. Entities that can't do the chosen behavior keep their own.
        public static var footer: String { return L10n.tr("Localizable", "settings.widgets.tile_actions.footer") }
        /// Entity tiles
        public static var title: String { return L10n.tr("Localizable", "settings.widgets.tile_actions.title") }
      }
      public enum YourWidgets {
        /// Widgets created here are available in the "%@" widget when you add a widget from the widget gallery.
        public static func footer(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings.widgets.your_widgets.footer", String(describing: p1))
        }
        /// Your widgets
        public static var title: String { return L10n.tr("Localizable", "settings.widgets.your_widgets.title") }
      }
    }
  }

  public enum SettingsDetails {
    /// Learn more
    public static var learnMore: String { return L10n.tr("Localizable", "settings_details.learn_more") }
    public enum Actions {
      /// Actions are used in the Apple Watch app, App Icon Actions, the Today widget and CarPlay.
      public static var footer: String { return L10n.tr("Localizable", "settings_details.actions.footer") }
      /// Actions
      public static var title: String { return L10n.tr("Localizable", "settings_details.actions.title") }
      public enum ActionsSynced {
        /// No Synced Actions
        public static var empty: String { return L10n.tr("Localizable", "settings_details.actions.actions_synced.empty") }
        /// Actions defined in .yaml are not editable on device.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.actions.actions_synced.footer") }
        /// Synced Actions
        public static var header: String { return L10n.tr("Localizable", "settings_details.actions.actions_synced.header") }
      }
      public enum CarPlay {
        public enum Available {
          /// Show in CarPlay
          public static var title: String { return L10n.tr("Localizable", "settings_details.actions.carPlay.available.title") }
        }
      }
      public enum Learn {
        public enum Button {
          /// Introduction to iOS Actions
          public static var title: String { return L10n.tr("Localizable", "settings_details.actions.learn.button.title") }
        }
      }
      public enum Scenes {
        /// No Scenes
        public static var empty: String { return L10n.tr("Localizable", "settings_details.actions.scenes.empty") }
        /// When enabled, Scenes display alongside actions. When performed, they trigger scene changes.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.actions.scenes.footer") }
        /// Select All
        public static var selectAll: String { return L10n.tr("Localizable", "settings_details.actions.scenes.select_all") }
        /// Scene Actions
        public static var title: String { return L10n.tr("Localizable", "settings_details.actions.scenes.title") }
      }
      public enum ServerControlled {
        public enum Update {
          /// Update server Actions
          public static var title: String { return L10n.tr("Localizable", "settings_details.actions.server_controlled.update.title") }
        }
      }
      public enum UseCustomColors {
        /// Use custom colors
        public static var title: String { return L10n.tr("Localizable", "settings_details.actions.use_custom_colors.title") }
      }
      public enum Watch {
        public enum Available {
          /// Show in Watch
          public static var title: String { return L10n.tr("Localizable", "settings_details.actions.watch.available.title") }
        }
      }
    }
    public enum General {
      /// Basic App configuration, App Icon and web page settings.
      public static var body: String { return L10n.tr("Localizable", "settings_details.general.body") }
      /// Basic App configuration and web page settings.
      public static var bodyMac: String { return L10n.tr("Localizable", "settings_details.general.body_mac") }
      /// General
      public static var title: String { return L10n.tr("Localizable", "settings_details.general.title") }
      public enum AppIcon {
        /// App Icon
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.app_icon.title") }
        public enum CurrentSelected {
          /// - Selected
          public static var title: String { return L10n.tr("Localizable", "settings_details.general.app_icon.current_selected.title") }
        }
        public enum Enum {
          /// Beta
          public static var beta: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.beta") }
          /// Black
          public static var black: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.black") }
          /// Blue
          public static var blue: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.blue") }
          /// Caribbean Green
          public static var caribbeanGreen: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.caribbean_green") }
          /// Classic
          public static var classic: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.classic") }
          /// Cornflower Blue
          public static var cornflowerBlue: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.cornflower_blue") }
          /// Crimson
          public static var crimson: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.crimson") }
          /// Dev
          public static var dev: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.dev") }
          /// Electric Violet
          public static var electricViolet: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.electric_violet") }
          /// Fire Orange
          public static var fireOrange: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.fire_orange") }
          /// Green
          public static var green: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.green") }
          /// Old Beta
          public static var oldBeta: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.old_beta") }
          /// Old Dev
          public static var oldDev: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.old_dev") }
          /// Old Release
          public static var oldRelease: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.old_release") }
          /// Orange
          public static var orange: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.orange") }
          /// Pink
          public static var pink: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.pink") }
          /// Pride: Bi
          public static var prideBi: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.pride_bi") }
          /// Pride: Non Binary
          public static var prideNonBinary: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.pride_non_binary") }
          /// Pride: 8-Color
          public static var pridePoc: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.pride_poc") }
          /// Pride: Rainbow
          public static var prideRainbow: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.pride_rainbow") }
          /// Pride: Trans
          public static var prideTrans: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.pride_trans") }
          /// Purple
          public static var purple: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.purple") }
          /// Red
          public static var red: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.red") }
          /// Release
          public static var release: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.release") }
          /// White
          public static var white: String { return L10n.tr("Localizable", "settings_details.general.app_icon.enum.white") }
        }
        public enum Explanation {
          /// Each icon has 3 variants (iOS 18+), default, dark and tinted to react according to the selected iOS home screen style. Some icons are the same in dark mode or handled automatically by iOS.
          public static var title: String { return L10n.tr("Localizable", "settings_details.general.app_icon.explanation.title") }
        }
      }
      public enum DeviceName {
        /// Device Name
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.device_name.title") }
      }
      public enum EdgeToEdge {
        /// Display Home Assistant UI from edge to edge on devices that support it. This is an experimental feature which can be removed at any time and also may cause layout issues.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.general.edge_to_edge.footer") }
        /// Edge to edge display
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.edge_to_edge.title") }
        public enum Enabled {
          /// Enable
          public static var title: String { return L10n.tr("Localizable", "settings_details.general.edge_to_edge.enabled.title") }
        }
      }
      public enum EnhancedWebSecurity {
        /// iOS 27 renders pages loaded over plain HTTP in a hardened, much slower mode, which makes dashboards lag on a local connection. Home Assistant turns that off so your dashboards stay fast. Switch this on to keep Apple's protection instead, at the cost of performance. Serving Home Assistant over HTTPS avoids the trade-off entirely. Takes effect the next time the app starts.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.general.enhanced_web_security.footer") }
        /// Apple Enhanced Web Security
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.enhanced_web_security.title") }
      }
      public enum FullScreen {
        /// Full Screen
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.full_screen.title") }
      }
      public enum LaunchOnLogin {
        /// Launch App on Login
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.launch_on_login.title") }
      }
      public enum Links {
        /// Links
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.links.title") }
      }
      public enum MenuBarText {
        /// Menu Bar Text
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.menu_bar_text.title") }
      }
      public enum OpenInBrowser {
        /// Google Chrome
        public static var chrome: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.chrome") }
        /// System Default
        public static var `default`: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.default") }
        /// Mozilla Firefox
        public static var firefox: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.firefox") }
        /// Mozilla Firefox Focus
        public static var firefoxFocus: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.firefoxFocus") }
        /// Mozilla Firefox Klar
        public static var firefoxKlar: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.firefoxKlar") }
        /// Apple Safari
        public static var safari: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.safari") }
        /// Apple Safari (in app)
        public static var safariInApp: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.safari_in_app") }
        /// Open Links In
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.open_in_browser.title") }
      }
      public enum OpenInPrivateTab {
        /// Open in Private Tab
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.open_in_private_tab.title") }
      }
      public enum Page {
        /// Page
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.page.title") }
      }
      public enum PageZoom {
        /// %@ (Default)
        public static func `default`(_ p1: Any) -> String {
          return L10n.tr("Localizable", "settings_details.general.page_zoom.default", String(describing: p1))
        }
        /// Page Zoom
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.page_zoom.title") }
      }
      public enum PinchToZoom {
        /// Pinch to Zoom
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.pinch_to_zoom.title") }
      }
      public enum RefreshAfterInactive {
        /// Refresh After 5 Min Inactive
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.refresh_after_inactive.title") }
      }
      public enum Restoration {
        /// Remember Last Page
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.restoration.title") }
      }
      public enum Visibility {
        /// Show App In…
        public static var title: String { return L10n.tr("Localizable", "settings_details.general.visibility.title") }
        public enum Options {
          /// Dock
          public static var dock: String { return L10n.tr("Localizable", "settings_details.general.visibility.options.dock") }
          /// Dock and Menu Bar
          public static var dockAndMenuBar: String { return L10n.tr("Localizable", "settings_details.general.visibility.options.dock_and_menu_bar") }
          /// Menu Bar
          public static var menuBar: String { return L10n.tr("Localizable", "settings_details.general.visibility.options.menu_bar") }
        }
      }
    }
    public enum Http {
      public enum Warning {
        /// Unencrypted connections expose your credentials and personal data to potential interception. Always use HTTPS for remote access to protect your privacy and security.
        public static var message: String { return L10n.tr("Localizable", "settings_details.http.warning.message") }
        /// Security Warning
        public static var title: String { return L10n.tr("Localizable", "settings_details.http.warning.title") }
      }
    }
    public enum LegacyActions {
      /// (Legacy) iOS Actions
      public static var title: String { return L10n.tr("Localizable", "settings_details.legacy_actions.title") }
    }
    public enum Location {
      /// Location
      public static var title: String { return L10n.tr("Localizable", "settings_details.location.title") }
      /// Update Location
      public static var updateLocation: String { return L10n.tr("Localizable", "settings_details.location.update_location") }
      public enum BackgroundRefresh {
        /// Disabled
        public static var disabled: String { return L10n.tr("Localizable", "settings_details.location.background_refresh.disabled") }
        /// Enabled
        public static var enabled: String { return L10n.tr("Localizable", "settings_details.location.background_refresh.enabled") }
        /// Background Refresh
        public static var title: String { return L10n.tr("Localizable", "settings_details.location.background_refresh.title") }
      }
      public enum FocusPermission {
        /// Denied
        public static var denied: String { return L10n.tr("Localizable", "settings_details.location.focus_permission.denied") }
        /// Enabled
        public static var enabled: String { return L10n.tr("Localizable", "settings_details.location.focus_permission.enabled") }
        /// Disabled
        public static var needsRequest: String { return L10n.tr("Localizable", "settings_details.location.focus_permission.needs_request") }
        /// Restricted
        public static var restricted: String { return L10n.tr("Localizable", "settings_details.location.focus_permission.restricted") }
      }
      public enum LocationAccuracy {
        /// Full
        public static var full: String { return L10n.tr("Localizable", "settings_details.location.location_accuracy.full") }
        /// Reduced
        public static var reduced: String { return L10n.tr("Localizable", "settings_details.location.location_accuracy.reduced") }
        /// Location Accuracy
        public static var title: String { return L10n.tr("Localizable", "settings_details.location.location_accuracy.title") }
      }
      public enum LocationPermission {
        /// Always
        public static var always: String { return L10n.tr("Localizable", "settings_details.location.location_permission.always") }
        /// Disabled
        public static var needsRequest: String { return L10n.tr("Localizable", "settings_details.location.location_permission.needs_request") }
        /// Never
        public static var never: String { return L10n.tr("Localizable", "settings_details.location.location_permission.never") }
        /// Location Permission
        public static var title: String { return L10n.tr("Localizable", "settings_details.location.location_permission.title") }
        /// While In Use
        public static var whileInUse: String { return L10n.tr("Localizable", "settings_details.location.location_permission.while_in_use") }
      }
      public enum MotionPermission {
        /// Denied
        public static var denied: String { return L10n.tr("Localizable", "settings_details.location.motion_permission.denied") }
        /// Enabled
        public static var enabled: String { return L10n.tr("Localizable", "settings_details.location.motion_permission.enabled") }
        /// Disabled
        public static var needsRequest: String { return L10n.tr("Localizable", "settings_details.location.motion_permission.needs_request") }
        /// Restricted
        public static var restricted: String { return L10n.tr("Localizable", "settings_details.location.motion_permission.restricted") }
        /// Motion Permission
        public static var title: String { return L10n.tr("Localizable", "settings_details.location.motion_permission.title") }
      }
      public enum Notifications {
        /// Location Notifications
        public static var header: String { return L10n.tr("Localizable", "settings_details.location.notifications.header") }
        public enum BackgroundFetch {
          /// Background Fetch Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.background_fetch.title") }
        }
        public enum BeaconEnter {
          /// Enter Zone via iBeacon Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.beacon_enter.title") }
        }
        public enum BeaconExit {
          /// Exit Zone via iBeacon Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.beacon_exit.title") }
        }
        public enum Enter {
          /// Enter Zone Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.enter.title") }
        }
        public enum Exit {
          /// Exit Zone Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.exit.title") }
        }
        public enum LocationChange {
          /// Significant Location Change Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.location_change.title") }
        }
        public enum PushNotification {
          /// Pushed Location Request Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.push_notification.title") }
        }
        public enum UrlScheme {
          /// URL Scheme Location Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.url_scheme.title") }
        }
        public enum XCallbackUrl {
          /// X-Callback-URL Location Notifications
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.notifications.x_callback_url.title") }
        }
      }
      public enum Updates {
        /// Manual location updates can always be triggered
        public static var footer: String { return L10n.tr("Localizable", "settings_details.location.updates.footer") }
        /// Update sources
        public static var header: String { return L10n.tr("Localizable", "settings_details.location.updates.header") }
        public enum Background {
          /// Background fetch
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.updates.background.title") }
        }
        public enum Notification {
          /// Push notification request
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.updates.notification.title") }
        }
        public enum Significant {
          /// Significant location change
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.updates.significant.title") }
        }
        public enum Zone {
          /// Zone enter/exit
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.updates.zone.title") }
        }
      }
      public enum Zones {
        /// To disable location tracking add track_ios: false to each zones settings or under customize.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.location.zones.footer") }
        /// Tracked zones
        public static var header: String { return L10n.tr("Localizable", "settings_details.location.zones.header") }
        public enum Beacon {
          public enum PropNotSet {
            /// Not set
            public static var value: String { return L10n.tr("Localizable", "settings_details.location.zones.beacon.prop_not_set.value") }
          }
        }
        public enum BeaconMajor {
          /// iBeacon Major
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.beacon_major.title") }
        }
        public enum BeaconMinor {
          /// iBeacon Minor
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.beacon_minor.title") }
        }
        public enum BeaconUuid {
          /// iBeacon UUID
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.beacon_uuid.title") }
        }
        public enum Directions {
          /// Get directions
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.directions.title") }
        }
        public enum Distance {
          /// %@ away
          public static func label(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.location.zones.distance.label", String(describing: p1))
          }
        }
        public enum EnterExitTracked {
          /// Enter/exit tracked
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.enter_exit_tracked.title") }
        }
        public enum Filter {
          /// All servers
          public static var allServers: String { return L10n.tr("Localizable", "settings_details.location.zones.filter.all_servers") }
        }
        public enum Location {
          /// Location
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.location.title") }
        }
        public enum Radius {
          /// Radius: %li m
          public static func detail(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings_details.location.zones.radius.detail", p1)
          }
          /// %li m
          public static func label(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings_details.location.zones.radius.label", p1)
          }
          /// Radius
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.radius.title") }
        }
        public enum ShowAll {
          /// Show all
          public static var title: String { return L10n.tr("Localizable", "settings_details.location.zones.show_all.title") }
        }
        public enum TrackingDisabled {
          /// Not tracked
          public static var label: String { return L10n.tr("Localizable", "settings_details.location.zones.tracking_disabled.label") }
        }
        public enum TrackingEnabled {
          /// Tracked
          public static var label: String { return L10n.tr("Localizable", "settings_details.location.zones.tracking_enabled.label") }
        }
      }
    }
    public enum MacNativeFeatures {
      /// This will open Safari instead of the App webview, while keeping the native features such as widgets working.
      public static var footer: String { return L10n.tr("Localizable", "settings_details.mac_native_features.footer") }
      /// Native Features Only (Experimental)
      public static var title: String { return L10n.tr("Localizable", "settings_details.mac_native_features.title") }
    }
    public enum MacOpenInBrowser {
      /// Opens Home Assistant in your default browser instead of the in-app web view, while keeping native features such as widgets working.
      public static var footer: String { return L10n.tr("Localizable", "settings_details.mac_open_in_browser.footer") }
      /// Open Home Assistant UI in browser
      public static var title: String { return L10n.tr("Localizable", "settings_details.mac_open_in_browser.title") }
    }
    public enum Notifications {
      /// Documentation
      public static var documentation: String { return L10n.tr("Localizable", "settings_details.notifications.documentation") }
      /// Use the mobile_app notify service to send notifications to your device.
      public static var info: String { return L10n.tr("Localizable", "settings_details.notifications.info") }
      /// Notifications
      public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.title") }
      public enum BadgeSection {
        public enum AutomaticSetting {
          /// Resets the badge to 0 every time you launch the app.
          public static var description: String { return L10n.tr("Localizable", "settings_details.notifications.badge_section.automatic_setting.description") }
          /// Automatically
          public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.badge_section.automatic_setting.title") }
        }
        public enum Button {
          /// Reset Badge
          public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.badge_section.button.title") }
        }
      }
      public enum Categories {
        /// Categories
        public static var header: String { return L10n.tr("Localizable", "settings_details.notifications.categories.header") }
      }
      public enum CategoriesSynced {
        /// No Synced Categories
        public static var empty: String { return L10n.tr("Localizable", "settings_details.notifications.categories_synced.empty") }
        /// Categories defined in .yaml are not editable on device.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.categories_synced.footer") }
        /// Synced Categories
        public static var header: String { return L10n.tr("Localizable", "settings_details.notifications.categories_synced.header") }
      }
      public enum ForceCloseWarning {
        /// Shows a notification when the app is closed, since closing stops location and sensor updates until you reopen it. Requires notifications permission and location access set to 'Always'.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.force_close_warning.footer") }
        /// Force close warning
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.force_close_warning.title") }
      }
      public enum History {
        /// Clear
        public static var clear: String { return L10n.tr("Localizable", "settings_details.notifications.history.clear") }
        /// No notifications yet
        public static var empty: String { return L10n.tr("Localizable", "settings_details.notifications.history.empty") }
        /// Push notifications received on this device, including local push and remote push.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.history.footer") }
        /// (No content)
        public static var noContent: String { return L10n.tr("Localizable", "settings_details.notifications.history.no_content") }
        /// Remote Live Activities are delivered straight to the system by iOS, so the app never sees them and can't list them here.
        public static var remoteLiveActivityUnavailable: String { return L10n.tr("Localizable", "settings_details.notifications.history.remote_live_activity_unavailable") }
        /// History
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.history.title") }
        public enum ClearConfirm {
          /// This cannot be undone.
          public static var message: String { return L10n.tr("Localizable", "settings_details.notifications.history.clear_confirm.message") }
          /// Are you sure you want to clear the notification history?
          public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.history.clear_confirm.title") }
        }
        public enum Detail {
          /// Copied!
          public static var copied: String { return L10n.tr("Localizable", "settings_details.notifications.history.detail.copied") }
          /// Copy Payload
          public static var copy: String { return L10n.tr("Localizable", "settings_details.notifications.history.detail.copy") }
          /// No payload
          public static var empty: String { return L10n.tr("Localizable", "settings_details.notifications.history.detail.empty") }
          /// Payload
          public static var payload: String { return L10n.tr("Localizable", "settings_details.notifications.history.detail.payload") }
        }
        public enum Kind {
          /// All
          public static var all: String { return L10n.tr("Localizable", "settings_details.notifications.history.kind.all") }
          /// Live Activity (Local)
          public static var liveActivityLocal: String { return L10n.tr("Localizable", "settings_details.notifications.history.kind.live_activity_local") }
          /// Live Activity (Remote)
          public static var liveActivityRemote: String { return L10n.tr("Localizable", "settings_details.notifications.history.kind.live_activity_remote") }
          /// Local
          public static var local: String { return L10n.tr("Localizable", "settings_details.notifications.history.kind.local") }
          /// Remote
          public static var remote: String { return L10n.tr("Localizable", "settings_details.notifications.history.kind.remote") }
        }
      }
      public enum LocalPush {
        /// Local Push
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.local_push.title") }
        public enum Retry {
          /// Retry Local Push
          public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.local_push.retry.title") }
        }
        public enum Status {
          /// Available (%1$@)
          public static func available(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.local_push.status.available", String(describing: p1))
          }
          /// Disabled
          public static var disabled: String { return L10n.tr("Localizable", "settings_details.notifications.local_push.status.disabled") }
          /// Establishing
          public static var establishing: String { return L10n.tr("Localizable", "settings_details.notifications.local_push.status.establishing") }
          /// Unavailable
          public static var unavailable: String { return L10n.tr("Localizable", "settings_details.notifications.local_push.status.unavailable") }
          /// Unsupported
          public static var unsupported: String { return L10n.tr("Localizable", "settings_details.notifications.local_push.status.unsupported") }
        }
      }
      public enum NewCategory {
        /// New Category
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.new_category.title") }
      }
      public enum Permission {
        /// Denied
        public static var disabled: String { return L10n.tr("Localizable", "settings_details.notifications.permission.disabled") }
        /// Enabled
        public static var enabled: String { return L10n.tr("Localizable", "settings_details.notifications.permission.enabled") }
        /// Disabled
        public static var needsRequest: String { return L10n.tr("Localizable", "settings_details.notifications.permission.needs_request") }
        /// Permission
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.permission.title") }
      }
      public enum PromptToOpenUrls {
        /// Confirm before opening URL
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.prompt_to_open_urls.title") }
      }
      public enum PushIdSection {
        /// Push ID
        public static var header: String { return L10n.tr("Localizable", "settings_details.notifications.push_id_section.header") }
        /// Not registered for remote notifications
        public static var notRegistered: String { return L10n.tr("Localizable", "settings_details.notifications.push_id_section.not_registered") }
      }
      public enum RateLimits {
        /// Attempts
        public static var attempts: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.attempts") }
        /// Delivered
        public static var delivered: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.delivered") }
        /// Errors
        public static var errors: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.errors") }
        /// You are allowed 300 push notifications per 24 hours. Rate limits reset at midnight Universal Coordinated Time (UTC).
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.footer") }
        /// You are allowed %u push notifications per 24 hours. Rate limits reset at midnight Universal Coordinated Time (UTC).
        public static func footerWithParam(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings_details.notifications.rate_limits.footer_with_param", p1)
        }
        /// Rate Limits
        public static var header: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.header") }
        /// Resets In
        public static var resetsIn: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.resets_in") }
        /// Total
        public static var total: String { return L10n.tr("Localizable", "settings_details.notifications.rate_limits.total") }
      }
      public enum SnoozeActions {
        /// Quick actions shown on notifications to snooze them for a set amount of time. Snoozing re-shows the notification later.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.footer") }
        /// Snooze Actions
        public static var header: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.header") }
        /// Snoozed notifications reappear with a “↺” prefix in their title.
        public static var prefixFooter: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.prefix_footer") }
        /// Snooze 1 hour
        public static var titleHour: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.title_hour") }
        /// Snooze 1 hour and %li min
        public static func titleHourMinutes(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.title_hour_minutes", p1)
        }
        /// Snooze %li hours
        public static func titleHours(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.title_hours", p1)
        }
        /// Snooze %li hours and %li min
        public static func titleHoursMinutes(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.title_hours_minutes", p1, p2)
        }
        /// Snooze %li min
        public static func titleMinutes(_ p1: Int) -> String {
          return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.title_minutes", p1)
        }
        public enum AddSheet {
          /// A snooze action for this duration already exists.
          public static var duplicateWarning: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.duplicate_warning") }
          /// 1 hour
          public static var durationHour: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.duration_hour") }
          /// 1 hour and %li minutes
          public static func durationHourMinutes(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.duration_hour_minutes", p1)
          }
          /// %li hours
          public static func durationHours(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.duration_hours", p1)
          }
          /// %li hours and %li minutes
          public static func durationHoursMinutes(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.duration_hours_minutes", p1, p2)
          }
          /// %li minutes
          public static func minutesLabel(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.minutes_label", p1)
          }
          /// New Snooze Action
          public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.snooze_actions.add_sheet.title") }
        }
      }
      public enum Sounds {
        /// Bundled
        public static var bundled: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.bundled") }
        /// Built-in, system, or custom sounds can be used with your notifications.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.footer") }
        /// Import custom sound
        public static var importCustom: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.import_custom") }
        /// Import sounds from iTunes File Sharing
        public static var importFileSharing: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.import_file_sharing") }
        /// Add custom sounds to your Sounds folder to use them in notifications. Use their filename as the sound value in the service call.
        public static var importMacInstructions: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.import_mac_instructions") }
        /// Open Folder in Finder
        public static var importMacOpenFolder: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.import_mac_open_folder") }
        /// Import system sounds
        public static var importSystem: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.import_system") }
        /// Imported
        public static var imported: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.imported") }
        /// System
        public static var system: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.system") }
        /// Sounds
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.title") }
        public enum Error {
          /// Can't build ~/Library/Sounds path: %@
          public static func cantBuildLibrarySoundsPath(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.error.cant_build_library_sounds_path", String(describing: p1))
          }
          /// Can't list directory contents: %@
          public static func cantGetDirectoryContents(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.error.cant_get_directory_contents", String(describing: p1))
          }
          /// Can't access file sharing sounds directory: %@
          public static func cantGetFileSharingPath(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.error.cant_get_file_sharing_path", String(describing: p1))
          }
          /// Failed to convert audio to PCM 32 bit 48khz: %@
          public static func conversionFailed(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.error.conversion_failed", String(describing: p1))
          }
          /// Failed to copy file: %@
          public static func copyError(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.error.copy_error", String(describing: p1))
          }
          /// Failed to delete file: %@
          public static func deleteError(_ p1: Any) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.error.delete_error", String(describing: p1))
          }
        }
        public enum ImportedAlert {
          /// %li sounds were imported. Please restart your phone to complete the import.
          public static func message(_ p1: Int) -> String {
            return L10n.tr("Localizable", "settings_details.notifications.sounds.imported_alert.message", p1)
          }
          /// Sounds Imported
          public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.sounds.imported_alert.title") }
        }
      }
      public enum TapActions {
        /// Tapping a notification asks which of its actions to run, instead of only opening the app. iOS otherwise shows those actions only when you press and hold the notification. Notifications that already do something when tapped, such as opening a URL or an entity, are unchanged.
        public static var footer: String { return L10n.tr("Localizable", "settings_details.notifications.tap_actions.footer") }
        /// Show actions when tapped
        public static var title: String { return L10n.tr("Localizable", "settings_details.notifications.tap_actions.title") }
      }
    }
    public enum Privacy {
      /// You are in control of your data.
      public static var body: String { return L10n.tr("Localizable", "settings_details.privacy.body") }
      /// Privacy
      public static var title: String { return L10n.tr("Localizable", "settings_details.privacy.title") }
      public enum Alerts {
        /// Allows checking for important alerts like security vulnerabilities.
        public static var description: String { return L10n.tr("Localizable", "settings_details.privacy.alerts.description") }
        /// Alerts
        public static var title: String { return L10n.tr("Localizable", "settings_details.privacy.alerts.title") }
      }
      public enum Analytics {
        /// Allows collection of basic information about your device and interactions with the app. No user identifiable data is shared, including your Home Assistant URLs and tokens. You must restart the app for changes to this setting to take effect.
        public static var genericDescription: String { return L10n.tr("Localizable", "settings_details.privacy.analytics.generic_description") }
        /// Analytics
        public static var genericTitle: String { return L10n.tr("Localizable", "settings_details.privacy.analytics.generic_title") }
      }
      public enum CrashReporting {
        /// Allows for deeper tracking of crashes and other errors in the app, leading to faster fixes being published. No user identifiable information is sent, other than basic device information. You must restart the app for changes to this setting to take effect.
        public static var description: String { return L10n.tr("Localizable", "settings_details.privacy.crash_reporting.description") }
        /// Crash Reporting
        public static var title: String { return L10n.tr("Localizable", "settings_details.privacy.crash_reporting.title") }
      }
      public enum Messaging {
        /// Firebase Cloud Messaging must be enabled for push notifications to function.
        public static var description: String { return L10n.tr("Localizable", "settings_details.privacy.messaging.description") }
        /// Firebase Cloud Messaging
        public static var title: String { return L10n.tr("Localizable", "settings_details.privacy.messaging.title") }
      }
    }
    public enum Thread {
      /// Thread
      public static var title: String { return L10n.tr("Localizable", "settings_details.thread.title") }
      public enum DeleteCredential {
        public enum Confirmation {
          /// Are you sure you want to delete this credential from your Apple Keychain? This can't be reverted and should only be executed if you know what you're doing.
          public static var title: String { return L10n.tr("Localizable", "settings_details.thread.delete_credential.confirmation.title") }
        }
      }
    }
    public enum Updates {
      public enum CheckForUpdates {
        /// Include Beta Releases
        public static var includeBetas: String { return L10n.tr("Localizable", "settings_details.updates.check_for_updates.include_betas") }
        /// Automatically Check for Updates
        public static var title: String { return L10n.tr("Localizable", "settings_details.updates.check_for_updates.title") }
      }
    }
    public enum Watch {
      /// Apple Watch
      public static var title: String { return L10n.tr("Localizable", "settings_details.watch.title") }
    }
    public enum Widgets {
      public enum ReloadAll {
        /// This will reload all widgets timelines, use this in case your widgets are stuck in a blank state or not updating for some reason.
        public static var description: String { return L10n.tr("Localizable", "settings_details.widgets.reload_all.description") }
        /// Reload all widgets
        public static var title: String { return L10n.tr("Localizable", "settings_details.widgets.reload_all.title") }
      }
    }
  }

  public enum SettingsSensors {
    /// Decide which of your device sensors you want to share with Home Assistant.
    public static var body: String { return L10n.tr("Localizable", "settings_sensors.body") }
    /// Disabled
    public static var disabledStateReplacement: String { return L10n.tr("Localizable", "settings_sensors.disabled_state_replacement") }
    /// Sensors
    public static var title: String { return L10n.tr("Localizable", "settings_sensors.title") }
    public enum Detail {
      /// Attributes
      public static var attributes: String { return L10n.tr("Localizable", "settings_sensors.detail.attributes") }
      /// Configure Focus names
      public static var configureFocusNames: String { return L10n.tr("Localizable", "settings_sensors.detail.configure_focus_names") }
      /// Device Class
      public static var deviceClass: String { return L10n.tr("Localizable", "settings_sensors.detail.device_class") }
      /// Enabled
      public static var enabled: String { return L10n.tr("Localizable", "settings_sensors.detail.enabled") }
      /// Icon
      public static var icon: String { return L10n.tr("Localizable", "settings_sensors.detail.icon") }
      /// State
      public static var state: String { return L10n.tr("Localizable", "settings_sensors.detail.state") }
    }
    public enum FocusPermission {
      /// Focus Permission
      public static var title: String { return L10n.tr("Localizable", "settings_sensors.focus_permission.title") }
    }
    public enum Health {
      /// Apple Health sensors use the existing per-sensor controls below. Health data is read only during normal sensor updates.
      public static var footer: String { return L10n.tr("Localizable", "settings_sensors.health.footer") }
      /// Apple Health
      public static var header: String { return L10n.tr("Localizable", "settings_sensors.health.header") }
      /// Reload Sensors
      public static var reload: String { return L10n.tr("Localizable", "settings_sensors.health.reload") }
      /// Request Apple Health Access
      public static var requestAccess: String { return L10n.tr("Localizable", "settings_sensors.health.request_access") }
      /// Health Data
      public static var status: String { return L10n.tr("Localizable", "settings_sensors.health.status") }
      public enum Category {
        /// Activity
        public static var activity: String { return L10n.tr("Localizable", "settings_sensors.health.category.activity") }
        /// Body Measurements
        public static var body: String { return L10n.tr("Localizable", "settings_sensors.health.category.body") }
        /// Heart
        public static var heart: String { return L10n.tr("Localizable", "settings_sensors.health.category.heart") }
        /// Nutrition
        public static var nutrition: String { return L10n.tr("Localizable", "settings_sensors.health.category.nutrition") }
        /// Respiratory
        public static var respiratory: String { return L10n.tr("Localizable", "settings_sensors.health.category.respiratory") }
        /// Sleep
        public static var sleep: String { return L10n.tr("Localizable", "settings_sensors.health.category.sleep") }
        /// Vitals
        public static var vitals: String { return L10n.tr("Localizable", "settings_sensors.health.category.vitals") }
      }
      public enum Error {
        /// Turn on at least one Apple Health sensor before requesting access.
        public static var noEnabledSensors: String { return L10n.tr("Localizable", "settings_sensors.health.error.no_enabled_sensors") }
        /// Apple Health is not available on this device.
        public static var unavailable: String { return L10n.tr("Localizable", "settings_sensors.health.error.unavailable") }
      }
      public enum Metric {
        public enum InBed {
          /// Apple Watch records sleep stages but not time in bed, so this stays unavailable until a source writes it. Turn on “Track Time in Bed with iPhone” in Health > Sleep > Options, or use a sleep tracking app that records time in bed.
          public static var footer: String { return L10n.tr("Localizable", "settings_sensors.health.metric.in_bed.footer") }
        }
        public enum MoveGoal {
          /// Reported in kilocalories, so this stays unavailable while the Move ring is set to move time.
          public static var footer: String { return L10n.tr("Localizable", "settings_sensors.health.metric.move_goal.footer") }
        }
      }
      public enum Sensors {
        /// Enable all Apple Health sensors
        public static var enableAll: String { return L10n.tr("Localizable", "settings_sensors.health.sensors.enable_all") }
        /// Enable all
        public static var enableAllSection: String { return L10n.tr("Localizable", "settings_sensors.health.sensors.enable_all_section") }
        /// Every Apple Health sensor starts switched off. Only the ones turned on here are read and sent to Home Assistant — request access again after turning more of them on, so Apple Health can grant permission for the new ones.
        public static var footer: String { return L10n.tr("Localizable", "settings_sensors.health.sensors.footer") }
        /// Apple Health Sensors
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.health.sensors.title") }
        public enum EnableAll {
          public enum Confirmation {
            /// Enable All
            public static var confirm: String { return L10n.tr("Localizable", "settings_sensors.health.sensors.enable_all.confirmation.confirm") }
            /// Enable all %li Apple Health sensors? They will all be read and sent to Home Assistant.
            public static func title(_ p1: Int) -> String {
              return L10n.tr("Localizable", "settings_sensors.health.sensors.enable_all.confirmation.title", p1)
            }
          }
        }
      }
      public enum Status {
        /// Available
        public static var available: String { return L10n.tr("Localizable", "settings_sensors.health.status.available") }
        /// Unavailable
        public static var unavailable: String { return L10n.tr("Localizable", "settings_sensors.health.status.unavailable") }
      }
    }
    public enum LastUpdated {
      /// Last Updated %@
      public static func footer(_ p1: Any) -> String {
        return L10n.tr("Localizable", "settings_sensors.last_updated.footer", String(describing: p1))
      }
      /// Last Updated
      public static var `prefix`: String { return L10n.tr("Localizable", "settings_sensors.last_updated.prefix") }
    }
    public enum LoadingError {
      /// Failed to load sensors
      public static var title: String { return L10n.tr("Localizable", "settings_sensors.loading_error.title") }
    }
    public enum PeriodicUpdate {
      /// When enabled, these sensors will update with this frequency while the app is open in the foreground.
      public static var description: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.description") }
      /// This frequency only applies while the app is open on screen. While the app is in the background, iOS decides when it can update sensors.
      public static var descriptionForeground: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.description_foreground") }
      /// This frequency applies while the app is open on screen and whenever Local Push is connected. Otherwise, iOS decides when the app can update sensors in the background.
      public static var descriptionLocalPush: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.description_local_push") }
      /// When enabled, these sensors will update with this frequency while the app is open. Some sensors will update automatically more often.
      public static var descriptionMac: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.description_mac") }
      /// When app is open
      public static var foregroundHeader: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.foreground_header") }
      /// While Local Push is connected, sensors also update at this frequency in the background, which can drain your battery.
      public static var localPushWarning: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.local_push_warning") }
      /// Off
      public static var off: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.off") }
      /// Periodic Update
      public static var title: String { return L10n.tr("Localizable", "settings_sensors.periodic_update.title") }
    }
    public enum Permissions {
      /// Some sensors only report data after you grant the permission they depend on.
      public static var footer: String { return L10n.tr("Localizable", "settings_sensors.permissions.footer") }
      /// Permissions
      public static var header: String { return L10n.tr("Localizable", "settings_sensors.permissions.header") }
      public enum Bluetooth {
        /// Bluetooth
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.bluetooth.title") }
        /// Sets up nearby devices.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.bluetooth.usage") }
      }
      public enum Camera {
        /// Camera
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.camera.title") }
        /// Scans QR codes, barcodes and shows camera stream on Kiosk Mode.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.camera.usage") }
      }
      public enum Focus {
        /// Focus
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.focus.title") }
        /// Reports your Focus status so automations can react to it.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.focus.usage") }
      }
      public enum Health {
        /// Apple Health never tells apps whether reading health data was allowed, so this only shows whether access was already requested.
        public static var footer: String { return L10n.tr("Localizable", "settings_sensors.permissions.health.footer") }
      }
      public enum LocalNetwork {
        /// Local Network
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.local_network.title") }
        /// Discovers and connects to Home Assistant on your local network.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.local_network.usage") }
      }
      public enum Location {
        /// Location
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.location.title") }
        /// Runs location-based automations and reports where your device is.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.location.usage") }
      }
      public enum Microphone {
        /// Microphone
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.microphone.title") }
        /// Lets you talk to Assist with your voice.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.microphone.usage") }
      }
      public enum Motion {
        /// Motion
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.motion.title") }
        /// Reports steps, distance and activity from the motion sensor.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.motion.usage") }
      }
      public enum Notification {
        /// Notifications
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.notification.title") }
        /// Delivers push notifications and actionable alerts from Home Assistant.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.notification.usage") }
      }
      public enum Speech {
        /// Speech Recognition
        public static var title: String { return L10n.tr("Localizable", "settings_sensors.permissions.speech.title") }
        /// Transcribes your voice into Assist commands.
        public static var usage: String { return L10n.tr("Localizable", "settings_sensors.permissions.speech.usage") }
      }
      public enum Status {
        /// Always
        public static var always: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.always") }
        /// Denied
        public static var denied: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.denied") }
        /// Granted
        public static var granted: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.granted") }
        /// Not requested
        public static var notRequested: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.not_requested") }
        /// Requested
        public static var requested: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.requested") }
        /// Restricted
        public static var restricted: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.restricted") }
        /// While in use
        public static var whileInUse: String { return L10n.tr("Localizable", "settings_sensors.permissions.status.while_in_use") }
      }
    }
    public enum Sensors {
      /// Configure
      public static var configure: String { return L10n.tr("Localizable", "settings_sensors.sensors.configure") }
      /// Enable all sensors
      public static var enableAll: String { return L10n.tr("Localizable", "settings_sensors.sensors.enable_all") }
      /// Sensors
      public static var header: String { return L10n.tr("Localizable", "settings_sensors.sensors.header") }
      /// No sensors match your search
      public static var noResults: String { return L10n.tr("Localizable", "settings_sensors.sensors.no_results") }
      /// Search sensors
      public static var searchPrompt: String { return L10n.tr("Localizable", "settings_sensors.sensors.search_prompt") }
      public enum ForegroundOnly {
        /// Only updates while the app is open
        public static var accessibilityLabel: String { return L10n.tr("Localizable", "settings_sensors.sensors.foreground_only.accessibility_label") }
        /// When app is open
        public static var badge: String { return L10n.tr("Localizable", "settings_sensors.sensors.foreground_only.badge") }
      }
      public enum RequiresAppleWatch {
        /// Only reports with a paired Apple Watch
        public static var accessibilityLabel: String { return L10n.tr("Localizable", "settings_sensors.sensors.requires_apple_watch.accessibility_label") }
        /// Requires Apple Watch
        public static var badge: String { return L10n.tr("Localizable", "settings_sensors.sensors.requires_apple_watch.badge") }
      }
      public enum UnavailableOnDevice {
        /// Unavailable on this device
        public static var header: String { return L10n.tr("Localizable", "settings_sensors.sensors.unavailable_on_device.header") }
        /// Unavailable
        public static var state: String { return L10n.tr("Localizable", "settings_sensors.sensors.unavailable_on_device.state") }
      }
    }
    public enum Servers {
      /// Each server receives the sensors you pick for it, so a sensor can report to one and not another.
      public static var footer: String { return L10n.tr("Localizable", "settings_sensors.servers.footer") }
      /// Servers
      public static var header: String { return L10n.tr("Localizable", "settings_sensors.servers.header") }
      /// Search servers
      public static var searchPrompt: String { return L10n.tr("Localizable", "settings_sensors.servers.search_prompt") }
      /// Decide which of your device sensors you want to share with this server.
      public static var serverBody: String { return L10n.tr("Localizable", "settings_sensors.servers.server_body") }
    }
    public enum Settings {
      /// Changes will be applied on the next update.
      public static var footer: String { return L10n.tr("Localizable", "settings_sensors.settings.footer") }
      /// Settings
      public static var header: String { return L10n.tr("Localizable", "settings_sensors.settings.header") }
    }
  }

  public enum ShareExtension {
    /// 'entered' in event
    public static var enteredPlaceholder: String { return L10n.tr("Localizable", "share_extension.entered_placeholder") }
    public enum Error {
      /// Couldn't Send
      public static var title: String { return L10n.tr("Localizable", "share_extension.error.title") }
    }
  }

  public enum ShortcutItem {
    public enum OpenSettings {
      /// Open Settings
      public static var title: String { return L10n.tr("Localizable", "shortcut_item.open_settings.title") }
    }
  }

  public enum TabBar {
    public enum Customize {
      /// Add
      public static var add: String { return L10n.tr("Localizable", "tab_bar.customize.add") }
      /// Hide
      public static var hide: String { return L10n.tr("Localizable", "tab_bar.customize.hide") }
      /// Remove
      public static var remove: String { return L10n.tr("Localizable", "tab_bar.customize.remove") }
      /// Show
      public static var show: String { return L10n.tr("Localizable", "tab_bar.customize.show") }
      /// Tab %li
      public static func tabNumberD(_ p1: Int) -> String {
        return L10n.tr("Localizable", "tab_bar.customize.tab_number_%d", p1)
      }
      /// Customize Tabs
      public static var title: String { return L10n.tr("Localizable", "tab_bar.customize.title") }
      public enum AvailableSection {
        /// Available
        public static var header: String { return L10n.tr("Localizable", "tab_bar.customize.available_section.header") }
      }
      public enum DashboardsSection {
        /// The first four entries are the tabs, the rest are listed in More. Drag to reorder.
        public static var footerFourTabs: String { return L10n.tr("Localizable", "tab_bar.customize.dashboards_section.footer_four_tabs") }
        /// Dashboards
        public static var header: String { return L10n.tr("Localizable", "tab_bar.customize.dashboards_section.header") }
      }
      public enum HiddenSection {
        /// Hidden dashboards do not appear in the tab bar or in More.
        public static var footer: String { return L10n.tr("Localizable", "tab_bar.customize.hidden_section.footer") }
        /// Hidden
        public static var header: String { return L10n.tr("Localizable", "tab_bar.customize.hidden_section.header") }
      }
      public enum TabsSection {
        /// No tabs. Add pages from the list below.
        public static var empty: String { return L10n.tr("Localizable", "tab_bar.customize.tabs_section.empty") }
        /// Up to three pages show as tabs. Drag to reorder.
        public static var footer: String { return L10n.tr("Localizable", "tab_bar.customize.tabs_section.footer") }
        /// Tabs
        public static var header: String { return L10n.tr("Localizable", "tab_bar.customize.tabs_section.header") }
      }
    }
    public enum Item {
      /// Assist
      public static var assist: String { return L10n.tr("Localizable", "tab_bar.item.assist") }
      /// Search
      public static var search: String { return L10n.tr("Localizable", "tab_bar.item.search") }
    }
    public enum More {
      /// App Settings
      public static var appSettings: String { return L10n.tr("Localizable", "tab_bar.more.app_settings") }
      /// Customize
      public static var customize: String { return L10n.tr("Localizable", "tab_bar.more.customize") }
      /// Edit profile
      public static var editProfile: String { return L10n.tr("Localizable", "tab_bar.more.edit_profile") }
      /// Other servers
      public static var otherServers: String { return L10n.tr("Localizable", "tab_bar.more.other_servers") }
      /// More
      public static var title: String { return L10n.tr("Localizable", "tab_bar.more.title") }
    }
  }

  public enum Tags {
    /// Tags
    public static var title: String { return L10n.tr("Localizable", "tags.title") }
    public enum Allowed {
      /// Delete all
      public static var deleteAll: String { return L10n.tr("Localizable", "tags.allowed.delete_all") }
      /// No allowed tags
      public static var empty: String { return L10n.tr("Localizable", "tags.allowed.empty") }
      /// Allowed tags can be sent to Home Assistant without asking for approval each time. Swipe left on a tag to delete it.
      public static var footer: String { return L10n.tr("Localizable", "tags.allowed.footer") }
      /// Allowed tags
      public static var title: String { return L10n.tr("Localizable", "tags.allowed.title") }
      public enum DeleteAll {
        public enum Confirm {
          /// Delete all
          public static var button: String { return L10n.tr("Localizable", "tags.allowed.delete_all.confirm.button") }
          /// Delete all allowed tags?
          public static var title: String { return L10n.tr("Localizable", "tags.allowed.delete_all.confirm.title") }
        }
      }
    }
  }

  public enum TestFlightCommunication {
    /// Beta Tester Update
    public static var badgeTitle: String { return L10n.tr("Localizable", "test_flight_communication.badge_title") }
  }

  public enum Thread {
    public enum ActiveOperationalDataSet {
      /// Active operational data set
      public static var title: String { return L10n.tr("Localizable", "thread.active_operational_data_set.title") }
    }
    public enum BorderAgentId {
      /// Border Agent ID
      public static var title: String { return L10n.tr("Localizable", "thread.border_agent_id.title") }
    }
    public enum Credentials {
      public enum ShareCredentials {
        /// Make sure your are logged in with your iCloud account which is owner of a Home in Apple Home.
        public static var noCredentialsMessage: String { return L10n.tr("Localizable", "thread.credentials.share_credentials.no_credentials_message") }
        /// You don't have credentials to share
        public static var noCredentialsTitle: String { return L10n.tr("Localizable", "thread.credentials.share_credentials.no_credentials_title") }
      }
    }
    public enum ExtendedPanId {
      /// Extended PAN ID
      public static var title: String { return L10n.tr("Localizable", "thread.extended_pan_id.title") }
    }
    public enum Management {
      /// Thread Credentials
      public static var title: String { return L10n.tr("Localizable", "thread.management.title") }
    }
    public enum NetworkKey {
      /// Network Key
      public static var title: String { return L10n.tr("Localizable", "thread.network_key.title") }
    }
    public enum SaveCredential {
      public enum Fail {
        public enum Alert {
          /// Failed to save thread network credential.
          public static var message: String { return L10n.tr("Localizable", "thread.save_credential.fail.alert.message") }
          /// Failed to save thread network credential, error: %@
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Localizable", "thread.save_credential.fail.alert.title", String(describing: p1))
          }
        }
        public enum Continue {
          /// Continue
          public static var button: String { return L10n.tr("Localizable", "thread.save_credential.fail.continue.button") }
        }
      }
    }
    public enum StoreInKeychain {
      public enum Error {
        /// Failed to store thread credential in keychain, error: %@
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "thread.store_in_keychain.error.message", String(describing: p1))
        }
        /// Operation failed
        public static var title: String { return L10n.tr("Localizable", "thread.store_in_keychain.error.title") }
        public enum Generic {
          /// Failed to store thread credential in keychain, check logs for more information.
          public static var body: String { return L10n.tr("Localizable", "thread.store_in_keychain.error.generic.body") }
        }
        public enum HexadecimalConversion {
          /// Failed to convert input to hexadecimal while storing thread credential in keychain
          public static var body: String { return L10n.tr("Localizable", "thread.store_in_keychain.error.hexadecimal_conversion.body") }
        }
      }
    }
    public enum TransterToApple {
      /// Transfer to Apple Keychain
      public static var title: String { return L10n.tr("Localizable", "thread.transter_to_apple.title") }
    }
    public enum TransterToHomeassistant {
      /// Transfer to Home Assistant
      public static var title: String { return L10n.tr("Localizable", "thread.transter_to_homeassistant.title") }
    }
  }

  public enum TokenError {
    /// Connection failed.
    public static var connectionFailed: String { return L10n.tr("Localizable", "token_error.connection_failed") }
    /// Token is expired.
    public static var expired: String { return L10n.tr("Localizable", "token_error.expired") }
    /// Session is no longer valid. Please log in again.
    public static var reauthenticationRequired: String { return L10n.tr("Localizable", "token_error.reauthentication_required") }
    /// Token is unavailable.
    public static var tokenUnavailable: String { return L10n.tr("Localizable", "token_error.token_unavailable") }
  }

  public enum Unauthenticated {
    public enum Message {
      /// Your session has expired. Please re-authenticate to continue, or check your connection if you are behind a proxy or network restriction.
      public static var body: String { return L10n.tr("Localizable", "unauthenticated.message.body") }
      /// You are unauthenticated
      public static var title: String { return L10n.tr("Localizable", "unauthenticated.message.title") }
    }
  }

  public enum Updater {
    public enum CheckForUpdatesMenu {
      /// Check for Updates…
      public static var title: String { return L10n.tr("Localizable", "updater.check_for_updates_menu.title") }
    }
    public enum NoUpdatesAvailable {
      /// You're on the latest version!
      public static var onLatestVersion: String { return L10n.tr("Localizable", "updater.no_updates_available.on_latest_version") }
      /// Check for Updates
      public static var title: String { return L10n.tr("Localizable", "updater.no_updates_available.title") }
    }
    public enum UpdateAvailable {
      /// View '%@'
      public static func `open`(_ p1: Any) -> String {
        return L10n.tr("Localizable", "updater.update_available.open", String(describing: p1))
      }
      /// Update Available
      public static var title: String { return L10n.tr("Localizable", "updater.update_available.title") }
    }
  }

  public enum UrlHandler {
    public enum CallService {
      public enum Confirm {
        /// Do you want to call the service %@?
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "url_handler.call_service.confirm.message", String(describing: p1))
        }
        /// Call service?
        public static var title: String { return L10n.tr("Localizable", "url_handler.call_service.confirm.title") }
      }
      public enum Error {
        /// An error occurred while attempting to call service %@: %@
        public static func message(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "url_handler.call_service.error.message", String(describing: p1), String(describing: p2))
        }
      }
      public enum Success {
        /// Successfully called %@
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "url_handler.call_service.success.message", String(describing: p1))
        }
        /// Called service
        public static var title: String { return L10n.tr("Localizable", "url_handler.call_service.success.title") }
      }
    }
    public enum FireEvent {
      public enum Confirm {
        /// Do you want to fire the event %@?
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "url_handler.fire_event.confirm.message", String(describing: p1))
        }
        /// Fire event?
        public static var title: String { return L10n.tr("Localizable", "url_handler.fire_event.confirm.title") }
      }
      public enum Error {
        /// An error occurred while attempting to fire event %@: %@
        public static func message(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "url_handler.fire_event.error.message", String(describing: p1), String(describing: p2))
        }
      }
      public enum Success {
        /// Successfully fired event %@
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "url_handler.fire_event.success.message", String(describing: p1))
        }
        /// Fired event
        public static var title: String { return L10n.tr("Localizable", "url_handler.fire_event.success.title") }
      }
    }
    public enum NoService {
      /// %@ is not a valid route
      public static func message(_ p1: Any) -> String {
        return L10n.tr("Localizable", "url_handler.no_service.message", String(describing: p1))
      }
    }
    public enum RenderTemplate {
      public enum Confirm {
        /// Do you want to render %@?
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "url_handler.render_template.confirm.message", String(describing: p1))
        }
        /// Render template?
        public static var title: String { return L10n.tr("Localizable", "url_handler.render_template.confirm.title") }
      }
    }
    public enum SendLocation {
      public enum Confirm {
        /// Do you want to send your location?
        public static var message: String { return L10n.tr("Localizable", "url_handler.send_location.confirm.message") }
        /// Send location?
        public static var title: String { return L10n.tr("Localizable", "url_handler.send_location.confirm.title") }
      }
      public enum Error {
        /// An unknown error occurred while attempting to send location: %@
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "url_handler.send_location.error.message", String(describing: p1))
        }
      }
      public enum Success {
        /// Sent a one shot location
        public static var message: String { return L10n.tr("Localizable", "url_handler.send_location.success.message") }
        /// Sent location
        public static var title: String { return L10n.tr("Localizable", "url_handler.send_location.success.title") }
      }
    }
    public enum XCallbackUrl {
      public enum Error {
        /// eventName must be defined
        public static var eventNameMissing: String { return L10n.tr("Localizable", "url_handler.x_callback_url.error.eventNameMissing") }
        /// A general error occurred
        public static var general: String { return L10n.tr("Localizable", "url_handler.x_callback_url.error.general") }
        /// service (e.g. homeassistant.turn_on) must be defined
        public static var serviceMissing: String { return L10n.tr("Localizable", "url_handler.x_callback_url.error.serviceMissing") }
        /// A renderable template must be defined
        public static var templateMissing: String { return L10n.tr("Localizable", "url_handler.x_callback_url.error.templateMissing") }
      }
    }
  }

  public enum Vacuum {
    public enum Control {
      /// Battery: %@
      public static func battery(_ p1: Any) -> String {
        return L10n.tr("Localizable", "vacuum.control.battery_%@", String(describing: p1))
      }
      /// Locate
      public static var locate: String { return L10n.tr("Localizable", "vacuum.control.locate") }
      /// Pause
      public static var pause: String { return L10n.tr("Localizable", "vacuum.control.pause") }
      /// Return to dock
      public static var returnToBase: String { return L10n.tr("Localizable", "vacuum.control.return_to_base") }
      /// Start
      public static var start: String { return L10n.tr("Localizable", "vacuum.control.start") }
      /// Stop
      public static var stop: String { return L10n.tr("Localizable", "vacuum.control.stop") }
      public enum CleanAreas {
        /// No areas mapped. Map your vacuum's segments to areas in Home Assistant to clean by area.
        public static var empty: String { return L10n.tr("Localizable", "vacuum.control.clean_areas.empty") }
        /// Your iPhone is out of reach, so the areas can't be loaded.
        public static var needsPhone: String { return L10n.tr("Localizable", "vacuum.control.clean_areas.needs_phone") }
        /// Cleaning order: %@
        public static func order(_ p1: Any) -> String {
          return L10n.tr("Localizable", "vacuum.control.clean_areas.order_%@", String(describing: p1))
        }
        /// Start cleaning (%@)
        public static func start(_ p1: Any) -> String {
          return L10n.tr("Localizable", "vacuum.control.clean_areas.start_%@", String(describing: p1))
        }
        /// Clean areas
        public static var title: String { return L10n.tr("Localizable", "vacuum.control.clean_areas.title") }
      }
      public enum FanSpeed {
        /// Fan speed
        public static var title: String { return L10n.tr("Localizable", "vacuum.control.fan_speed.title") }
      }
    }
  }

  public enum Watch {
    /// Placeholder
    public static var placeholderComplicationName: String { return L10n.tr("Localizable", "watch.placeholder_complication_name") }
    public enum Assist {
      public enum Button {
        public enum Recording {
          /// Recording...
          public static var title: String { return L10n.tr("Localizable", "watch.assist.button.recording.title") }
        }
        public enum ReleaseToSend {
          /// Release to send
          public static var title: String { return L10n.tr("Localizable", "watch.assist.button.release_to_send.title") }
        }
        public enum SendRequest {
          /// Tap to send request
          public static var title: String { return L10n.tr("Localizable", "watch.assist.button.send_request.title") }
        }
      }
      public enum LackConfig {
        public enum Error {
          /// Please configure Assist using iOS companion App
          public static var title: String { return L10n.tr("Localizable", "watch.assist.lack_config.error.title") }
        }
      }
    }
    public enum Complications {
      public enum Builder {
        /// Gauge color
        public static var color: String { return L10n.tr("Localizable", "watch.complications.builder.color") }
        /// Color from template
        public static var colorFromTemplate: String { return L10n.tr("Localizable", "watch.complications.builder.color_from_template") }
        /// Complication name
        public static var complicationName: String { return L10n.tr("Localizable", "watch.complications.builder.complication_name") }
        /// Content
        public static var content: String { return L10n.tr("Localizable", "watch.complications.builder.content") }
        /// Custom
        public static var contentCustom: String { return L10n.tr("Localizable", "watch.complications.builder.content_custom") }
        /// Default
        public static var contentDefault: String { return L10n.tr("Localizable", "watch.complications.builder.content_default") }
        /// Customize
        public static var customize: String { return L10n.tr("Localizable", "watch.complications.builder.customize") }
        /// Display name
        public static var displayName: String { return L10n.tr("Localizable", "watch.complications.builder.display_name") }
        /// Edit complication
        public static var editTitle: String { return L10n.tr("Localizable", "watch.complications.builder.edit_title") }
        /// No complications yet. Tap + to create one from an entity or a template.
        public static var empty: String { return L10n.tr("Localizable", "watch.complications.builder.empty") }
        /// Entity
        public static var entity: String { return L10n.tr("Localizable", "watch.complications.builder.entity") }
        /// Family
        public static var family: String { return L10n.tr("Localizable", "watch.complications.builder.family") }
        /// Gauge range (optional)
        public static var gaugeRange: String { return L10n.tr("Localizable", "watch.complications.builder.gauge_range") }
        /// Gauge template
        public static var gaugeTemplate: String { return L10n.tr("Localizable", "watch.complications.builder.gauge_template") }
        /// Icon
        public static var icon: String { return L10n.tr("Localizable", "watch.complications.builder.icon") }
        /// Icon color
        public static var iconColor: String { return L10n.tr("Localizable", "watch.complications.builder.icon_color") }
        /// Insert
        public static var insertToken: String { return L10n.tr("Localizable", "watch.complications.builder.insert_token") }
        /// Maximum
        public static var maximum: String { return L10n.tr("Localizable", "watch.complications.builder.maximum") }
        /// Minimum
        public static var minimum: String { return L10n.tr("Localizable", "watch.complications.builder.minimum") }
        /// Move left
        public static var moveTokenLeft: String { return L10n.tr("Localizable", "watch.complications.builder.move_token_left") }
        /// Move right
        public static var moveTokenRight: String { return L10n.tr("Localizable", "watch.complications.builder.move_token_right") }
        /// Name (optional)
        public static var name: String { return L10n.tr("Localizable", "watch.complications.builder.name") }
        /// New complication
        public static var newTitle: String { return L10n.tr("Localizable", "watch.complications.builder.new_title") }
        /// Decimals
        public static var precision: String { return L10n.tr("Localizable", "watch.complications.builder.precision") }
        /// Automatic
        public static var precisionAutomatic: String { return L10n.tr("Localizable", "watch.complications.builder.precision_automatic") }
        /// Preview
        public static var preview: String { return L10n.tr("Localizable", "watch.complications.builder.preview") }
        /// Progress bar color
        public static var progressBarColor: String { return L10n.tr("Localizable", "watch.complications.builder.progress_bar_color") }
        /// Remove %@
        public static func removeToken(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.complications.builder.remove_token", String(describing: p1))
        }
        /// Reorder %@
        public static func reorderToken(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.complications.builder.reorder_token", String(describing: p1))
        }
        /// Drag a token onto another one to reorder them.
        public static var reorderTokensHint: String { return L10n.tr("Localizable", "watch.complications.builder.reorder_tokens_hint") }
        /// Show
        public static var show: String { return L10n.tr("Localizable", "watch.complications.builder.show") }
        /// Show as gauge / ring
        public static var showGauge: String { return L10n.tr("Localizable", "watch.complications.builder.show_gauge") }
        /// Show icon
        public static var showIcon: String { return L10n.tr("Localizable", "watch.complications.builder.show_icon") }
        /// Show maximum
        public static var showMax: String { return L10n.tr("Localizable", "watch.complications.builder.show_max") }
        /// Show minimum
        public static var showMin: String { return L10n.tr("Localizable", "watch.complications.builder.show_min") }
        /// Show name
        public static var showName: String { return L10n.tr("Localizable", "watch.complications.builder.show_name") }
        /// Show progress bar
        public static var showProgressBar: String { return L10n.tr("Localizable", "watch.complications.builder.show_progress_bar") }
        /// Show unit
        public static var showUnit: String { return L10n.tr("Localizable", "watch.complications.builder.show_unit") }
        /// Show value
        public static var showValue: String { return L10n.tr("Localizable", "watch.complications.builder.show_value") }
        /// Show when inactive
        public static var showWhenInactive: String { return L10n.tr("Localizable", "watch.complications.builder.show_when_inactive") }
        /// %1$@ options
        public static func sizeOptions(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.complications.builder.size_options", String(describing: p1))
        }
        /// These settings apply to the selected size. Switch the preview size above to customize each size independently.
        public static var sizeOptionsFooter: String { return L10n.tr("Localizable", "watch.complications.builder.size_options_footer") }
        /// Source
        public static var source: String { return L10n.tr("Localizable", "watch.complications.builder.source") }
        /// Entity
        public static var sourceEntity: String { return L10n.tr("Localizable", "watch.complications.builder.source_entity") }
        /// Display entity state
        public static var sourceEntitySubtitle: String { return L10n.tr("Localizable", "watch.complications.builder.source_entity_subtitle") }
        /// Template
        public static var sourceTemplate: String { return L10n.tr("Localizable", "watch.complications.builder.source_template") }
        /// Admin role required
        public static var sourceTemplateSubtitle: String { return L10n.tr("Localizable", "watch.complications.builder.source_template_subtitle") }
        /// Style
        public static var style: String { return L10n.tr("Localizable", "watch.complications.builder.style") }
        /// Evaluating template…
        public static var templateEvaluating: String { return L10n.tr("Localizable", "watch.complications.builder.template_evaluating") }
        /// Result is not a hex color (e.g. #FF9500)
        public static var templateInvalidHex: String { return L10n.tr("Localizable", "watch.complications.builder.template_invalid_hex") }
        /// The server didn't return a result. Check the template for errors.
        public static var templateNoResult: String { return L10n.tr("Localizable", "watch.complications.builder.template_no_result") }
        /// Result
        public static var templateResult: String { return L10n.tr("Localizable", "watch.complications.builder.template_result") }
        /// The result appears here once the template is evaluated.
        public static var templateResultPlaceholder: String { return L10n.tr("Localizable", "watch.complications.builder.template_result_placeholder") }
        /// More
        public static var templateSuggestionsMore: String { return L10n.tr("Localizable", "watch.complications.builder.template_suggestions_more") }
        /// Templates
        public static var templates: String { return L10n.tr("Localizable", "watch.complications.builder.templates") }
        /// Text color
        public static var textColor: String { return L10n.tr("Localizable", "watch.complications.builder.text_color") }
        /// Complications
        public static var title: String { return L10n.tr("Localizable", "watch.complications.builder.title") }
        /// Attributes
        public static var tokenAttributes: String { return L10n.tr("Localizable", "watch.complications.builder.token_attributes") }
        /// Entity name
        public static var tokenEntityName: String { return L10n.tr("Localizable", "watch.complications.builder.token_entity_name") }
        /// Template
        public static var tokenTemplate: String { return L10n.tr("Localizable", "watch.complications.builder.token_template") }
        /// Text
        public static var tokenText: String { return L10n.tr("Localizable", "watch.complications.builder.token_text") }
        /// Value
        public static var tokenValue: String { return L10n.tr("Localizable", "watch.complications.builder.token_value") }
        /// Unit
        public static var unit: String { return L10n.tr("Localizable", "watch.complications.builder.unit") }
        /// Automatic
        public static var unitAutomatic: String { return L10n.tr("Localizable", "watch.complications.builder.unit_automatic") }
        /// Value
        public static var valueSource: String { return L10n.tr("Localizable", "watch.complications.builder.value_source") }
        /// State
        public static var valueSourceState: String { return L10n.tr("Localizable", "watch.complications.builder.value_source_state") }
        /// Value template
        public static var valueTemplate: String { return L10n.tr("Localizable", "watch.complications.builder.value_template") }
        /// When the progress bar or gauge is visible, the template result should be a number between 0 and 1.
        public static var valueTemplateFooter: String { return L10n.tr("Localizable", "watch.complications.builder.value_template_footer") }
      }
      public enum CornerGaugeDisplay {
        /// Gauge
        public static var gauge: String { return L10n.tr("Localizable", "watch.complications.corner_gauge_display.gauge") }
        /// Progress bar
        public static var progress: String { return L10n.tr("Localizable", "watch.complications.corner_gauge_display.progress") }
        /// Corner indicator
        public static var title: String { return L10n.tr("Localizable", "watch.complications.corner_gauge_display.title") }
      }
      public enum Family {
        /// Circular
        public static var circular: String { return L10n.tr("Localizable", "watch.complications.family.circular") }
        /// Corner
        public static var corner: String { return L10n.tr("Localizable", "watch.complications.family.corner") }
        /// Inline
        public static var inline: String { return L10n.tr("Localizable", "watch.complications.family.inline") }
        /// Rectangular
        public static var rectangular: String { return L10n.tr("Localizable", "watch.complications.family.rectangular") }
      }
      public enum GaugeStyle {
        /// Ring
        public static var capacity: String { return L10n.tr("Localizable", "watch.complications.gauge_style.capacity") }
        /// Open
        public static var `open`: String { return L10n.tr("Localizable", "watch.complications.gauge_style.open") }
        /// Gauge style
        public static var title: String { return L10n.tr("Localizable", "watch.complications.gauge_style.title") }
      }
      public enum Legacy {
        /// Delete All Legacy Complications
        public static var deleteAll: String { return L10n.tr("Localizable", "watch.complications.legacy.delete_all") }
        /// Delete all legacy complications? This cannot be undone.
        public static var deleteAllConfirm: String { return L10n.tr("Localizable", "watch.complications.legacy.delete_all_confirm") }
        /// Legacy Complications
        public static var title: String { return L10n.tr("Localizable", "watch.complications.legacy.title") }
      }
      public enum Root {
        /// Duplicate
        public static var duplicate: String { return L10n.tr("Localizable", "watch.complications.root.duplicate") }
        /// Show entity state and gauges on your watch face.
        public static var headerSubtitle: String { return L10n.tr("Localizable", "watch.complications.root.header_subtitle") }
        /// Legacy complications
        public static var legacy: String { return L10n.tr("Localizable", "watch.complications.root.legacy") }
        /// Complications created with the older watchOS templates. Existing ones keep working and map to their closest modern style.
        public static var legacyFooter: String { return L10n.tr("Localizable", "watch.complications.root.legacy_footer") }
        /// Create
        public static var new: String { return L10n.tr("Localizable", "watch.complications.root.new") }
        /// Reload Complications
        public static var reload: String { return L10n.tr("Localizable", "watch.complications.root.reload") }
        /// Reload Failed
        public static var reloadFailedTitle: String { return L10n.tr("Localizable", "watch.complications.root.reload_failed_title") }
        /// Sends your complications to the Apple Watch and refreshes them.
        public static var reloadFooter: String { return L10n.tr("Localizable", "watch.complications.root.reload_footer") }
        /// Your complications were sent to the Apple Watch. They refresh shortly.
        public static var reloadSuccessMessage: String { return L10n.tr("Localizable", "watch.complications.root.reload_success_message") }
        /// Reload Sent
        public static var reloadSuccessTitle: String { return L10n.tr("Localizable", "watch.complications.root.reload_success_title") }
        /// Make sure your Apple Watch is paired and the Home Assistant watch app is installed, then try again.
        public static var reloadUnavailableMessage: String { return L10n.tr("Localizable", "watch.complications.root.reload_unavailable_message") }
        /// Apple Watch Not Available
        public static var reloadUnavailableTitle: String { return L10n.tr("Localizable", "watch.complications.root.reload_unavailable_title") }
        /// Template
        public static var template: String { return L10n.tr("Localizable", "watch.complications.root.template") }
        /// Your complications
        public static var yourComplications: String { return L10n.tr("Localizable", "watch.complications.root.your_complications") }
      }
      public enum Slot {
        /// Bottom text
        public static var bottomText: String { return L10n.tr("Localizable", "watch.complications.slot.bottom_text") }
        /// Icon
        public static var icon: String { return L10n.tr("Localizable", "watch.complications.slot.icon") }
        /// Subtitle
        public static var subtitle: String { return L10n.tr("Localizable", "watch.complications.slot.subtitle") }
        /// Title
        public static var title: String { return L10n.tr("Localizable", "watch.complications.slot.title") }
        /// Value
        public static var value: String { return L10n.tr("Localizable", "watch.complications.slot.value") }
      }
    }
    public enum Config {
      public enum Add {
        /// Area
        public static var area: String { return L10n.tr("Localizable", "watch.config.add.area") }
        /// Complication
        public static var complication: String { return L10n.tr("Localizable", "watch.config.add.complication") }
        /// No rectangular complications yet. Create one on your iPhone first.
        public static var complicationsEmpty: String { return L10n.tr("Localizable", "watch.config.add.complications_empty") }
        /// Nothing to add yet. Add scripts, scenes or automations on your iPhone first.
        public static var empty: String { return L10n.tr("Localizable", "watch.config.add.empty") }
        /// Entity
        public static var entity: String { return L10n.tr("Localizable", "watch.config.add.entity") }
        /// Folder
        public static var folder: String { return L10n.tr("Localizable", "watch.config.add.folder") }
        /// No areas with entities your Apple Watch can show yet.
        public static var noAreas: String { return L10n.tr("Localizable", "watch.config.add.no_areas") }
        /// Search
        public static var searchPlaceholder: String { return L10n.tr("Localizable", "watch.config.add.search_placeholder") }
        /// Add
        public static var title: String { return L10n.tr("Localizable", "watch.config.add.title") }
        public enum Filter {
          /// All
          public static var all: String { return L10n.tr("Localizable", "watch.config.add.filter.all") }
        }
      }
      public enum Assist {
        /// No Assist pipelines cached yet. Keep your iPhone nearby and tap Reload.
        public static var noPipelines: String { return L10n.tr("Localizable", "watch.config.assist.no_pipelines") }
        /// Pipeline
        public static var pipeline: String { return L10n.tr("Localizable", "watch.config.assist.pipeline") }
        /// Preferred
        public static var preferred: String { return L10n.tr("Localizable", "watch.config.assist.preferred") }
        /// Reload
        public static var reload: String { return L10n.tr("Localizable", "watch.config.assist.reload") }
        /// Save
        public static var save: String { return L10n.tr("Localizable", "watch.config.assist.save") }
        /// Select pipeline
        public static var selectPipeline: String { return L10n.tr("Localizable", "watch.config.assist.select_pipeline") }
        /// Server
        public static var selectServer: String { return L10n.tr("Localizable", "watch.config.assist.select_server") }
        /// Show Assist
        public static var show: String { return L10n.tr("Localizable", "watch.config.assist.show") }
        /// Assist
        public static var title: String { return L10n.tr("Localizable", "watch.config.assist.title") }
      }
      public enum Cache {
        public enum Error {
          /// Failed to load watch config from cache.
          public static var message: String { return L10n.tr("Localizable", "watch.config.cache.error.message") }
        }
      }
      public enum Conflict {
        /// Keep Watch Changes
        public static var keepWatch: String { return L10n.tr("Localizable", "watch.config.conflict.keep_watch") }
        /// This watch and your iPhone both changed the configuration since they last synced. Which do you want to keep?
        public static var message: String { return L10n.tr("Localizable", "watch.config.conflict.message") }
        /// Sync Conflict
        public static var title: String { return L10n.tr("Localizable", "watch.config.conflict.title") }
        /// Use iPhone
        public static var useIphone: String { return L10n.tr("Localizable", "watch.config.conflict.use_iphone") }
      }
      public enum Edit {
        /// Add
        public static var addButton: String { return L10n.tr("Localizable", "watch.config.edit.add_button") }
        /// Delete
        public static var delete: String { return L10n.tr("Localizable", "watch.config.edit.delete") }
        /// Icon
        public static var icon: String { return L10n.tr("Localizable", "watch.config.edit.icon") }
        /// Name
        public static var namePlaceholder: String { return L10n.tr("Localizable", "watch.config.edit.name_placeholder") }
        /// Preview
        public static var preview: String { return L10n.tr("Localizable", "watch.config.edit.preview") }
        /// Ask before running
        public static var requireConfirmation: String { return L10n.tr("Localizable", "watch.config.edit.require_confirmation") }
        /// Edit
        public static var title: String { return L10n.tr("Localizable", "watch.config.edit.title") }
        public enum Error {
          /// Keep your iPhone nearby to change what's shown on your watch.
          public static var notReachable: String { return L10n.tr("Localizable", "watch.config.edit.error.not_reachable") }
        }
        public enum Folder {
          /// New Folder
          public static var addTitle: String { return L10n.tr("Localizable", "watch.config.edit.folder.add_title") }
          /// Edit Folder
          public static var editTitle: String { return L10n.tr("Localizable", "watch.config.edit.folder.edit_title") }
        }
        public enum IconSearch {
          /// Search icons
          public static var placeholder: String { return L10n.tr("Localizable", "watch.config.edit.icon_search.placeholder") }
          /// Use default icon
          public static var useDefault: String { return L10n.tr("Localizable", "watch.config.edit.icon_search.use_default") }
        }
        public enum Item {
          /// Add Item
          public static var addTitle: String { return L10n.tr("Localizable", "watch.config.edit.item.add_title") }
          /// Edit Item
          public static var editTitle: String { return L10n.tr("Localizable", "watch.config.edit.item.edit_title") }
        }
      }
      public enum Error {
        /// Failed to load watch config, error: %@
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.config.error.message", String(describing: p1))
        }
      }
      public enum MigrationError {
        /// Failed to access database (GRDB), error: %@
        public static func failedAccessGrdb(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.config.migration_error.failed_access_grdb", String(describing: p1))
        }
        /// Failed to save initial watch config, error: %@
        public static func failedCreateNewConfig(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.config.migration_error.failed_create_new_config", String(describing: p1))
        }
        /// Failed to migrate actions to watch config, error: %@
        public static func failedMigrateActions(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.config.migration_error.failed_migrate_actions", String(describing: p1))
        }
        /// Failed to save new Watch config, error: %@
        public static func failedToSave(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.config.migration_error.failed_to_save", String(describing: p1))
        }
      }
    }
    public enum Configuration {
      public enum AddFolder {
        /// Add Folder
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.add_folder.title") }
      }
      public enum AddItem {
        /// Add item
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.add_item.title") }
      }
      public enum Folder {
        /// Folder
        public static var defaultName: String { return L10n.tr("Localizable", "watch.configuration.folder.default_name") }
      }
      public enum FolderName {
        /// Folder Name
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.folder_name.title") }
      }
      public enum Header {
        /// Customize the items, folders and layout shown on your Apple Watch.
        public static var subtitle: String { return L10n.tr("Localizable", "watch.configuration.header.subtitle") }
        /// Apple Watch
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.header.title") }
      }
      public enum HideAreas {
        /// Areas let you browse and control compatible entities on your Apple Watch without adding them as items.
        public static var footer: String { return L10n.tr("Localizable", "watch.configuration.hide_areas.footer") }
        /// Hide areas in home
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.hide_areas.title") }
      }
      public enum Items {
        /// Items
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.items.title") }
      }
      public enum Layout {
        /// Grid layout only displays icons.
        public static var footer: String { return L10n.tr("Localizable", "watch.configuration.layout.footer") }
        /// Layout
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.layout.title") }
      }
      public enum NewFolder {
        /// New Folder
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.new_folder.title") }
      }
      public enum Save {
        /// Save
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.save.title") }
      }
      public enum ShowAssist {
        /// Displays Assist as a button in the toolbar at the top of the Apple Watch home screen. To run a specific pipeline or prompt from the items list, add it as an item instead.
        public static var footer: String { return L10n.tr("Localizable", "watch.configuration.show_assist.footer") }
        /// Show Assist
        public static var title: String { return L10n.tr("Localizable", "watch.configuration.show_assist.title") }
      }
    }
    public enum Configurator {
      public enum Delete {
        /// Delete Complication
        public static var button: String { return L10n.tr("Localizable", "watch.configurator.delete.button") }
        /// Are you sure you want to delete this Complication? This cannot be undone.
        public static var message: String { return L10n.tr("Localizable", "watch.configurator.delete.message") }
        /// Delete Complication?
        public static var title: String { return L10n.tr("Localizable", "watch.configurator.delete.title") }
      }
      public enum List {
        /// Configure a new Complication using the Add button. Once saved, you can choose it on your Apple Watch or in the Watch app.
        public static var description: String { return L10n.tr("Localizable", "watch.configurator.list.description") }
        public enum ManualUpdates {
          /// Automatic updates occur 4 times per hour. Manual updates can also be done using notifications.
          public static var footer: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.footer") }
          /// Update Complications
          public static var manuallyUpdate: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.manually_update") }
          /// Remaining
          public static var remaining: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.remaining") }
          /// Manual Updates
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.title") }
          public enum State {
            /// Not Enabled
            public static var notEnabled: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.state.not_enabled") }
            /// Not Installed
            public static var notInstalled: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.state.not_installed") }
            /// No Device
            public static var notPaired: String { return L10n.tr("Localizable", "watch.configurator.list.manual_updates.state.not_paired") }
          }
        }
      }
      public enum New {
        /// Adding another Complication for the same type as an existing one requires watchOS 7 or newer.
        public static var multipleComplicationInfo: String { return L10n.tr("Localizable", "watch.configurator.new.multiple_complication_info") }
        /// New Complication
        public static var title: String { return L10n.tr("Localizable", "watch.configurator.new.title") }
      }
      public enum PreviewError {
        /// Expected a number but got %1$@: '%2$@'
        public static func notNumber(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "watch.configurator.preview_error.not_number", String(describing: p1), String(describing: p2))
        }
        /// Expected a number between 0.0 and 1.0 but got %1$f
        public static func outOfRange(_ p1: Float) -> String {
          return L10n.tr("Localizable", "watch.configurator.preview_error.out_of_range", p1)
        }
      }
      public enum Rows {
        public enum Color {
          /// Color
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.color.title") }
        }
        public enum Column2Alignment {
          /// Column 2 Alignment
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.column_2_alignment.title") }
          public enum Options {
            /// Leading
            public static var leading: String { return L10n.tr("Localizable", "watch.configurator.rows.column_2_alignment.options.leading") }
            /// Trailing
            public static var trailing: String { return L10n.tr("Localizable", "watch.configurator.rows.column_2_alignment.options.trailing") }
          }
        }
        public enum DisplayName {
          /// Display Name
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.display_name.title") }
        }
        public enum Gauge {
          /// Gauge
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.title") }
          public enum Color {
            /// Color
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.color.title") }
          }
          public enum GaugeType {
            /// Type
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.gauge_type.title") }
            public enum Options {
              /// Closed
              public static var closed: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.gauge_type.options.closed") }
              /// Open
              public static var `open`: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.gauge_type.options.open") }
            }
          }
          public enum Style {
            /// Style
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.style.title") }
            public enum Options {
              /// Fill
              public static var fill: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.style.options.fill") }
              /// Ring
              public static var ring: String { return L10n.tr("Localizable", "watch.configurator.rows.gauge.style.options.ring") }
            }
          }
        }
        public enum Icon {
          public enum Choose {
            /// Choose an icon
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.icon.choose.title") }
          }
          public enum Color {
            /// Color
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.icon.color.title") }
          }
        }
        public enum IsPublic {
          /// Show When Locked
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.is_public.title") }
        }
        public enum Ring {
          public enum Color {
            /// Color
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.ring.color.title") }
          }
          public enum RingType {
            /// Type
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.ring.ring_type.title") }
            public enum Options {
              /// Closed
              public static var closed: String { return L10n.tr("Localizable", "watch.configurator.rows.ring.ring_type.options.closed") }
              /// Open
              public static var `open`: String { return L10n.tr("Localizable", "watch.configurator.rows.ring.ring_type.options.open") }
            }
          }
          public enum Value {
            /// Fractional value
            public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.ring.value.title") }
          }
        }
        public enum Template {
          /// Choose a template
          public static var selectorTitle: String { return L10n.tr("Localizable", "watch.configurator.rows.template.selector_title") }
          /// Template
          public static var title: String { return L10n.tr("Localizable", "watch.configurator.rows.template.title") }
        }
      }
      public enum Sections {
        public enum Gauge {
          /// The gauge to display in the complication.
          public static var footer: String { return L10n.tr("Localizable", "watch.configurator.sections.gauge.footer") }
          /// Gauge
          public static var header: String { return L10n.tr("Localizable", "watch.configurator.sections.gauge.header") }
        }
        public enum Icon {
          /// The image to display in the complication.
          public static var footer: String { return L10n.tr("Localizable", "watch.configurator.sections.icon.footer") }
          /// Icon
          public static var header: String { return L10n.tr("Localizable", "watch.configurator.sections.icon.header") }
        }
        public enum Ring {
          /// The ring showing progress surrounding the text.
          public static var footer: String { return L10n.tr("Localizable", "watch.configurator.sections.ring.footer") }
          /// Ring
          public static var header: String { return L10n.tr("Localizable", "watch.configurator.sections.ring.header") }
        }
      }
    }
    public enum ContextSync {
      /// Timed out waiting for the watch to accept the update.
      public static var timedOut: String { return L10n.tr("Localizable", "watch.context_sync.timed_out") }
    }
    public enum CoverControls {
      /// Close
      public static var close: String { return L10n.tr("Localizable", "watch.cover_controls.close") }
      /// Open
      public static var `open`: String { return L10n.tr("Localizable", "watch.cover_controls.open") }
      /// Position
      public static var position: String { return L10n.tr("Localizable", "watch.cover_controls.position") }
      /// Stop
      public static var stop: String { return L10n.tr("Localizable", "watch.cover_controls.stop") }
    }
    public enum Debug {
      public enum ComplicationRefresh {
        public enum Finished {
          /// %1$@ failed in %2$@: %3$@
          public static func failedLine(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Localizable", "watch.debug.complication_refresh.finished.failed_line", String(describing: p1), String(describing: p2), String(describing: p3))
          }
          /// %1$@ failed in %2$@ (%3$@) — still showing %4$@
          public static func keptPreviousLine(_ p1: Any, _ p2: Any, _ p3: Any, _ p4: Any) -> String {
            return L10n.tr("Localizable", "watch.debug.complication_refresh.finished.kept_previous_line", String(describing: p1), String(describing: p2), String(describing: p3), String(describing: p4))
          }
          /// %1$li succeeded, %2$li failed in %3$@
          public static func summary(_ p1: Int, _ p2: Int, _ p3: Any) -> String {
            return L10n.tr("Localizable", "watch.debug.complication_refresh.finished.summary", p1, p2, String(describing: p3))
          }
          /// Complications reload finished
          public static var title: String { return L10n.tr("Localizable", "watch.debug.complication_refresh.finished.title") }
          /// unknown reason
          public static var unknownReason: String { return L10n.tr("Localizable", "watch.debug.complication_refresh.finished.unknown_reason") }
          /// %1$@ updated to %2$@ in %3$@
          public static func updatedLine(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Localizable", "watch.debug.complication_refresh.finished.updated_line", String(describing: p1), String(describing: p2), String(describing: p3))
          }
        }
        public enum Started {
          /// Reloading %1$li complication(s): %2$@
          public static func body(_ p1: Int, _ p2: Any) -> String {
            return L10n.tr("Localizable", "watch.debug.complication_refresh.started.body", p1, String(describing: p2))
          }
          /// Complications reload started
          public static var title: String { return L10n.tr("Localizable", "watch.debug.complication_refresh.started.title") }
        }
      }
      public enum DeleteDb {
        /// Delete watch configuration
        public static var title: String { return L10n.tr("Localizable", "watch.debug.delete_db.title") }
        public enum Alert {
          /// Are you sure you want to delete watch configuration? This can't be reverted
          public static var title: String { return L10n.tr("Localizable", "watch.debug.delete_db.alert.title") }
          public enum Failed {
            /// Failed to delete configuration, error: %@
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Localizable", "watch.debug.delete_db.alert.failed.message", String(describing: p1))
            }
          }
        }
        public enum Reset {
          /// Reset configuration
          public static var title: String { return L10n.tr("Localizable", "watch.debug.delete_db.reset.title") }
        }
      }
    }
    public enum EntityDetails {
      /// Attributes
      public static var attributes: String { return L10n.tr("Localizable", "watch.entity_details.attributes") }
      /// Changed
      public static var lastChanged: String { return L10n.tr("Localizable", "watch.entity_details.last_changed") }
      /// Updated
      public static var lastUpdated: String { return L10n.tr("Localizable", "watch.entity_details.last_updated") }
      /// Reading current state…
      public static var loading: String { return L10n.tr("Localizable", "watch.entity_details.loading") }
      /// Couldn't refresh from the server. This value may be out of date.
      public static var stale: String { return L10n.tr("Localizable", "watch.entity_details.stale") }
    }
    public enum FanControls {
      /// Power
      public static var power: String { return L10n.tr("Localizable", "watch.fan_controls.power") }
      /// Speed
      public static var speed: String { return L10n.tr("Localizable", "watch.fan_controls.speed") }
    }
    public enum Home {
      public enum Areas {
        /// There are no compatible entities in this area.
        public static var empty: String { return L10n.tr("Localizable", "watch.home.areas.empty") }
        /// Areas
        public static var title: String { return L10n.tr("Localizable", "watch.home.areas.title") }
        public enum Section {
          public enum Controls {
            /// Controls
            public static var title: String { return L10n.tr("Localizable", "watch.home.areas.section.controls.title") }
          }
          public enum Sensors {
            /// Sensors
            public static var title: String { return L10n.tr("Localizable", "watch.home.areas.section.sensors.title") }
          }
        }
      }
      public enum CancelAndUseCache {
        /// Cancel and use cache
        public static var title: String { return L10n.tr("Localizable", "watch.home.cancel_and_use_cache.title") }
      }
      public enum Device {
        /// There are no compatible entities for this device.
        public static var empty: String { return L10n.tr("Localizable", "watch.home.device.empty") }
        /// Part of %@
        public static func partOf(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.home.device.part_of", String(describing: p1))
        }
      }
      public enum Loading {
        public enum Skip {
          /// Skip
          public static var title: String { return L10n.tr("Localizable", "watch.home.loading.skip.title") }
        }
      }
      public enum Run {
        public enum Confirmation {
          /// Are you sure you want to run "%@"?
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Localizable", "watch.home.run.confirmation.title", String(describing: p1))
          }
        }
        public enum Error {
          /// The lock's current state isn't known yet, so the action wasn't sent. Wait for the state to load and try again.
          public static var lockStateUnknown: String { return L10n.tr("Localizable", "watch.home.run.error.lock_state_unknown") }
          /// The action couldn't be run. The Apple Watch may not be able to reach this server directly.
          public static var message: String { return L10n.tr("Localizable", "watch.home.run.error.message") }
          /// Open Settings → Servers on this watch to review the server's URL options.
          public static var noActiveUrlHint: String { return L10n.tr("Localizable", "watch.home.run.error.no_active_url_hint") }
          /// The server didn't respond in time.
          public static var noResponse: String { return L10n.tr("Localizable", "watch.home.run.error.no_response") }
          /// Couldn't run action
          public static var title: String { return L10n.tr("Localizable", "watch.home.run.error.title") }
          /// Couldn't get an access token from the server in time. Try again; restarting the app clears a stuck connection.
          public static var tokenTimeout: String { return L10n.tr("Localizable", "watch.home.run.error.token_timeout") }
        }
      }
      public enum Sync {
        /// Syncing with iPhone…
        public static var syncing: String { return L10n.tr("Localizable", "watch.home.sync.syncing") }
        /// Waiting for iPhone…
        public static var waiting: String { return L10n.tr("Localizable", "watch.home.sync.waiting") }
      }
      public enum Unsupported {
        /// %@ entities can't be controlled from the watch app.
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.home.unsupported.message", String(describing: p1))
        }
        /// Not supported
        public static var title: String { return L10n.tr("Localizable", "watch.home.unsupported.title") }
      }
    }
    public enum Interaction {
      public enum Toast {
        /// Ran an action
        public static var action: String { return L10n.tr("Localizable", "watch.interaction.toast.action") }
        /// Sent watch configuration
        public static var config: String { return L10n.tr("Localizable", "watch.interaction.toast.config") }
        /// Sent offline data
        public static var database: String { return L10n.tr("Localizable", "watch.interaction.toast.database") }
        /// Synced with your Apple Watch
        public static var generic: String { return L10n.tr("Localizable", "watch.interaction.toast.generic") }
        /// Synced servers
        public static var servers: String { return L10n.tr("Localizable", "watch.interaction.toast.servers") }
        /// Apple Watch
        public static var title: String { return L10n.tr("Localizable", "watch.interaction.toast.title") }
      }
    }
    public enum InternalUrlPrompt {
      /// Learn More
      public static var learnMore: String { return L10n.tr("Localizable", "watch.internal_url_prompt.learn_more") }
      /// Your watch is currently not connected to a known network. Do you want to use %@ through your phone's connection?
      public static func message(_ p1: Any) -> String {
        return L10n.tr("Localizable", "watch.internal_url_prompt.message", String(describing: p1))
      }
      /// Use Internal URL?
      public static var title: String { return L10n.tr("Localizable", "watch.internal_url_prompt.title") }
      public enum Info {
        /// When your watch uses your iPhone's internet connection, it can't tell whether you're in a secure environment — it has no access to the Wi-Fi network name. To protect you in case you're on a public wireless network, your internal URL is not used by default.
        /// 
        /// While no URL is considered safe, this server's data won't sync to the watch and its complications won't update.
        public static var message: String { return L10n.tr("Localizable", "watch.internal_url_prompt.info.message") }
        /// Not Now
        public static var notNow: String { return L10n.tr("Localizable", "watch.internal_url_prompt.info.not_now") }
        /// Internal URL & Security
        public static var title: String { return L10n.tr("Localizable", "watch.internal_url_prompt.info.title") }
        /// Use %@
        public static func use(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.internal_url_prompt.info.use", String(describing: p1))
        }
      }
    }
    public enum ItemExecutionTrace {
      /// Running…
      public static var running: String { return L10n.tr("Localizable", "watch.item_execution_trace.running") }
      /// Execution Log
      public static var title: String { return L10n.tr("Localizable", "watch.item_execution_trace.title") }
    }
    public enum Labels {
      /// No watch configuration available, open the iOS App and create your configuration under companion app settings.
      public static var noConfig: String { return L10n.tr("Localizable", "watch.labels.no_config") }
      /// With your iPhone nearby, you can add compatible entities to your Apple Watch using the button below, or from your companion app settings on iPhone.
      public static var noConfigAdd: String { return L10n.tr("Localizable", "watch.labels.no_config_add") }
      /// With your iPhone nearby, you can add compatible entities to your Apple Watch using the '+' button, or from your companion app settings on iPhone.
      public static var noConfigAddPlus: String { return L10n.tr("Localizable", "watch.labels.no_config_add_plus") }
      public enum ComplicationGroup {
        public enum CircularSmall {
          /// Use circular small complications to display content in the corners of the Color watch face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group.circular_small.description") }
          /// Circular Small
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group.circular_small.name") }
        }
        public enum ExtraLarge {
          /// Use the extra large complications to display content on the X-Large watch faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group.extra_large.description") }
          /// Extra Large
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group.extra_large.name") }
        }
        public enum Graphic {
          /// Use graphic complications to display visually rich content in the Infograph and Infograph Modular clock faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group.graphic.description") }
          /// Graphic
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group.graphic.name") }
        }
        public enum Modular {
          /// Use modular small complications to display content in the Modular watch face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group.modular.description") }
          /// Modular
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group.modular.name") }
        }
        public enum Utilitarian {
          /// Use the utilitarian complications to display content in the Utility, Motion, Mickey Mouse, and Minnie Mouse watch faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group.utilitarian.description") }
          /// Utilitarian
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group.utilitarian.name") }
        }
      }
      public enum ComplicationGroupMember {
        public enum CircularSmall {
          /// A small circular area used in the Color clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.circular_small.description") }
          /// Circular Small
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.circular_small.name") }
          /// Circular Small
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.circular_small.short_name") }
        }
        public enum ExtraLarge {
          /// A large square area used in the X-Large clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.extra_large.description") }
          /// Extra Large
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.extra_large.name") }
          /// Extra Large
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.extra_large.short_name") }
        }
        public enum GraphicBezel {
          /// A small square area used in the Modular clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_bezel.description") }
          /// Graphic Bezel
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_bezel.name") }
          /// Bezel
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_bezel.short_name") }
        }
        public enum GraphicCircular {
          /// A large rectangular area used in the Modular clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_circular.description") }
          /// Graphic Circular
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_circular.name") }
          /// Circular
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_circular.short_name") }
        }
        public enum GraphicCorner {
          /// A small square or rectangular area used in the Utility, Mickey, Chronograph, and Simple clock faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_corner.description") }
          /// Graphic Corner
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_corner.name") }
          /// Corner
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_corner.short_name") }
        }
        public enum GraphicRectangular {
          /// A small rectangular area used in the in the Photos, Motion, and Timelapse clock faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_rectangular.description") }
          /// Graphic Rectangular
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_rectangular.name") }
          /// Rectangular
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.graphic_rectangular.short_name") }
        }
        public enum ModularLarge {
          /// A large rectangular area that spans the width of the screen in the Utility and Mickey clock faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.modular_large.description") }
          /// Modular Large
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.modular_large.name") }
          /// Large
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.modular_large.short_name") }
        }
        public enum ModularSmall {
          /// A curved area that fills the corners in the Infograph clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.modular_small.description") }
          /// Modular Small
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.modular_small.name") }
          /// Small
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.modular_small.short_name") }
        }
        public enum UtilitarianLarge {
          /// A circular area used in the Infograph and Infograph Modular clock faces.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_large.description") }
          /// Utilitarian Large
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_large.name") }
          /// Large
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_large.short_name") }
        }
        public enum UtilitarianSmall {
          /// A circular area with optional curved text placed along the bezel of the Infograph clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_small.description") }
          /// Utilitarian Small
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_small.name") }
          /// Small
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_small.short_name") }
        }
        public enum UtilitarianSmallFlat {
          /// A large rectangular area used in the Infograph Modular clock face.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_small_flat.description") }
          /// Utilitarian Small Flat
          public static var name: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_small_flat.name") }
          /// Small Flat
          public static var shortName: String { return L10n.tr("Localizable", "watch.labels.complication_group_member.utilitarian_small_flat.short_name") }
        }
      }
      public enum ComplicationTemplate {
        public enum CircularSmallRingImage {
          /// A template for displaying a single image surrounded by a configurable progress ring.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.circular_small_ring_image.description") }
        }
        public enum CircularSmallRingText {
          /// A template for displaying a short text string encircled by a configurable progress ring.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.circular_small_ring_text.description") }
        }
        public enum CircularSmallSimpleImage {
          /// A template for displaying a single image.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.circular_small_simple_image.description") }
        }
        public enum CircularSmallSimpleText {
          /// A template for displaying a short text string.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.circular_small_simple_text.description") }
        }
        public enum CircularSmallStackImage {
          /// A template for displaying an image with a line of text below it.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.circular_small_stack_image.description") }
        }
        public enum CircularSmallStackText {
          /// A template for displaying two text strings stacked on top of each other.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.circular_small_stack_text.description") }
        }
        public enum ExtraLargeColumnsText {
          /// A template for displaying two rows and two columns of text.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_columns_text.description") }
        }
        public enum ExtraLargeRingImage {
          /// A template for displaying an image encircled by a configurable progress ring.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_ring_image.description") }
        }
        public enum ExtraLargeRingText {
          /// A template for displaying text encircled by a configurable progress ring.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_ring_text.description") }
        }
        public enum ExtraLargeSimpleImage {
          /// A template for displaying an image.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_simple_image.description") }
        }
        public enum ExtraLargeSimpleText {
          /// A template for displaying a small amount of text
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_simple_text.description") }
        }
        public enum ExtraLargeStackImage {
          /// A template for displaying a single image with a short line of text below it.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_stack_image.description") }
        }
        public enum ExtraLargeStackText {
          /// A template for displaying two strings stacked one on top of the other.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.extra_large_stack_text.description") }
        }
        public enum GraphicBezelCircularText {
          /// A template for displaying a circular complication with text along the bezel.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_bezel_circular_text.description") }
        }
        public enum GraphicCircularClosedGaugeImage {
          /// A template for displaying a full-color circular image and a closed circular gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_circular_closed_gauge_image.description") }
        }
        public enum GraphicCircularClosedGaugeText {
          /// A template for displaying text inside a closed circular gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_circular_closed_gauge_text.description") }
        }
        public enum GraphicCircularImage {
          /// A template for displaying a full-color circular image.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_circular_image.description") }
        }
        public enum GraphicCircularOpenGaugeImage {
          /// A template for displaying a full-color circular image, an open gauge, and text.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_circular_open_gauge_image.description") }
        }
        public enum GraphicCircularOpenGaugeRangeText {
          /// A template for displaying text inside an open gauge, with leading and trailing text for the gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_circular_open_gauge_range_text.description") }
        }
        public enum GraphicCircularOpenGaugeSimpleText {
          /// A template for displaying text inside an open gauge, with a single piece of text for the gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_circular_open_gauge_simple_text.description") }
        }
        public enum GraphicCornerCircularImage {
          /// A template for displaying an image in the clock face’s corner.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_corner_circular_image.description") }
        }
        public enum GraphicCornerGaugeImage {
          /// A template for displaying an image and a gauge in the clock face’s corner.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_corner_gauge_image.description") }
        }
        public enum GraphicCornerGaugeText {
          /// A template for displaying text and a gauge in the clock face’s corner.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_corner_gauge_text.description") }
        }
        public enum GraphicCornerStackText {
          /// A template for displaying stacked text in the clock face’s corner.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_corner_stack_text.description") }
        }
        public enum GraphicCornerTextImage {
          /// A template for displaying an image and text in the clock face’s corner.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_corner_text_image.description") }
        }
        public enum GraphicRectangularLargeImage {
          /// A template for displaying a large rectangle containing header text and an image.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_rectangular_large_image.description") }
        }
        public enum GraphicRectangularStandardBody {
          /// A template for displaying a large rectangle containing text.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_rectangular_standard_body.description") }
        }
        public enum GraphicRectangularTextGauge {
          /// A template for displaying a large rectangle containing text and a gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.graphic_rectangular_text_gauge.description") }
        }
        public enum ModularLargeColumns {
          /// A template for displaying multiple columns of data.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_large_columns.description") }
        }
        public enum ModularLargeStandardBody {
          /// A template for displaying a header row and two lines of text
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_large_standard_body.description") }
        }
        public enum ModularLargeTable {
          /// A template for displaying a header row and columns
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_large_table.description") }
        }
        public enum ModularLargeTallBody {
          /// A template for displaying a header row and a tall row of body text.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_large_tall_body.description") }
        }
        public enum ModularSmallColumnsText {
          /// A template for displaying two rows and two columns of text
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_columns_text.description") }
        }
        public enum ModularSmallRingImage {
          /// A template for displaying an image encircled by a configurable progress ring
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_ring_image.description") }
        }
        public enum ModularSmallRingText {
          /// A template for displaying text encircled by a configurable progress ring
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_ring_text.description") }
        }
        public enum ModularSmallSimpleImage {
          /// A template for displaying an image.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_simple_image.description") }
        }
        public enum ModularSmallSimpleText {
          /// A template for displaying a small amount of text.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_simple_text.description") }
        }
        public enum ModularSmallStackImage {
          /// A template for displaying a single image with a short line of text below it.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_stack_image.description") }
        }
        public enum ModularSmallStackText {
          /// A template for displaying two strings stacked one on top of the other.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.modular_small_stack_text.description") }
        }
        public enum Style {
          /// Circular Image
          public static var circularImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.circular_image") }
          /// Circular Text
          public static var circularText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.circular_text") }
          /// Closed Gauge Image
          public static var closedGaugeImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.closed_gauge_image") }
          /// Closed Gauge Text
          public static var closedGaugeText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.closed_gauge_text") }
          /// Columns
          public static var columns: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.columns") }
          /// Columns Text
          public static var columnsText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.columns_text") }
          /// Flat
          public static var flat: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.flat") }
          /// Gauge Image
          public static var gaugeImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.gauge_image") }
          /// Gauge Text
          public static var gaugeText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.gauge_text") }
          /// Large Image
          public static var largeImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.large_image") }
          /// Open Gauge Image
          public static var openGaugeImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.open_gauge_image") }
          /// Open Gauge Range Text
          public static var openGaugeRangeText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.open_gauge_range_text") }
          /// Open Gauge Simple Text
          public static var openGaugeSimpleText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.open_gauge_simple_text") }
          /// Ring Image
          public static var ringImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.ring_image") }
          /// Ring Text
          public static var ringText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.ring_text") }
          /// Simple Image
          public static var simpleImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.simple_image") }
          /// Simple Text
          public static var simpleText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.simple_text") }
          /// Square
          public static var square: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.square") }
          /// Stack Image
          public static var stackImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.stack_image") }
          /// Stack Text
          public static var stackText: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.stack_text") }
          /// Standard Body
          public static var standardBody: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.standard_body") }
          /// Table
          public static var table: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.table") }
          /// Tall Body
          public static var tallBody: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.tall_body") }
          /// Text Gauge
          public static var textGauge: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.text_gauge") }
          /// Text Image
          public static var textImage: String { return L10n.tr("Localizable", "watch.labels.complication_template.style.text_image") }
        }
        public enum UtilitarianLargeFlat {
          /// A template for displaying an image and string in a single long line.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.utilitarian_large_flat.description") }
        }
        public enum UtilitarianSmallFlat {
          /// A template for displaying an image and text in a single line.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.utilitarian_small_flat.description") }
        }
        public enum UtilitarianSmallRingImage {
          /// A template for displaying an image encircled by a configurable progress ring
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.utilitarian_small_ring_image.description") }
        }
        public enum UtilitarianSmallRingText {
          /// A template for displaying text encircled by a configurable progress ring.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.utilitarian_small_ring_text.description") }
        }
        public enum UtilitarianSmallSquare {
          /// A template for displaying a single square image.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_template.utilitarian_small_square.description") }
        }
      }
      public enum ComplicationTextAreas {
        public enum Body1 {
          /// The main body text to display in the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.body1.description") }
          /// Body 1
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.body1.label") }
        }
        public enum Body2 {
          /// The secondary body text to display in the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.body2.description") }
          /// Body 2
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.body2.label") }
        }
        public enum Bottom {
          /// The text to display at the bottom of the gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.bottom.description") }
          /// Bottom
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.bottom.label") }
        }
        public enum Center {
          /// The text to display in the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.center.description") }
          /// Center
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.center.label") }
        }
        public enum Header {
          /// The header text to display in the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.header.description") }
          /// Header
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.header.label") }
        }
        public enum Inner {
          /// The inner text to display in the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.inner.description") }
          /// Inner
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.inner.label") }
        }
        public enum InsideRing {
          /// The text to display in the ring of the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.inside_ring.description") }
          /// Inside Ring
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.inside_ring.label") }
        }
        public enum Leading {
          /// The text to display on the leading edge of the gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.leading.description") }
          /// Leading
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.leading.label") }
        }
        public enum Line1 {
          /// The text to display on the top line of the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.line1.description") }
          /// Line 1
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.line1.label") }
        }
        public enum Line2 {
          /// The text to display on the bottom line of the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.line2.description") }
          /// Line 2
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.line2.label") }
        }
        public enum Outer {
          /// The outer text to display in the complication.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.outer.description") }
          /// Outer
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.outer.label") }
        }
        public enum Row1Column1 {
          /// The text to display in the first column of the first row.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row1_column1.description") }
          /// Row 1, Column 1
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row1_column1.label") }
        }
        public enum Row1Column2 {
          /// The text to display in the second column of the first row.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row1_column2.description") }
          /// Row 1, Column 2
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row1_column2.label") }
        }
        public enum Row2Column1 {
          /// The text to display in the first column of the second row.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row2_column1.description") }
          /// Row 2, Column 1
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row2_column1.label") }
        }
        public enum Row2Column2 {
          /// The text to display in the second column of the second row.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row2_column2.description") }
          /// Row 2, Column 2
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row2_column2.label") }
        }
        public enum Row3Column1 {
          /// The text to display in the first column of the third row.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row3_column1.description") }
          /// Row 3, Column 1
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row3_column1.label") }
        }
        public enum Row3Column2 {
          /// The text to display in the second column of the third row.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row3_column2.description") }
          /// Row 3, Column 2
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.row3_column2.label") }
        }
        public enum Trailing {
          /// The text to display on the trailing edge of the gauge.
          public static var description: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.trailing.description") }
          /// Trailing
          public static var label: String { return L10n.tr("Localizable", "watch.labels.complication_text_areas.trailing.label") }
        }
      }
      public enum SelectedPipeline {
        /// Pipeline
        public static var title: String { return L10n.tr("Localizable", "watch.labels.selected_pipeline.title") }
      }
    }
    public enum LightControls {
      /// Brightness
      public static var brightness: String { return L10n.tr("Localizable", "watch.light_controls.brightness") }
      /// Color
      public static var color: String { return L10n.tr("Localizable", "watch.light_controls.color") }
      /// Power
      public static var power: String { return L10n.tr("Localizable", "watch.light_controls.power") }
      /// Temperature
      public static var temperature: String { return L10n.tr("Localizable", "watch.light_controls.temperature") }
    }
    public enum LockControls {
      /// Lock
      public static var lock: String { return L10n.tr("Localizable", "watch.lock_controls.lock") }
      /// Open
      public static var `open`: String { return L10n.tr("Localizable", "watch.lock_controls.open") }
      /// Unlock
      public static var unlock: String { return L10n.tr("Localizable", "watch.lock_controls.unlock") }
      public enum OpenConfirmation {
        /// Are you sure you want to open "%@"?
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.lock_controls.open_confirmation.title", String(describing: p1))
        }
      }
    }
    public enum Relay {
      public enum Unanswered {
        /// The iPhone received the request but didn't report back in time. Check whether it ran before trying again.
        public static var message: String { return L10n.tr("Localizable", "watch.relay.unanswered.message") }
      }
    }
    public enum Settings {
      /// Auto
      public static var auto: String { return L10n.tr("Localizable", "watch.settings.auto") }
      /// Updated %@
      public static func lastUpdated(_ p1: Any) -> String {
        return L10n.tr("Localizable", "watch.settings.last_updated", String(describing: p1))
      }
      /// No servers synced yet. Open Home Assistant on your paired iPhone, then refresh from the Home screen.
      public static var noServers: String { return L10n.tr("Localizable", "watch.settings.no_servers") }
      /// Refresh
      public static var refresh: String { return L10n.tr("Localizable", "watch.settings.refresh") }
      /// Settings
      public static var title: String { return L10n.tr("Localizable", "watch.settings.title") }
      public enum ClientCertificate {
        /// Available on this Watch
        public static var availableOnWatch: String { return L10n.tr("Localizable", "watch.settings.client_certificate.available_on_watch") }
        /// Open Home Assistant on your iPhone to import the certificate, then refresh here.
        public static var importInstructions: String { return L10n.tr("Localizable", "watch.settings.client_certificate.import_instructions") }
        /// Not configured
        public static var `none`: String { return L10n.tr("Localizable", "watch.settings.client_certificate.none") }
        public enum RemoveFromWatch {
          /// The certificate will be removed from this Watch only. Your iPhone keeps it, and refreshing re-adds it to the Watch.
          public static var message: String { return L10n.tr("Localizable", "watch.settings.client_certificate.remove_from_watch.message") }
          /// Remove
          public static var remove: String { return L10n.tr("Localizable", "watch.settings.client_certificate.remove_from_watch.remove") }
          /// Remove from this Watch?
          public static var title: String { return L10n.tr("Localizable", "watch.settings.client_certificate.remove_from_watch.title") }
        }
      }
      public enum ClientEvents {
        /// Clear
        public static var clear: String { return L10n.tr("Localizable", "watch.settings.client_events.clear") }
        /// No events recorded yet.
        public static var empty: String { return L10n.tr("Localizable", "watch.settings.client_events.empty") }
        /// Send to iPhone
        public static var sendToPhone: String { return L10n.tr("Localizable", "watch.settings.client_events.send_to_phone") }
        /// Share
        public static var share: String { return L10n.tr("Localizable", "watch.settings.client_events.share") }
        /// Logs
        public static var title: String { return L10n.tr("Localizable", "watch.settings.client_events.title") }
        public enum SendToPhone {
          /// Sending logs to the iPhone failed: %@
          public static func failure(_ p1: Any) -> String {
            return L10n.tr("Localizable", "watch.settings.client_events.send_to_phone.failure", String(describing: p1))
          }
          /// Logs sent. On the iPhone, use Settings → Debug → Export Log Files to share them.
          public static var success: String { return L10n.tr("Localizable", "watch.settings.client_events.send_to_phone.success") }
        }
      }
      public enum Complications {
        /// No complications configured yet.
        public static var empty: String { return L10n.tr("Localizable", "watch.settings.complications.empty") }
        /// Fetches each complication's current value directly from Home Assistant. This needs a reachable server URL (local network or a remote/Cloud URL).
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.complications.footer") }
        /// Fetches each complication's current value directly from Home Assistant. This needs a reachable server URL (local network or a remote/%@ URL).
        public static func footerLink(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.settings.complications.footer_link", String(describing: p1))
        }
        /// Last attempt: %@
        public static func lastAttempt(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.settings.complications.last_attempt", String(describing: p1))
        }
        /// Tap a complication to see when it last updated and to retry.
        public static var listFooter: String { return L10n.tr("Localizable", "watch.settings.complications.list_footer") }
        /// Not yet updated
        public static var never: String { return L10n.tr("Localizable", "watch.settings.complications.never") }
        /// Details
        public static var reasonHeader: String { return L10n.tr("Localizable", "watch.settings.complications.reason_header") }
        /// Refresh Now
        public static var refresh: String { return L10n.tr("Localizable", "watch.settings.complications.refresh") }
        /// Refresh All
        public static var refreshAll: String { return L10n.tr("Localizable", "watch.settings.complications.refresh_all") }
        /// Refreshing…
        public static var refreshing: String { return L10n.tr("Localizable", "watch.settings.complications.refreshing") }
        /// Retry
        public static var retry: String { return L10n.tr("Localizable", "watch.settings.complications.retry") }
        /// Retrying…
        public static var retrying: String { return L10n.tr("Localizable", "watch.settings.complications.retrying") }
        /// Status
        public static var statusHeader: String { return L10n.tr("Localizable", "watch.settings.complications.status_header") }
        /// Complications
        public static var title: String { return L10n.tr("Localizable", "watch.settings.complications.title") }
        public enum Status {
          /// Showing cached value
          public static var cached: String { return L10n.tr("Localizable", "watch.settings.complications.status.cached") }
          /// Failed
          public static var failed: String { return L10n.tr("Localizable", "watch.settings.complications.status.failed") }
          /// Updated
          public static var live: String { return L10n.tr("Localizable", "watch.settings.complications.status.live") }
        }
      }
      public enum DeleteLocalData {
        /// Couldn't delete local data
        public static var error: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.error") }
        /// Removes the offline database and cached data stored on this Watch only.
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.footer") }
        /// Local data deleted
        public static var success: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.success") }
        /// Delete Local Data
        public static var title: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.title") }
        public enum Confirm {
          /// Delete
          public static var delete: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.confirm.delete") }
          /// This deletes the offline database and cached files stored on this Watch. Your iPhone and servers aren't affected. Refresh from the Home screen to sync again.
          public static var message: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.confirm.message") }
          /// Delete local data?
          public static var title: String { return L10n.tr("Localizable", "watch.settings.delete_local_data.confirm.title") }
        }
      }
      public enum Developer {
        /// Developer
        public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.title") }
        public enum AllowChoosingRoute {
          /// Shows the "Perform action using" picker in Settings. When off, actions always use automatic routing.
          public static var footer: String { return L10n.tr("Localizable", "watch.settings.developer.allow_choosing_route.footer") }
          /// Allow choosing route
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.allow_choosing_route.title") }
        }
        public enum AudioProbe {
          /// Experiment: keep an audio session active during the direct sync to test whether it lets the websocket connect on this watch. Plays a quiet tone while syncing.
          public static var footer: String { return L10n.tr("Localizable", "watch.settings.developer.audio_probe.footer") }
          /// Audio session probe
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.audio_probe.title") }
        }
        public enum ComplicationRefreshNotifications {
          /// Posts a notification when complications start reloading their data and when they finish, saying whether each reload succeeded or why it failed. Covers reloads by the app and by the widget itself.
          public static var footer: String { return L10n.tr("Localizable", "watch.settings.developer.complication_refresh_notifications.footer") }
          /// Complication reload alerts
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.complication_refresh_notifications.title") }
        }
        public enum DirectSync {
          /// Fetch this watch's data directly from Home Assistant over websocket instead of syncing through the iPhone. Experimental: most watches don't allow websocket connections, in which case data stops updating until this is turned off.
          public static var footer: String { return L10n.tr("Localizable", "watch.settings.developer.direct_sync.footer") }
          /// Direct server sync
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.direct_sync.title") }
        }
        public enum IphoneUnreachableIcon {
          /// Shows an iPhone icon with a slash in the Home header while the paired iPhone is unreachable. Actions run from the watch itself, so this is only useful when debugging the iPhone link.
          public static var footer: String { return L10n.tr("Localizable", "watch.settings.developer.iphone_unreachable_icon.footer") }
          /// Show iPhone unreachable icon
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.iphone_unreachable_icon.title") }
        }
        public enum VerboseExecution {
          /// Shows a live log describing every step while an item runs.
          public static var footer: String { return L10n.tr("Localizable", "watch.settings.developer.verbose_execution.footer") }
          /// Verbose item execution
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.verbose_execution.title") }
        }
        public enum Warning {
          /// These options are for debugging. Only use them when guided by a developer.
          public static var message: String { return L10n.tr("Localizable", "watch.settings.developer.warning.message") }
          /// Warning
          public static var title: String { return L10n.tr("Localizable", "watch.settings.developer.warning.title") }
        }
      }
      public enum Location {
        /// Your Apple Watch reports its location to Home Assistant on its own, as a separate device from your iPhone. Zone only sends just the zone it's in. Nothing is sent until you choose.
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.location.footer") }
        /// Home Assistant can't access this Apple Watch's location. Allow it in the Settings app on your Apple Watch, under Privacy & Security > Location Services.
        public static var permissionDenied: String { return L10n.tr("Localizable", "watch.settings.location.permission_denied") }
        /// Each server receives the location you choose for it.
        public static var serversFooter: String { return L10n.tr("Localizable", "watch.settings.location.servers_footer") }
        /// Location
        public static var title: String { return L10n.tr("Localizable", "watch.settings.location.title") }
      }
      public enum NoItems {
        public enum Phone {
          /// No items configured, please choose items below.
          public static var title: String { return L10n.tr("Localizable", "watch.settings.no_items.phone.title") }
        }
      }
      public enum PerformAction {
        /// Where actions run. Auto uses your iPhone when it's nearby, otherwise the Apple Watch connects directly to Home Assistant.
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.perform_action.footer") }
        /// iPhone
        public static var iphone: String { return L10n.tr("Localizable", "watch.settings.perform_action.iphone") }
        /// Perform action using
        public static var title: String { return L10n.tr("Localizable", "watch.settings.perform_action.title") }
      }
      public enum RestartApp {
        /// This closes the app immediately. You'll need to reopen it manually.
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.restart_app.footer") }
        /// Restart App
        public static var title: String { return L10n.tr("Localizable", "watch.settings.restart_app.title") }
      }
      public enum Sensors {
        /// Your Apple Watch reports these to Home Assistant on its own, as a separate device from your iPhone. Nothing is sent until you switch a sensor on.
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.sensors.footer") }
        /// Last error: %@
        public static func lastError(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.settings.sensors.last_error", String(describing: p1))
        }
        /// Last sent %@
        public static func lastSent(_ p1: Any) -> String {
          return L10n.tr("Localizable", "watch.settings.sensors.last_sent", String(describing: p1))
        }
        /// Not sent yet
        public static var neverSent: String { return L10n.tr("Localizable", "watch.settings.sensors.never_sent") }
        /// Status
        public static var statusHeader: String { return L10n.tr("Localizable", "watch.settings.sensors.status_header") }
        /// Sensors
        public static var title: String { return L10n.tr("Localizable", "watch.settings.sensors.title") }
      }
      public enum Server {
        /// Needs attention
        public static var needsAttention: String { return L10n.tr("Localizable", "watch.settings.server.needs_attention") }
      }
      public enum Servers {
        /// Servers
        public static var header: String { return L10n.tr("Localizable", "watch.settings.servers.header") }
      }
      public enum Troubleshooting {
        /// Troubleshooting
        public static var title: String { return L10n.tr("Localizable", "watch.settings.troubleshooting.title") }
        public enum Connection {
          /// The connection between your iPhone and Apple Watch can sometimes get stuck. Restarting both devices usually fixes it.
          public static var message: String { return L10n.tr("Localizable", "watch.settings.troubleshooting.connection.message") }
          /// Connection Issues
          public static var title: String { return L10n.tr("Localizable", "watch.settings.troubleshooting.connection.title") }
        }
      }
      public enum UrlOverride {
        /// Which URL the Apple Watch uses when it connects directly to this server. Auto follows your network.
        public static var footer: String { return L10n.tr("Localizable", "watch.settings.url_override.footer") }
        /// Always use
        public static var title: String { return L10n.tr("Localizable", "watch.settings.url_override.title") }
      }
    }
    public enum Sync {
      /// %1$li/%2$li
      public static func progress(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "watch.sync.progress", p1, p2)
      }
      /// Try Again
      public static var retry: String { return L10n.tr("Localizable", "watch.sync.retry") }
      /// Starting sync…
      public static var starting: String { return L10n.tr("Localizable", "watch.sync.starting") }
      public enum Error {
        /// We couldn't connect to your iPhone. Open the Home Assistant app on your iPhone, then tap the reload button here on your Watch.
        public static var connectionFailed: String { return L10n.tr("Localizable", "watch.sync.error.connection_failed") }
        /// Received incomplete data from iPhone. Please try again.
        public static var data: String { return L10n.tr("Localizable", "watch.sync.error.data") }
        /// Sync failed. Please try again.
        public static var generic: String { return L10n.tr("Localizable", "watch.sync.error.generic") }
        /// Couldn't reach your Home Assistant server from this watch. Check the watch's connection and try again.
        public static var serverUnreachable: String { return L10n.tr("Localizable", "watch.sync.error.server_unreachable") }
        /// Sync Failed
        public static var title: String { return L10n.tr("Localizable", "watch.sync.error.title") }
        /// Can't reach your iPhone. Open Home Assistant on it, keep it nearby, and try again.
        public static var unreachable: String { return L10n.tr("Localizable", "watch.sync.error.unreachable") }
      }
      public enum NotReachable {
        /// Open the Home Assistant app on your iPhone and keep it nearby. Your complications will still refresh in the background once it becomes reachable.
        public static var message: String { return L10n.tr("Localizable", "watch.sync.not_reachable.message") }
        /// iPhone Not Reachable
        public static var title: String { return L10n.tr("Localizable", "watch.sync.not_reachable.title") }
      }
    }
  }

  public enum WebView {
    public enum AddTo {
      public enum Option {
        public enum AppleWatch {
          /// Apple Watch
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.AppleWatch.title") }
        }
        public enum CarPlay {
          /// CarPlay
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.CarPlay.title") }
        }
        public enum Deeplink {
          /// Deeplink
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.Deeplink.title") }
        }
        public enum MacToolbar {
          /// Mac Toolbar
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.MacToolbar.title") }
        }
        public enum NfcTag {
          /// NFC Tag
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.NfcTag.title") }
        }
        public enum WatchComplication {
          /// Watch Complication
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.WatchComplication.title") }
        }
        public enum Widget {
          /// Widget
          public static var title: String { return L10n.tr("Localizable", "web_view.add_to.option.Widget.title") }
        }
      }
    }
    public enum EmptyState {
      /// Please check your connection or try again later. If Home Assistant is restarting it will reconnect after it is back online.
      public static var body: String { return L10n.tr("Localizable", "web_view.empty_state.body") }
      /// Clean cache and reload
      public static var cleanCacheAndReloadButton: String { return L10n.tr("Localizable", "web_view.empty_state.clean_cache_and_reload_button") }
      /// Open App settings
      public static var openSettingsButton: String { return L10n.tr("Localizable", "web_view.empty_state.open_settings_button") }
      /// Re-authenticate
      public static var reauthenticateButton: String { return L10n.tr("Localizable", "web_view.empty_state.reauthenticate_button") }
      /// Retry
      public static var retryButton: String { return L10n.tr("Localizable", "web_view.empty_state.retry_button") }
      /// You're disconnected
      public static var title: String { return L10n.tr("Localizable", "web_view.empty_state.title") }
      public enum AnsweredByAnotherServer {
        /// This address reached a Home Assistant system that doesn't know this device. This usually happens when two systems, such as an old one or a restored backup, are connected to the same Home Assistant Link. Disconnect the other one from Home Assistant Link, then log in again.
        public static var body: String { return L10n.tr("Localizable", "web_view.empty_state.answered_by_another_server.body") }
        /// Two Home Assistant systems share this address
        public static var title: String { return L10n.tr("Localizable", "web_view.empty_state.answered_by_another_server.title") }
      }
      public enum ClientCertificate {
        /// Import certificate
        public static var importButton: String { return L10n.tr("Localizable", "web_view.empty_state.client_certificate.import_button") }
        public enum Rejected {
          /// %@ refused the client certificate configured on this device. It may have expired, been revoked or been replaced on the server. Import a valid certificate file (.p12 or .pfx) to continue.
          public static func body(_ p1: Any) -> String {
            return L10n.tr("Localizable", "web_view.empty_state.client_certificate.rejected.body", String(describing: p1))
          }
          /// Certificate rejected
          public static var title: String { return L10n.tr("Localizable", "web_view.empty_state.client_certificate.rejected.title") }
        }
        public enum Required {
          /// %@ requires a client certificate (mTLS), but none is configured for this server on this device. Import your certificate file (.p12 or .pfx) to continue.
          public static func body(_ p1: Any) -> String {
            return L10n.tr("Localizable", "web_view.empty_state.client_certificate.required.body", String(describing: p1))
          }
          /// Certificate required
          public static var title: String { return L10n.tr("Localizable", "web_view.empty_state.client_certificate.required.title") }
        }
      }
      public enum LoggedOut {
        /// You have been signed out of this server. Log in again to continue using it on this device.
        public static var body: String { return L10n.tr("Localizable", "web_view.empty_state.logged_out.body") }
        /// Log in
        public static var loginButton: String { return L10n.tr("Localizable", "web_view.empty_state.logged_out.login_button") }
        /// You're logged out
        public static var title: String { return L10n.tr("Localizable", "web_view.empty_state.logged_out.title") }
      }
      public enum ServerCertificate {
        public enum Untrusted {
          /// %@ uses a certificate this device doesn't trust, such as a self-signed one or one from your own certificate authority. Trust it only if you set up this certificate yourself.
          public static func body(_ p1: Any) -> String {
            return L10n.tr("Localizable", "web_view.empty_state.server_certificate.untrusted.body", String(describing: p1))
          }
          /// Certificate not trusted
          public static var title: String { return L10n.tr("Localizable", "web_view.empty_state.server_certificate.untrusted.title") }
          /// Trust certificate
          public static var trustButton: String { return L10n.tr("Localizable", "web_view.empty_state.server_certificate.untrusted.trust_button") }
        }
      }
    }
    public enum NoUrlAvailable {
      /// 🔐  Due to your security choices, there's no URL that we are allowed to use. 
      /// 
      ///  ➡️  Please open the App settings and update your security choices or URLs.
      public static var body: String { return L10n.tr("Localizable", "web_view.no_url_available.body") }
      /// We can't connect to Home Assistant
      public static var title: String { return L10n.tr("Localizable", "web_view.no_url_available.title") }
      public enum PrimaryButton {
        /// Open App settings
        public static var title: String { return L10n.tr("Localizable", "web_view.no_url_available.primary_button.title") }
      }
    }
    public enum ServerSelection {
      /// Choose server
      public static var title: String { return L10n.tr("Localizable", "web_view.server_selection.title") }
    }
    public enum UniqueServerSelection {
      /// Choose one server
      public static var title: String { return L10n.tr("Localizable", "web_view.unique_server_selection.title") }
    }
  }

  public enum WebrtcPlayer {
    public enum KnownIssues {
      /// Known Issues
      public static var title: String { return L10n.tr("Localizable", "webrtc_player.known_issues.title") }
    }
  }

  public enum WhatsNew {
    /// What's New in The Companion App
    public static var title: String { return L10n.tr("Localizable", "whats_new.title") }
    /// Version %@
    public static func versionFormat(_ p1: Any) -> String {
      return L10n.tr("Localizable", "whats_new.version_format", String(describing: p1))
    }
    public enum AppSupportUpdate {
      /// App support update
      public static var title: String { return L10n.tr("Localizable", "whats_new.app_support_update.title") }
    }
    public enum Item {
      /// Opens an article
      public static var opensArticleHint: String { return L10n.tr("Localizable", "whats_new.item.opens_article_hint") }
      /// Opens a link
      public static var opensLinkHint: String { return L10n.tr("Localizable", "whats_new.item.opens_link_hint") }
    }
  }

  public enum Widgets {
    /// Refresh widget
    public static var refreshTitle: String { return L10n.tr("Localizable", "widgets.refresh_title") }
    public enum Action {
      public enum Name {
        /// Activate
        public static var activate: String { return L10n.tr("Localizable", "widgets.action.name.activate") }
        /// Assist
        public static var assist: String { return L10n.tr("Localizable", "widgets.action.name.assist") }
        /// Close
        public static var close: String { return L10n.tr("Localizable", "widgets.action.name.close") }
        /// Default
        public static var `default`: String { return L10n.tr("Localizable", "widgets.action.name.default") }
        /// Default (%@)
        public static func defaultAction(_ p1: Any) -> String {
          return L10n.tr("Localizable", "widgets.action.name.default_action_%@", String(describing: p1))
        }
        /// Lock
        public static var lock: String { return L10n.tr("Localizable", "widgets.action.name.lock") }
        /// Main action
        public static var mainAction: String { return L10n.tr("Localizable", "widgets.action.name.main_action") }
        /// More info
        public static var moreInfoDialog: String { return L10n.tr("Localizable", "widgets.action.name.moreInfoDialog") }
        /// Navigate
        public static var navigate: String { return L10n.tr("Localizable", "widgets.action.name.navigate") }
        /// Nothing
        public static var nothing: String { return L10n.tr("Localizable", "widgets.action.name.nothing") }
        /// Open
        public static var `open`: String { return L10n.tr("Localizable", "widgets.action.name.open") }
        /// Perform action
        public static var performAction: String { return L10n.tr("Localizable", "widgets.action.name.perform_action") }
        /// Press
        public static var press: String { return L10n.tr("Localizable", "widgets.action.name.press") }
        /// Run
        public static var run: String { return L10n.tr("Localizable", "widgets.action.name.run") }
        /// Run Script
        public static var runScript: String { return L10n.tr("Localizable", "widgets.action.name.run_script") }
        /// Toggle
        public static var toggle: String { return L10n.tr("Localizable", "widgets.action.name.toggle") }
        /// Trigger
        public static var trigger: String { return L10n.tr("Localizable", "widgets.action.name.trigger") }
        /// Turn off
        public static var turnOff: String { return L10n.tr("Localizable", "widgets.action.name.turn_off") }
        /// Turn on
        public static var turnOn: String { return L10n.tr("Localizable", "widgets.action.name.turn_on") }
        /// Unlock
        public static var unlock: String { return L10n.tr("Localizable", "widgets.action.name.unlock") }
        /// URL
        public static var url: String { return L10n.tr("Localizable", "widgets.action.name.url") }
      }
    }
    public enum Actions {
      /// Perform Home Assistant actions.
      public static var description: String { return L10n.tr("Localizable", "widgets.actions.description") }
      /// No Actions Configured
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.actions.not_configured") }
      /// Actions
      public static var title: String { return L10n.tr("Localizable", "widgets.actions.title") }
      public enum Parameters {
        /// Action
        public static var action: String { return L10n.tr("Localizable", "widgets.actions.parameters.action") }
      }
    }
    public enum Areas {
      /// Show the areas of your home, floor by floor.
      public static var description: String { return L10n.tr("Localizable", "widgets.areas.description") }
      /// More areas
      public static var nextPage: String { return L10n.tr("Localizable", "widgets.areas.next_page") }
      /// Other areas
      public static var otherAreas: String { return L10n.tr("Localizable", "widgets.areas.other_areas") }
      /// Previous areas
      public static var previousPage: String { return L10n.tr("Localizable", "widgets.areas.previous_page") }
      /// Areas
      public static var title: String { return L10n.tr("Localizable", "widgets.areas.title") }
      public enum Empty {
        /// No areas found on this server.
        public static var description: String { return L10n.tr("Localizable", "widgets.areas.empty.description") }
      }
      public enum Page {
        /// Show other areas
        public static var title: String { return L10n.tr("Localizable", "widgets.areas.page.title") }
      }
    }
    public enum Assist {
      /// Ask Assist
      public static var actionTitle: String { return L10n.tr("Localizable", "widgets.assist.action_title") }
      /// Open Assist in the app
      public static var description: String { return L10n.tr("Localizable", "widgets.assist.description") }
      /// No Pipelines Configured
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.assist.not_configured") }
      /// Assist
      public static var title: String { return L10n.tr("Localizable", "widgets.assist.title") }
      /// Configure
      public static var unknownConfiguration: String { return L10n.tr("Localizable", "widgets.assist.unknown_configuration") }
    }
    public enum Automation {
      public enum Trigger {
        /// Trigger automation
        public static var title: String { return L10n.tr("Localizable", "widgets.automation.trigger.title") }
      }
    }
    public enum Automations {
      /// Run Automation
      public static var description: String { return L10n.tr("Localizable", "widgets.automations.description") }
    }
    public enum Button {
      /// Reload all widgets
      public static var reloadTimeline: String { return L10n.tr("Localizable", "widgets.button.reload_timeline") }
    }
    public enum Calendar {
      /// All-day
      public static var allDay: String { return L10n.tr("Localizable", "widgets.calendar.all_day") }
      /// See what is coming up on your calendars.
      public static var description: String { return L10n.tr("Localizable", "widgets.calendar.description") }
      /// No upcoming events
      public static var noEvents: String { return L10n.tr("Localizable", "widgets.calendar.no_events") }
      /// Refresh Calendar
      public static var refreshTitle: String { return L10n.tr("Localizable", "widgets.calendar.refresh_title") }
      /// Edit widget to select calendars.
      public static var selectCalendars: String { return L10n.tr("Localizable", "widgets.calendar.select_calendars") }
      /// Calendar
      public static var title: String { return L10n.tr("Localizable", "widgets.calendar.title") }
      /// Today
      public static var today: String { return L10n.tr("Localizable", "widgets.calendar.today") }
      /// Tomorrow
      public static var tomorrow: String { return L10n.tr("Localizable", "widgets.calendar.tomorrow") }
      public enum Parameter {
        /// Calendars
        public static var calendars: String { return L10n.tr("Localizable", "widgets.calendar.parameter.calendars") }
        /// Show calendar name
        public static var showCalendarName: String { return L10n.tr("Localizable", "widgets.calendar.parameter.show_calendar_name") }
      }
    }
    public enum CommonlyUsedEntities {
      /// Display your commonly used entities based on your usage patterns.
      public static var description: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.description") }
      /// Common Controls
      public static var title: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.title") }
      public enum Empty {
        /// No commonly used entities found. Use Home Assistant to build your usage history.
        public static var description: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.empty.description") }
      }
      public enum ExcludeDomains {
        public enum Param {
          /// Entities of the selected domains are never displayed.
          public static var description: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.exclude_domains.param.description") }
          /// Exclude domains
          public static var title: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.exclude_domains.param.title") }
        }
      }
      public enum IncludeDomains {
        public enum Param {
          /// When domains are selected, only entities of those domains are displayed.
          public static var description: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.include_domains.param.description") }
          /// Include domains
          public static var title: String { return L10n.tr("Localizable", "widgets.commonly_used_entities.include_domains.param.title") }
        }
      }
    }
    public enum ContentSource {
      /// Complication
      public static var complication: String { return L10n.tr("Localizable", "widgets.content_source.complication") }
      /// Entity
      public static var entity: String { return L10n.tr("Localizable", "widgets.content_source.entity") }
      /// Template
      public static var template: String { return L10n.tr("Localizable", "widgets.content_source.template") }
      /// Source
      public static var title: String { return L10n.tr("Localizable", "widgets.content_source.title") }
    }
    public enum Controls {
      public enum Assist {
        /// Open Assist in Home Assistant app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.assist.description") }
        /// Assist
        public static var title: String { return L10n.tr("Localizable", "widgets.controls.assist.title") }
        public enum Pipeline {
          /// Choose a pipeline
          public static var placeholder: String { return L10n.tr("Localizable", "widgets.controls.assist.pipeline.placeholder") }
        }
      }
      public enum Automation {
        /// Run automation
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.automation.description") }
        /// Automation
        public static var displayName: String { return L10n.tr("Localizable", "widgets.controls.automation.display_name") }
      }
      public enum Automations {
        /// Choose automation
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.automations.pending_configuration") }
      }
      public enum Button {
        /// Press button
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.button.description") }
        /// Choose button
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.button.pending_configuration") }
        /// Button
        public static var title: String { return L10n.tr("Localizable", "widgets.controls.button.title") }
      }
      public enum Cover {
        /// Toggle cover
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.cover.description") }
        /// Choose cover
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.cover.pending_configuration") }
        /// Cover
        public static var title: String { return L10n.tr("Localizable", "widgets.controls.cover.title") }
      }
      public enum Fan {
        /// Turn on/off your fan
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.fan.description") }
        /// Choose fan
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.fan.pending_configuration") }
        /// Fan
        public static var title: String { return L10n.tr("Localizable", "widgets.controls.fan.title") }
      }
      public enum Light {
        /// Turn on/off your light
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.light.description") }
        /// Choose light
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.light.pending_configuration") }
        /// Light
        public static var title: String { return L10n.tr("Localizable", "widgets.controls.light.title") }
      }
      public enum OpenCamera {
        /// Opens the selected camera entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_camera.description") }
        /// Choose camera
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_camera.pending_configuration") }
        public enum Configuration {
          /// Open Camera
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_camera.configuration.title") }
          public enum Parameter {
            /// Camera
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_camera.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenCamerasList {
        /// Opens a list of all cameras
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_cameras_list.description") }
      }
      public enum OpenCover {
        /// Opens the selected cover entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_cover.description") }
        public enum Configuration {
          /// Open Cover
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_cover.configuration.title") }
          public enum Parameter {
            /// Cover
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_cover.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenCoverEntity {
        /// Choose cover
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_cover_entity.pending_configuration") }
      }
      public enum OpenEntity {
        /// Choose entity
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_entity.pending_configuration") }
        public enum Configuration {
          /// Open Entity
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_entity.configuration.title") }
          public enum Parameter {
            /// Entity
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_entity.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenExperimentalDashboard {
        /// Opens the experimental dashboard for the selected server
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_experimental_dashboard.description") }
        public enum Configuration {
          /// Open Experimental Dashboard
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_experimental_dashboard.configuration.title") }
          public enum Parameter {
            /// Server
            public static var server: String { return L10n.tr("Localizable", "widgets.controls.open_experimental_dashboard.configuration.parameter.server") }
          }
        }
      }
      public enum OpenInputBoolean {
        /// Opens the selected input boolean entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_input_boolean.description") }
        /// Choose input boolean
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_input_boolean.pending_configuration") }
        public enum Configuration {
          /// Open Input Boolean
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_input_boolean.configuration.title") }
          public enum Parameter {
            /// Input Boolean
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_input_boolean.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenLight {
        /// Opens the selected light entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_light.description") }
        /// Choose light
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_light.pending_configuration") }
        public enum Configuration {
          /// Open Light
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_light.configuration.title") }
          public enum Parameter {
            /// Light
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_light.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenLock {
        /// Opens the selected lock entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_lock.description") }
        /// Choose lock
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_lock.pending_configuration") }
        public enum Configuration {
          /// Open Lock
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_lock.configuration.title") }
          public enum Parameter {
            /// Lock
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_lock.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenPage {
        /// Choose page
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_page.pending_configuration") }
        public enum Configuration {
          /// Open Page
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_page.configuration.title") }
          public enum Parameter {
            /// Page
            public static var page: String { return L10n.tr("Localizable", "widgets.controls.open_page.configuration.parameter.page") }
          }
        }
      }
      public enum OpenSensor {
        /// Opens the selected sensor entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_sensor.description") }
        /// Choose sensor
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_sensor.pending_configuration") }
        public enum Configuration {
          /// Open Sensor
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_sensor.configuration.title") }
          public enum Parameter {
            /// Sensor
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_sensor.configuration.parameter.entity") }
          }
        }
      }
      public enum OpenSwitch {
        /// Opens the selected switch entity inside the app
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.open_switch.description") }
        /// Choose switch
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.open_switch.pending_configuration") }
        public enum Configuration {
          /// Open Switch
          public static var title: String { return L10n.tr("Localizable", "widgets.controls.open_switch.configuration.title") }
          public enum Parameter {
            /// Switch
            public static var entity: String { return L10n.tr("Localizable", "widgets.controls.open_switch.configuration.parameter.entity") }
          }
        }
      }
      public enum Scene {
        /// Run scene
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.scene.description") }
        /// Scene
        public static var displayName: String { return L10n.tr("Localizable", "widgets.controls.scene.display_name") }
      }
      public enum Scenes {
        /// Choose scene
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.scenes.pending_configuration") }
      }
      public enum Script {
        /// Run script
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.script.description") }
        /// Script
        public static var displayName: String { return L10n.tr("Localizable", "widgets.controls.script.display_name") }
      }
      public enum Scripts {
        /// Choose script
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.scripts.pending_configuration") }
      }
      public enum Switch {
        /// Turn on/off your switch
        public static var description: String { return L10n.tr("Localizable", "widgets.controls.switch.description") }
        /// Choose switch
        public static var pendingConfiguration: String { return L10n.tr("Localizable", "widgets.controls.switch.pending_configuration") }
        /// Switch
        public static var title: String { return L10n.tr("Localizable", "widgets.controls.switch.title") }
      }
    }
    public enum Custom {
      /// Create widgets with your own style
      public static var subtitle: String { return L10n.tr("Localizable", "widgets.custom.subtitle") }
      /// Custom widgets
      public static var title: String { return L10n.tr("Localizable", "widgets.custom.title") }
      public enum IntentActivateFailed {
        /// Please try again
        public static var body: String { return L10n.tr("Localizable", "widgets.custom.intent_activate_failed.body") }
        /// Failed to 'activate' entity
        public static var title: String { return L10n.tr("Localizable", "widgets.custom.intent_activate_failed.title") }
      }
      public enum IntentPerformActionFailed {
        /// Please try again
        public static var body: String { return L10n.tr("Localizable", "widgets.custom.intent_perform_action_failed.body") }
        /// Failed to perform action
        public static var title: String { return L10n.tr("Localizable", "widgets.custom.intent_perform_action_failed.title") }
      }
      public enum IntentPressFailed {
        /// Please try again
        public static var body: String { return L10n.tr("Localizable", "widgets.custom.intent_press_failed.body") }
        /// Failed to 'press' entity
        public static var title: String { return L10n.tr("Localizable", "widgets.custom.intent_press_failed.title") }
      }
      public enum IntentToggleFailed {
        /// Please try again
        public static var body: String { return L10n.tr("Localizable", "widgets.custom.intent_toggle_failed.body") }
        /// Failed to 'toggle' entity
        public static var title: String { return L10n.tr("Localizable", "widgets.custom.intent_toggle_failed.title") }
      }
      public enum RequireConfirmation {
        /// Widget confirmation and state display are currently in BETA, if you experience issues please disable 'Require confirmation' and save.
        public static var footer: String { return L10n.tr("Localizable", "widgets.custom.require_confirmation.footer") }
      }
      public enum ServerUnreachable {
        /// Home Assistant could not be reached, please check your app server settings and connection security level.
        public static var body: String { return L10n.tr("Localizable", "widgets.custom.server_unreachable.body") }
        /// Home Assistant could not be reached
        public static var title: String { return L10n.tr("Localizable", "widgets.custom.server_unreachable.title") }
      }
      public enum ShowLastUpdateTime {
        public enum Param {
          /// Show last update time
          public static var title: String { return L10n.tr("Localizable", "widgets.custom.show_last_update_time.param.title") }
        }
      }
      public enum ShowStates {
        /// Displaying latest states is not 100% guaranteed, you can give it a try and check the companion App documentation for more information.
        public static func description(_ p1: Float) -> String {
          return L10n.tr("Localizable", "widgets.custom.show_states.description", p1)
        }
        public enum Param {
          /// Show states (BETA)
          public static var title: String { return L10n.tr("Localizable", "widgets.custom.show_states.param.title") }
          /// Show states
          public static var titleNoBeta: String { return L10n.tr("Localizable", "widgets.custom.show_states.param.title_no_beta") }
        }
      }
      public enum ShowUpdateTime {
        /// Last update:
        public static var title: String { return L10n.tr("Localizable", "widgets.custom.show_update_time.title") }
      }
    }
    public enum Details {
      /// Display states using from Home Assistant in text
      public static var description: String { return L10n.tr("Localizable", "widgets.details.description") }
      /// Display an entity, a watch complication, or a template from Home Assistant as text
      public static var galleryDescription: String { return L10n.tr("Localizable", "widgets.details.gallery_description") }
      /// Details
      public static var title: String { return L10n.tr("Localizable", "widgets.details.title") }
      public enum Parameters {
        /// Action
        public static var action: String { return L10n.tr("Localizable", "widgets.details.parameters.action") }
        /// Details Text Template (only in rectangular family)
        public static var detailsTemplate: String { return L10n.tr("Localizable", "widgets.details.parameters.details_template") }
        /// Lower Text Template
        public static var lowerTemplate: String { return L10n.tr("Localizable", "widgets.details.parameters.lower_template") }
        /// Run Script (only in rectangular family)
        public static var runScript: String { return L10n.tr("Localizable", "widgets.details.parameters.run_script") }
        /// Script
        public static var script: String { return L10n.tr("Localizable", "widgets.details.parameters.script") }
        /// Server
        public static var server: String { return L10n.tr("Localizable", "widgets.details.parameters.server") }
        /// Upper Text Template
        public static var upperTemplate: String { return L10n.tr("Localizable", "widgets.details.parameters.upper_template") }
      }
    }
    public enum Energy {
      /// Battery
      public static var battery: String { return L10n.tr("Localizable", "widgets.energy.battery") }
      /// Show your energy dashboard at a glance.
      public static var description: String { return L10n.tr("Localizable", "widgets.energy.description") }
      /// Grid
      public static var electricity: String { return L10n.tr("Localizable", "widgets.energy.electricity") }
      /// Gas
      public static var gas: String { return L10n.tr("Localizable", "widgets.energy.gas") }
      /// Grid
      public static var grid: String { return L10n.tr("Localizable", "widgets.energy.grid") }
      /// No connection available, review your Home Assistant URL configuration
      public static var noConnection: String { return L10n.tr("Localizable", "widgets.energy.no_connection") }
      /// No energy data
      public static var noData: String { return L10n.tr("Localizable", "widgets.energy.no_data") }
      /// No energy dashboard configured
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.energy.not_configured") }
      /// Refresh Energy
      public static var refreshTitle: String { return L10n.tr("Localizable", "widgets.energy.refresh_title") }
      /// Solar
      public static var solar: String { return L10n.tr("Localizable", "widgets.energy.solar") }
      /// Energy
      public static var title: String { return L10n.tr("Localizable", "widgets.energy.title") }
      public enum Period {
        /// This month
        public static var thisMonth: String { return L10n.tr("Localizable", "widgets.energy.period.this_month") }
        /// This week
        public static var thisWeek: String { return L10n.tr("Localizable", "widgets.energy.period.this_week") }
        /// Period
        public static var title: String { return L10n.tr("Localizable", "widgets.energy.period.title") }
        /// Today
        public static var today: String { return L10n.tr("Localizable", "widgets.energy.period.today") }
        /// Yesterday
        public static var yesterday: String { return L10n.tr("Localizable", "widgets.energy.period.yesterday") }
      }
      public enum Source {
        /// Auto
        public static var auto: String { return L10n.tr("Localizable", "widgets.energy.source.auto") }
        /// Battery
        public static var battery: String { return L10n.tr("Localizable", "widgets.energy.source.battery") }
        /// Consumption
        public static var consumption: String { return L10n.tr("Localizable", "widgets.energy.source.consumption") }
        /// Gas
        public static var gas: String { return L10n.tr("Localizable", "widgets.energy.source.gas") }
        /// Solar
        public static var solar: String { return L10n.tr("Localizable", "widgets.energy.source.solar") }
        /// Source
        public static var title: String { return L10n.tr("Localizable", "widgets.energy.source.title") }
      }
    }
    public enum Entities {
      /// Show and control the entities you choose.
      public static var description: String { return L10n.tr("Localizable", "widgets.entities.description") }
      /// Edit the widget to choose entities.
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.entities.not_configured") }
      /// Entities
      public static var title: String { return L10n.tr("Localizable", "widgets.entities.title") }
      public enum Param {
        public enum Entities {
          /// Entities
          public static var title: String { return L10n.tr("Localizable", "widgets.entities.param.entities.title") }
        }
      }
    }
    public enum EntityState {
      /// Entity state
      public static var placeholder: String { return L10n.tr("Localizable", "widgets.entity_state.placeholder") }
    }
    public enum Gauge {
      /// Display numeric states from Home Assistant in a gauge
      public static var description: String { return L10n.tr("Localizable", "widgets.gauge.description") }
      /// Display an entity, a watch complication, or a template from Home Assistant in a gauge
      public static var galleryDescription: String { return L10n.tr("Localizable", "widgets.gauge.gallery_description") }
      /// Gauge
      public static var title: String { return L10n.tr("Localizable", "widgets.gauge.title") }
      public enum Parameters {
        /// Action
        public static var action: String { return L10n.tr("Localizable", "widgets.gauge.parameters.action") }
        /// Gauge Type
        public static var gaugeType: String { return L10n.tr("Localizable", "widgets.gauge.parameters.gauge_type") }
        /// Max Label Template
        public static var maxLabelTemplate: String { return L10n.tr("Localizable", "widgets.gauge.parameters.max_label_template") }
        /// Maximum Value
        public static var maxValue: String { return L10n.tr("Localizable", "widgets.gauge.parameters.max_value") }
        /// Min Label Template
        public static var minLabelTemplate: String { return L10n.tr("Localizable", "widgets.gauge.parameters.min_label_template") }
        /// Minimum Value
        public static var minValue: String { return L10n.tr("Localizable", "widgets.gauge.parameters.min_value") }
        /// Run Script
        public static var runScript: String { return L10n.tr("Localizable", "widgets.gauge.parameters.run_script") }
        /// Script
        public static var script: String { return L10n.tr("Localizable", "widgets.gauge.parameters.script") }
        /// Server
        public static var server: String { return L10n.tr("Localizable", "widgets.gauge.parameters.server") }
        /// Value Label Template
        public static var valueLabelTemplate: String { return L10n.tr("Localizable", "widgets.gauge.parameters.value_label_template") }
        /// Value Template (0-1)
        public static var valueTemplate: String { return L10n.tr("Localizable", "widgets.gauge.parameters.value_template") }
        public enum GaugeType {
          /// Capacity
          public static var capacity: String { return L10n.tr("Localizable", "widgets.gauge.parameters.gauge_type.capacity") }
          /// Normal
          public static var normal: String { return L10n.tr("Localizable", "widgets.gauge.parameters.gauge_type.normal") }
        }
      }
    }
    public enum Lights {
      /// Turn on/off light
      public static var description: String { return L10n.tr("Localizable", "widgets.lights.description") }
    }
    public enum OpenEntity {
      /// Open Entity
      public static var title: String { return L10n.tr("Localizable", "widgets.open_entity.title") }
    }
    public enum OpenPage {
      /// Open a frontend page in Home Assistant.
      public static var description: String { return L10n.tr("Localizable", "widgets.open_page.description") }
      /// No Pages Available
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.open_page.not_configured") }
      /// Open Page
      public static var title: String { return L10n.tr("Localizable", "widgets.open_page.title") }
    }
    public enum Param {
      public enum Server {
        /// Server
        public static var title: String { return L10n.tr("Localizable", "widgets.param.server.title") }
      }
    }
    public enum Parameters {
      /// Attribute
      public static var attribute: String { return L10n.tr("Localizable", "widgets.parameters.attribute") }
      /// Complication
      public static var complication: String { return L10n.tr("Localizable", "widgets.parameters.complication") }
      /// Domain
      public static var domain: String { return L10n.tr("Localizable", "widgets.parameters.domain") }
      /// Entity
      public static var entity: String { return L10n.tr("Localizable", "widgets.parameters.entity") }
    }
    public enum Preview {
      public enum Custom {
        /// Create your own widget inside the App and then display it here.
        public static var description: String { return L10n.tr("Localizable", "widgets.preview.custom.description") }
        /// Custom widget
        public static var title: String { return L10n.tr("Localizable", "widgets.preview.custom.title") }
      }
      public enum Empty {
        public enum Create {
          /// Create widget
          public static var button: String { return L10n.tr("Localizable", "widgets.preview.empty.create.button") }
        }
      }
    }
    public enum ReloadWidgets {
      public enum AppIntent {
        /// Reload all widgets timelines.
        public static var description: String { return L10n.tr("Localizable", "widgets.reload_widgets.app_intent.description") }
        /// Reload widgets
        public static var title: String { return L10n.tr("Localizable", "widgets.reload_widgets.app_intent.title") }
      }
    }
    public enum Scene {
      public enum Activate {
        /// Activate scene
        public static var title: String { return L10n.tr("Localizable", "widgets.scene.activate.title") }
      }
      public enum Description {
        /// Run Scene
        public static var title: String { return L10n.tr("Localizable", "widgets.scene.description.title") }
      }
    }
    public enum Scripts {
      /// Run Scripts
      public static var description: String { return L10n.tr("Localizable", "widgets.scripts.description") }
      /// No Scripts Configured
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.scripts.not_configured") }
      /// Scripts
      public static var title: String { return L10n.tr("Localizable", "widgets.scripts.title") }
    }
    public enum Sensors {
      /// Display state of sensors
      public static var description: String { return L10n.tr("Localizable", "widgets.sensors.description") }
      /// No Sensors Configured
      public static var notConfigured: String { return L10n.tr("Localizable", "widgets.sensors.not_configured") }
      /// Sensors
      public static var title: String { return L10n.tr("Localizable", "widgets.sensors.title") }
    }
    public enum TodoList {
      /// All done! 🎉
      public static var allDone: String { return L10n.tr("Localizable", "widgets.todo_list.all_done") }
      /// Complete To-do Item
      public static var completeItemTitle: String { return L10n.tr("Localizable", "widgets.todo_list.complete_item_title") }
      /// Check your lists and add items
      public static var description: String { return L10n.tr("Localizable", "widgets.todo_list.description") }
      /// Couldn't update. Tap refresh.
      public static var loadFailed: String { return L10n.tr("Localizable", "widgets.todo_list.load_failed") }
      /// Refresh To-do List
      public static var refreshTitle: String { return L10n.tr("Localizable", "widgets.todo_list.refresh_title") }
      /// Edit widget to select list.
      public static var selectList: String { return L10n.tr("Localizable", "widgets.todo_list.select_list") }
      /// To-do List
      public static var title: String { return L10n.tr("Localizable", "widgets.todo_list.title") }
      public enum DueDate {
        /// %@ ago
        public static func agoFormat(_ p1: Any) -> String {
          return L10n.tr("Localizable", "widgets.todo_list.due_date.ago_format", String(describing: p1))
        }
        /// In %@
        public static func inFormat(_ p1: Any) -> String {
          return L10n.tr("Localizable", "widgets.todo_list.due_date.in_format", String(describing: p1))
        }
        /// Now
        public static var now: String { return L10n.tr("Localizable", "widgets.todo_list.due_date.now") }
        /// Today
        public static var today: String { return L10n.tr("Localizable", "widgets.todo_list.due_date.today") }
      }
      public enum Parameter {
        /// Item ID
        public static var itemId: String { return L10n.tr("Localizable", "widgets.todo_list.parameter.item_id") }
        /// List
        public static var list: String { return L10n.tr("Localizable", "widgets.todo_list.parameter.list") }
        /// List ID
        public static var listId: String { return L10n.tr("Localizable", "widgets.todo_list.parameter.list_id") }
        /// Server
        public static var server: String { return L10n.tr("Localizable", "widgets.todo_list.parameter.server") }
        /// Server ID
        public static var serverId: String { return L10n.tr("Localizable", "widgets.todo_list.parameter.server_id") }
      }
    }
  }

  public enum YamlPreview {
    /// Share Contents
    public static var share: String { return L10n.tr("Localizable", "yaml_preview.share") }
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg...) -> String {
    let format = Current.localized.string(key, table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}
