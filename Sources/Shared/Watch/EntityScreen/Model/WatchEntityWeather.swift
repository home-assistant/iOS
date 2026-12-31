import Foundation
import SwiftUI

/// The weather now and over the next hours.
public struct WatchEntityWeather: Equatable {
    public struct Hour: Equatable, Identifiable {
        public var id: Int
        public var time: String
        public var icon: MaterialDesignIcons
        public var temperature: String

        public init(id: Int, time: String, icon: MaterialDesignIcons, temperature: String) {
            self.id = id
            self.time = time
            self.icon = icon
            self.temperature = temperature
        }
    }

    public var icon: MaterialDesignIcons
    public var temperature: String
    public var condition: String
    public var hours: [Hour]
    public var color: Color

    public init(icon: MaterialDesignIcons, temperature: String, condition: String, hours: [Hour] = [], color: Color) {
        self.icon = icon
        self.temperature = temperature
        self.condition = condition
        self.hours = hours
        self.color = color
    }
}
