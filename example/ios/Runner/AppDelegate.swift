import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The plugins are registered by SceneDelegate, once the window has its FlutterViewController
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// Apps built with the iOS 27 SDK must use the UIScene life cycle. Info.plist names this class and Main.storyboard,
// which puts a FlutterViewController in the scene's window.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    if let flutterViewController = window?.rootViewController as? FlutterViewController {
      GeneratedPluginRegistrant.register(with: flutterViewController.pluginRegistry())
    }
  }
}
