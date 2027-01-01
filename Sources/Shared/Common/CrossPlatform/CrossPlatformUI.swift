// UIKit's names for AppKit types, for native macOS. HAIconicKit and HADesignSystemKit have those they
// need themselves (`UIColor`, `UIFont`, `UIImage`, `UIEdgeInsets`, the system colors), and `Shared`
// re-exports them, so only what is left is here.
//
// View-hierarchy types (UIView, UIViewController…) have no such names: those APIs differ too much
// between UIKit and AppKit, and a Mac's views are SwiftUI's.
#if canImport(AppKit) && !canImport(UIKit)
import AppKit

public typealias UIBezierPath = NSBezierPath
#endif
