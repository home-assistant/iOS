import Foundation

extension Double {
    /// Rounded to a number of fraction digits as the frontend's `round` does it, halves up
    /// (`Math.round`).
    func frontendRounded(_ digits: Int = 2) -> Double {
        let scale = pow(10, Double(digits))
        return (self * scale + 0.5).rounded(.down) / scale
    }
}
