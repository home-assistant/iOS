import Foundation

public enum WidgetsKind: String, CaseIterable {
    case assist = "WidgetAssist"
    case openPage = "WidgetOpenPage"
    case gauge = "WidgetGauge"
    case details = "WidgetDetails"
    case scripts = "WidgetScripts"
    case sensors
    case custom
    case commonlyUsedEntities
    case areas
    case entities
    case energy
    case controlAutomation
    case todoList
    case calendar
    case pictureElements
    case controlScript
    case controlScene
    case controlAssist
    case controlOpenPage
    case controlLight
    case controlSwitch
    case controlCover
    case controlFan
    case controlOpenEntity
    case controlOpenCamera
    case controlButton
    case controlOpenHomeAssistant
}
