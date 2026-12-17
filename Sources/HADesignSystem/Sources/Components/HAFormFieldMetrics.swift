#if !os(watchOS)
import CoreGraphics

/// Where a filled form field of the frontend has its label and its value, measured on its
/// inputs and selects: the value at `--ha-font-size-m`, its floating label at three quarters of
/// that once raised.
enum HAFormFieldMetrics {
    static let valueFontSize: CGFloat = 14
    static let labelFontSize: CGFloat = 10.5
    /// From the field's top to the raised label's and to the value's.
    static let labelTop: CGFloat = 11.5
    static let valueTop: CGFloat = 25
}
#endif
