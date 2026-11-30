import Flutter
import UIKit
import WidgetKit
import restart_app
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let widgetChannelName = "com.nano71.glutassistantn/widget_check"
  private let widgetKind = "GlutWidget"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // iOS restarts the Dart isolate with a fresh engine instead of killing the
    // process (Apple does not allow programmatic process restarts).
    RestartAppPlugin.configureEngineRestart { engine in
      GeneratedPluginRegistrant.register(with: engine)
    }

    // The background isolate needs the same plugins as the UI isolate.
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }

    // BGTaskScheduler requires every identifier to be registered before
    // application(_:didFinishLaunchingWithOptions:) returns. Scheduling is
    // done from Dart once a widget has been added.
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "com.nano71.glutassistantn.updateHomeWidget"
    )

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: widgetChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "isWidgetAdded" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.isWidgetAdded(result: result)
    }
  }

  private func isWidgetAdded(result: @escaping FlutterResult) {
    guard #available(iOS 14.0, *) else {
      result(false)
      return
    }
    let kind = widgetKind
    WidgetCenter.shared.getCurrentConfigurations { configurations in
      let added: Bool
      switch configurations {
      case .success(let widgets):
        added = widgets.contains { $0.kind == kind }
      case .failure:
        added = false
      }
      DispatchQueue.main.async { result(added) }
    }
  }
}
