#if !os(watchOS)
import SwiftUI

/// The colours a cover is drawn in: the frontend's `cover-drawing-styles.ts`, which has a set for
/// a light theme and one for a dark one.
struct HACoverDrawingPalette {
    let skyTop: Color
    let skyBottom: Color
    let skyWarm: Color
    let skyCool: Color
    let fabric: Color
    let fabricEdge: Color
    let seam: Color
    let lift: Color
    let stripe: Color
    let slot: Color
    let metal: Color
    let grassTop: Color
    let grassBottom: Color
    let handle: Color
    let handleIcon: Color
    let gauge: Color
    let handleShadow: Color

    static let light = HACoverDrawingPalette(
        skyTop: Color(hex: "#9ed3f6"),
        skyBottom: Color(hex: "#3f97e6"),
        skyWarm: Color(hex: "#ffffff"),
        skyCool: Color(hex: "#2b86d9"),
        fabric: Color(hex: "#e1e1e1"),
        fabricEdge: Color(hex: "#bdbdbd"),
        seam: Color(hex: "#bdbdbd"),
        lift: Color(hex: "#f5f5f5"),
        stripe: Color(hex: "#ffffff"),
        slot: Color(hex: "#cfe8fb"),
        metal: Color(hex: "#6f7a84"),
        grassTop: Color(hex: "#a8d49a"),
        grassBottom: Color(hex: "#7fb071"),
        handle: Color(hex: "#ffffff"),
        handleIcon: Color(hex: "#5f6a74"),
        gauge: Color.black.opacity(0.12),
        handleShadow: Color.black.opacity(0.28)
    )

    static let dark = HACoverDrawingPalette(
        skyTop: Color(hex: "#1a2140"),
        skyBottom: Color(hex: "#2c5490"),
        skyWarm: Color(hex: "#3e59a6"),
        skyCool: Color(hex: "#0a1733"),
        fabric: Color(hex: "#5a6069"),
        fabricEdge: Color(hex: "#858e99"),
        seam: Color(hex: "#464b53"),
        lift: Color(hex: "#6e757e"),
        stripe: Color(hex: "#676e78"),
        slot: Color(hex: "#3b5f96"),
        metal: Color(hex: "#9aa5b0"),
        grassTop: Color(hex: "#3f6b45"),
        grassBottom: Color(hex: "#2b4a31"),
        handle: Color(hex: "#f2f4f6"),
        handleIcon: Color(hex: "#3a4149"),
        gauge: Color.black.opacity(0.28),
        handleShadow: Color.black.opacity(0.6)
    )
}
#endif
