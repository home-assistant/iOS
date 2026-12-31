import Foundation
import SwiftUI

/// Everything the watch shows for one entity, and what each control on it does.
///
/// Built from the entity's state by `WatchEntityScreenBuilder`, so what a domain or a device class
/// looks like is decided in one testable place and the views only draw.
public struct WatchEntityScreen: Equatable {
    public enum Content: Equatable {
        /// The colour fills the screen up to a level, or all of it for a state.
        case fill(WatchEntityFill)
        /// One large button: a vacuum, a scene, a script.
        case button(WatchEntityBigButton)
        /// A measurement over its last day.
        case chart(WatchEntityChart)
        /// A picture from edge to edge: what a media player plays, what a camera sees.
        case picture(WatchEntityPicture)
        case weather(WatchEntityWeather)
        /// A few large choices: the modes of an alarm.
        case tiles(WatchEntityTiles)
        /// The screen is a list: the options of a select.
        case menu(WatchEntityMenu)
    }

    public var content: Content
    /// The button at the top right, across from the close button.
    public var top: WatchEntityButton?
    public var leading: WatchEntityButton?
    public var center: WatchEntityButton?
    public var trailing: WatchEntityButton?
    /// What a tap anywhere on the screen does.
    public var tap: WatchEntityAction?
    /// What holding the screen does. A lock is unlocked this way, so a brush of the wrist can't do it.
    public var hold: WatchEntityAction?
    /// What the Digital Crown and a drag change.
    public var level: WatchEntityLevel?
    /// The colours the light's colour button opens.
    public var colors: WatchEntityColors?
    /// Whether a second page with the entity's details is offered below this one.
    public var showsDetails: Bool
    /// Whether the entity can't be reached: the screen is dimmed and nothing on it acts.
    public var isUnavailable: Bool

    public init(
        content: Content,
        top: WatchEntityButton? = nil,
        leading: WatchEntityButton? = nil,
        center: WatchEntityButton? = nil,
        trailing: WatchEntityButton? = nil,
        tap: WatchEntityAction? = nil,
        hold: WatchEntityAction? = nil,
        level: WatchEntityLevel? = nil,
        colors: WatchEntityColors? = nil,
        showsDetails: Bool = false,
        isUnavailable: Bool = false
    ) {
        self.content = content
        self.top = top
        self.leading = leading
        self.center = center
        self.trailing = trailing
        self.tap = tap
        self.hold = hold
        self.level = level
        self.colors = colors
        self.showsDetails = showsDetails
        self.isUnavailable = isUnavailable
    }

    /// Whether any of the three places at the bottom is taken.
    public var hasBottomButtons: Bool {
        leading != nil || center != nil || trailing != nil
    }
}
