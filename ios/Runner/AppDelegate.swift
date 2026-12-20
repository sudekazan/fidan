import CallKit
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Bildirimlerin uygulama öndeyken de doğru işlenmesi için.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeviceEventsPlugin") {
      DeviceEventsPlugin.register(with: registrar)
    }
  }
}

/// Ekran kilidini ve telefon aramalarını Flutter'a bildirir.
/// Kilit: korumalı veri olayı (şifreli cihazlarda) ve arka plana geçişte
/// ekran parlaklığının 0 olması. Arama: CallKit.
final class DeviceEventsPlugin: NSObject, FlutterPlugin, FlutterStreamHandler, CXCallObserverDelegate {
  private static var instance: DeviceEventsPlugin?

  private var sink: FlutterEventSink?
  private let callObserver = CXCallObserver()
  private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
  private var inCall = false

  static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = DeviceEventsPlugin()
    instance = plugin
    let channel = FlutterEventChannel(name: "fidan/device_events", binaryMessenger: registrar.messenger())
    channel.setStreamHandler(plugin)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(locked),
                       name: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil)
    center.addObserver(self, selector: #selector(unlocked),
                       name: UIApplication.protectedDataDidBecomeAvailableNotification, object: nil)
    center.addObserver(self, selector: #selector(didEnterBackground),
                       name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(self, selector: #selector(willEnterForeground),
                       name: UIApplication.willEnterForegroundNotification, object: nil)
    callObserver.setDelegate(self, queue: nil)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    NotificationCenter.default.removeObserver(self)
    sink = nil
    return nil
  }

  @objc private func locked() { send("locked") }
  @objc private func unlocked() { send("unlocked") }

  @objc private func didEnterBackground() {
    // Kilit olayını alabilmek için kısa süre arka planda çalışmaya devam et.
    backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
      self?.endBackgroundTask()
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
      let screen = UIApplication.shared.connectedScenes
        .compactMap { ($0 as? UIWindowScene)?.screen }
        .first
      if let screen, screen.brightness == 0 { self?.send("locked") }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 25) { [weak self] in
      self?.endBackgroundTask()
    }
  }

  @objc private func willEnterForeground() { endBackgroundTask() }

  private func endBackgroundTask() {
    guard backgroundTask != .invalid else { return }
    UIApplication.shared.endBackgroundTask(backgroundTask)
    backgroundTask = .invalid
  }

  func callObserver(_ callObserver: CXCallObserver, callChanged call: CXCall) {
    let active = callObserver.calls.contains { !$0.hasEnded }
    if active && !inCall {
      inCall = true
      send("callStarted")
    } else if !active && inCall {
      inCall = false
      send("callEnded")
    }
  }

  private func send(_ event: String) {
    DispatchQueue.main.async { [weak self] in self?.sink?(event) }
  }
}
