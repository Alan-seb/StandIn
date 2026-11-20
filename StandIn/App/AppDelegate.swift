import UIKit

/// Lock the whole app to landscape (PRD §3.1).
///
/// Info.plist already declares landscape-only, and this delegate method keeps it
/// true when UIKit asks the scene for allowed orientations (e.g. after the
/// device rotates or the app returns from the background).
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .landscape
    }
}
