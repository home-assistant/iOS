import AppIntents
import Foundation
import Shared
import SwiftUI

// AppIntent that open app needs to have it's target the widget extension AND app target!
@available(iOS 18, macOS 15, *)
struct OpenPageAppIntent: AppIntent, CustomIntentMigratedAppIntent {
    // Carries over shortcuts built with the deprecated SiriKit OpenPageIntent
    static let intentClassName = "OpenPageIntent"

    static var title: LocalizedStringResource = .init(
        "widgets.controls.open_page.configuration.title",
        defaultValue: "Open Page"
    )

    // periphery:ignore - App Intents reads it when the app is built, no code does
    static var description = IntentDescription(.init(
        "app_intents.open_page.description",
        defaultValue: "Opens a Home Assistant dashboard or page in the app"
    ))

    static var openAppWhenRun: Bool = true
    // `openAppWhenRun` is deprecated from iOS 26; both stay until the deployment target passes 26.
    @available(iOS 26.0, macOS 26.0, watchOS 26.0, *)
    static var supportedModes: IntentModes { .foreground }

    @Parameter(
        title: .init("widgets.controls.open_page.configuration.parameter.page", defaultValue: "Page"),
        description: .init(
            "app_intents.open_page.parameter.page.description",
            defaultValue: "The dashboard or page to open, by its name in the Home Assistant sidebar"
        )
    )
    var page: PageAppEntity?

    func perform() async throws -> some IntentResult {
        guard let page,
              let server = Current.servers.all.first(where: { $0.identifier.rawValue == page.serverId }) ?? Current
              .servers.all.first else { return .result() }
        #if !WIDGET_EXTENSION
        if let url =
            AppConstants.openPageDeeplinkURL(
                path: page.panel.path,
                serverId: server.identifier.rawValue
            ) {
            DispatchQueue.main.async {
                URLOpener.shared.open(url, options: [:], completionHandler: nil)
            }
        }
        #endif
        return .result()
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension OpenPageAppIntent: ToolIntent {}
#endif
