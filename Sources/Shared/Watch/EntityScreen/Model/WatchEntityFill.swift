import Foundation
import SwiftUI

/// A screen that is its colour: filled up to a level (brightness, position, volume) or entirely
/// (on, open, locked), with what it says drawn large over it.
public struct WatchEntityFill: Equatable {
    /// Where the colour comes from as the level rises.
    public enum Origin: Equatable {
        case bottom
        /// A blind or a shade comes down.
        case top
        /// Curtains close from both sides.
        case sides
        /// An awning, a sliding door or a gate closes from one side.
        case side
    }

    /// What is drawn over the colour so the control looks like what it moves.
    public enum Decoration: Equatable {
        case none
        /// The slats of a blind (narrow) or a shutter (wide).
        case slats(gap: Double)
        /// Lines between the steps of a fan with only a few speeds.
        case steps(Int)
    }

    public var icon: MaterialDesignIcons?
    /// Shown in place of the icon: a person.
    public var initials: String?
    /// A short line over the value.
    public var label: String?
    public var value: String
    public var unit: String?
    public var caption: String?
    public var captionIcon: MaterialDesignIcons?
    /// Replaces the caption, in orange: the state could not be refreshed.
    public var warning: String?
    /// 0...1 of the screen.
    public var level: Double
    public var color: Color
    /// What is behind the fill. Black, or the colour the screen is leaving while a lock moves.
    public var base: Color
    /// The colour that rises over the screen while it is held, when holding it does something.
    public var holdColor: Color?
    /// Whether text over the colour is dark. Light colours need it, deep ones read better in white.
    public var usesDarkText: Bool
    public var origin: Origin
    public var decoration: Decoration
    /// The colour button of a light, in the light's colour.
    public var swatch: Color?
    /// The one text button a screen may need at its bottom edge: Disarm, Install.
    public var footer: WatchEntityButton?
    /// When the entity was on over the last day, as 0...1 ranges, drawn as a strip at the bottom.
    public var timeline: [ClosedRange<Double>]?

    public init(
        icon: MaterialDesignIcons? = nil,
        initials: String? = nil,
        label: String? = nil,
        value: String,
        unit: String? = nil,
        caption: String? = nil,
        captionIcon: MaterialDesignIcons? = nil,
        warning: String? = nil,
        level: Double = 0,
        color: Color = .black,
        base: Color = .black,
        holdColor: Color? = nil,
        usesDarkText: Bool = true,
        origin: Origin = .bottom,
        decoration: Decoration = .none,
        swatch: Color? = nil,
        footer: WatchEntityButton? = nil,
        timeline: [ClosedRange<Double>]? = nil
    ) {
        self.icon = icon
        self.initials = initials
        self.label = label
        self.value = value
        self.unit = unit
        self.caption = caption
        self.captionIcon = captionIcon
        self.warning = warning
        self.level = level
        self.color = color
        self.base = base
        self.holdColor = holdColor
        self.usesDarkText = usesDarkText
        self.origin = origin
        self.decoration = decoration
        self.swatch = swatch
        self.footer = footer
        self.timeline = timeline
    }
}
