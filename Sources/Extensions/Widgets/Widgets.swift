import Shared
import SwiftUI
import WidgetKit

@main
enum WidgetLauncher {
    static func main() {
        if #available(iOSApplicationExtension 18.0, *) {
            WidgetsBundle18.main()
        } else {
            WidgetsBundle17.main()
        }
    }
}

@available(iOS 17.0, *)
struct WidgetsBundle17: WidgetBundle {
    init() {
        MaterialDesignIcons.register()
    }

    var body: some Widget {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOSApplicationExtension 17.2, *) {
            HALiveActivityConfiguration()
        }
        #endif
        WidgetEntities()
        WidgetAreas()
        WidgetEnergy()
        WidgetCommonlyUsedEntities()
        WidgetCalendar()
        WidgetOpenPage()
        WidgetPictureElements()
        WidgetCustom()
        WidgetTodoList()
        WidgetAssist()
        WidgetGauge()
        WidgetDetails()
        WidgetSensors()
        WidgetScripts()
    }
}

@available(iOS 18.0, *)
struct WidgetsBundle18: WidgetBundle {
    init() {
        MaterialDesignIcons.register()
    }

    var body: some Widget {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        HALiveActivityConfigurationSupplemental()
        #endif

        // Controls
        ControlOpenHomeAssistant()
        ControlAssist()
        ControlLight()
        ControlSwitch()
        ControlCover()
        ControlFan()
        ControlAutomation()
        ControlScript()
        ControlScene()
        ControlButton()
        ControlOpenPage()
        ControlOpenEntity()
        ControlOpenCamera()
        // Widgets
        WidgetEntities()
        WidgetAreas()
        WidgetEnergy()
        WidgetCommonlyUsedEntities()
        WidgetCalendar()
        WidgetOpenPage()
        WidgetPictureElements()
        WidgetCustom()
        WidgetTodoList()
        WidgetAssist()
        WidgetGauge()
        WidgetDetails()
        WidgetSensors()
        WidgetScripts()
    }
}
