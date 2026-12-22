import UIKit
import Firebase
import FirebaseCrashlytics

class FirebaseDelegate: NSObject, UIApplicationDelegate {
    func application(_ _: UIApplication, didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Unit tests run inside the app. Keep them out of production analytics and crash reports.
        guard NSClassFromString("XCTestCase") == nil else { return true }
        FirebaseApp.configure()
        Crashlytics.crashlytics()
        return true
    }
}
