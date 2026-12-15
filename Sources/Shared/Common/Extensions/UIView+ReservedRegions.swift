import UIKit

#if os(iOS)

public extension UIView {
    internal static let reservedRegionKindClassName = "UIViewReservedRegionKind"
    private static let occlusionRegionKindSelector = "occlusionRegionKind"
    private static let reservedRegionsSelector = "reservedRegionsOfKind:"

    /// Frames, in this view's coordinates, of the active areas the system reserves over it, such as the
    /// camera cutout and the Dynamic Island. Empty before iOS 27.1. The API is looked up at runtime so the
    /// app still builds with SDKs that don't declare it.
    var activeReservedOcclusionFrames: [CGRect] {
        Self.frames(ofActiveReservedRegions: reservedOcclusionRegions())
    }

    static func frames(ofActiveReservedRegions regions: [NSObject]) -> [CGRect] {
        regions.compactMap { region in
            guard ["isActive", "frame"].allSatisfy({ region.responds(to: NSSelectorFromString($0)) }),
                  region.value(forKey: "active") as? Bool == true else { return nil }
            return (region.value(forKey: "frame") as? NSValue)?.cgRectValue
        }
    }

    private func reservedOcclusionRegions() -> [NSObject] {
        Self.reservedOcclusionRegions(of: self)
    }

    /// The occlusion regions `object` reports through `reservedRegionsOfKind:`, for the kind the class named
    /// `kindClassName` provides.
    internal static func reservedOcclusionRegions(
        of object: NSObject,
        kindClassName: String = UIView.reservedRegionKindClassName
    ) -> [NSObject] {
        // Checked by looking the API up rather than by OS version: before iOS 27.1 the class and the method
        // don't exist.
        guard let kindClass = NSClassFromString(kindClassName) as? NSObject.Type,
              kindClass.responds(to: NSSelectorFromString(occlusionRegionKindSelector)),
              object.responds(to: NSSelectorFromString(reservedRegionsSelector)),
              let kind = kindClass.perform(NSSelectorFromString(occlusionRegionKindSelector))?
              .takeUnretainedValue(),
              let regions = object.perform(NSSelectorFromString(reservedRegionsSelector), with: kind)?
              .takeUnretainedValue() as? [NSObject] else {
            return []
        }
        return regions
    }
}

#endif
