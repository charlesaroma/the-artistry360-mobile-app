import Flutter
import Network
import UIKit

// ─── App Delegate ─────────────────────────────────────────────────
// One small channel for what the player needs from the phone
// (lib/data/services/device_service.dart):
//   setSecure(bool)  iOS can't block recording; the app checks isCaptured
//   isCaptured()     true while the screen is being recorded or mirrored
//   networkType()    "wifi", "cellular", "none" or "other" (Wi-Fi only setting)
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let pathMonitor = NWPathMonitor()
  private var currentPath: NWPath?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    pathMonitor.pathUpdateHandler = { [weak self] path in self?.currentPath = path }
    pathMonitor.start(queue: DispatchQueue(label: "artistry360.network"))
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "Artistry360Device") else { return }
    let channel = FlutterMethodChannel(name: "artistry360/device", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "setSecure":
        result(nil)
      case "isCaptured":
        result(UIScreen.main.isCaptured)
      case "networkType":
        result(self?.networkType() ?? "other")
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func networkType() -> String {
    guard let path = currentPath, path.status == .satisfied else { return "none" }
    if path.usesInterfaceType(.wifi) || path.usesInterfaceType(.wiredEthernet) { return "wifi" }
    if path.usesInterfaceType(.cellular) { return "cellular" }
    return "other"
  }
}
