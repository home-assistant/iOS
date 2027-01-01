@_exported import HADesignSystemKit

// Re-exports of the local packages `Shared` is being split into, so the ~470 files that `import Shared`
// keep resolving these symbols unchanged.
//
// `HAIconicKit` (MaterialDesignIcons + font) is cross-platform. `HAUtilities` is iOS-only (UIKit haptics)
// and linked only into `Shared-iOS`, so its re-export is guarded to keep `Shared-watchOS` building.
// The same goes for `HAAuthKitUI`, the login web view of the HAAuthKit package: the watch has no
// WebKit. `HAAuthKit` itself (login and tokens, github.com/bgoncal/HAAuthKit) is cross-platform and
// re-exported so the app can name its types where it plugs its own pieces into them.
//
// `HADashboardKit` (the Lovelace dashboard parser and its model, github.com/bgoncal/HADashboardKit),
// `HADashboardStrategiesKit` (the port of the frontend's generated dashboards, a local package the
// parser knows nothing of) and `HADashboardUIKit` (the SwiftUI renderer, a local package that knows
// nothing of the app) are only used by the app's native dashboards, so they are linked into
// `Shared-iOS` alone as well. The renderer is linked here, beside the packages it is built on, so
// that there is one copy of each in the app. The watch has a renderer of its own, `HADashboardWatchKit`
// (`Sources/HADashboardRenderers`).
@_exported import HAAuthKit
@_exported import HAIconicKit
@_exported import HAModels
@_exported import HANetworking
@_exported import HAWatchCommunicationMessages
#if os(iOS)
@_exported import HAAuthKitUI
@_exported import HADashboardKit
@_exported import HADashboardPanelsKit
@_exported import HADashboardStrategiesKit
@_exported import HADashboardUIKit
@_exported import HADesignSystemGallery
@_exported import HAUtilities
#elseif os(macOS)
@_exported import HAAuthKitUI
@_exported import HAUtilities
#elseif os(watchOS)
@_exported import HADashboardWatchKit
#endif
