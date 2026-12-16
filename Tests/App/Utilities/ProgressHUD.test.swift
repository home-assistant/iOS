@testable import HomeAssistant
import SharedTesting
import Testing
import UIKit

/// The progress HUD: it covers the view it is added to, shows the spinner, a custom view or only
/// its text depending on the mode, switches its background between solid and blurred, and goes
/// away when hidden, right away or after a fade or a delay.
@MainActor
struct ProgressHUDTests {
    private func subviews<T: UIView>(of type: T.Type, in root: UIView) -> [T] {
        root.subviews.flatMap { subview -> [T] in
            let own = (subview as? T).map { [$0] } ?? []
            return own + subviews(of: type, in: subview)
        }
    }

    @Test func itCoversTheViewItIsAddedTo() throws {
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))

        let hud = ProgressHUD.showAdded(to: host, animated: false)

        #expect(hud.superview === host)
        #expect(hud.frame == host.bounds)
        #expect(hud.alpha == 1)
        // Indeterminate with no text: only the spinner shows.
        let spinner = try #require(subviews(of: UIActivityIndicatorView.self, in: hud).first)
        #expect(!spinner.isHidden)
        #expect(hud.label.isHidden)
    }

    @Test func theModeDecidesWhatShows() throws {
        let hud = ProgressHUD(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let spinner = try #require(subviews(of: UIActivityIndicatorView.self, in: hud).first)

        hud.label.text = "Saved"
        #expect(!hud.label.isHidden)

        hud.mode = .text
        #expect(spinner.isHidden)

        let checkmark = UIImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        hud.customView = checkmark
        #expect(checkmark.superview?.isHidden == true)
        hud.mode = .customView
        #expect(checkmark.superview?.isHidden == false)

        // Replacing the custom view takes the old one out.
        let cross = UIImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        hud.customView = cross
        #expect(checkmark.superview == nil)
        #expect(cross.superview?.isHidden == false)

        hud.customView = nil
        #expect(cross.superview == nil)

        hud.label.text = ""
        #expect(hud.label.isHidden)
    }

    @Test func theBackgroundSwitchesBetweenSolidAndBlurred() {
        let background = ProgressHUD.BackgroundView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))

        background.style = .blur
        #expect(background.subviews.count == 1)
        #expect(background.subviews.first is UIVisualEffectView)
        // Asking again doesn't stack a second blur.
        background.style = .blur
        #expect(background.subviews.count == 1)

        background.style = .solidColor
        #expect(background.subviews.isEmpty)
        #expect(background.backgroundColor == .clear)
    }

    @Test func hidingRemovesTheHUD() async {
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))

        let immediate = ProgressHUD.showAdded(to: host, animated: true)
        immediate.hide(animated: false)
        #expect(immediate.superview == nil)

        let faded = ProgressHUD.showAdded(to: host, animated: true)
        faded.hide(animated: true)
        await #expect(LoadTolerantDeadline.waitUntil { faded.superview == nil })

        let delayed = ProgressHUD.showAdded(to: host, animated: false)
        delayed.hide(animated: false, afterDelay: 0.01)
        await #expect(LoadTolerantDeadline.waitUntil { delayed.superview == nil })
    }
}
