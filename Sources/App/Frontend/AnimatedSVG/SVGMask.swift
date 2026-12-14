import CoreGraphics
import Foundation

struct SVGMask {
    enum Kind {
        /// `<mask>` with `mask-type: luminance` (the default): the content's luminance is the mask.
        case luminance
        /// `<mask>` with `mask-type: alpha`: the content's alpha is the mask.
        case alpha
        /// `<clipPath>`: the content's geometry is the mask, whatever its paint.
        case clip
    }

    var kind: Kind
    var children: [SVGNode]
}
