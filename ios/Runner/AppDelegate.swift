import ActivityKit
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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LiveActivityPlugin") {
      LiveActivityPlugin.register(with: registrar)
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

// MARK: - Live Activity

/// Kilit ekranı ve Dynamic Island kartının verisi. Aynı tanım
/// FidanLiveActivity eklentisinde de var; ActivityKit türü adından eşler.
struct FocusActivityAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var kind: String
    var start: Date
    var end: Date?
    var paused: Bool
    var frozenClock: String
    var progress: Double
    var title: String
    var detail: String
    var subtitle: String
    var image: String
  }
}

/// "fidan/live_activity" kanalı: start, update, end.
final class LiveActivityPlugin: NSObject {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "fidan/live_activity", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      if #available(iOS 16.1, *) {
        LiveActivityController.shared.handle(call, result: result)
      } else {
        result(nil)
      }
    }
  }
}

@available(iOS 16.1, *)
final class LiveActivityController {
  static let shared = LiveActivityController()
  private var activity: Activity<FocusActivityAttributes>?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    Task { @MainActor in
      switch call.method {
      case "start":
        guard let state = Self.state(args) else { return result(nil) }
        await self.endAll()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return result(nil) }
        do {
          if #available(iOS 16.2, *) {
            self.activity = try Activity.request(
              attributes: FocusActivityAttributes(),
              content: ActivityContent(state: state, staleDate: nil)
            )
          } else {
            self.activity = try Activity.request(attributes: FocusActivityAttributes(), contentState: state)
          }
          result(nil)
        } catch {
          result(FlutterError(code: "start", message: error.localizedDescription, details: nil))
        }
      case "update":
        guard let state = Self.state(args), let activity = self.activity else { return result(nil) }
        if #available(iOS 16.2, *) {
          await activity.update(ActivityContent(state: state, staleDate: nil))
        } else {
          await activity.update(using: state)
        }
        result(nil)
      case "end":
        let state = Self.state(args?["content"] as? [String: Any])
        let after = (args?["dismissAfter"] as? Int) ?? 0
        let policy: ActivityUIDismissalPolicy =
          after > 0 ? .after(Date().addingTimeInterval(TimeInterval(after))) : .immediate
        for activity in Activity<FocusActivityAttributes>.activities {
          await Self.end(activity, state: state, policy: policy)
        }
        self.activity = nil
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Uygulama yeniden açıldığında kalmış eski kartlar da kapanır.
  private func endAll() async {
    for activity in Activity<FocusActivityAttributes>.activities {
      await Self.end(activity, state: nil, policy: .immediate)
    }
    activity = nil
  }

  private static func end(
    _ activity: Activity<FocusActivityAttributes>,
    state: FocusActivityAttributes.ContentState?,
    policy: ActivityUIDismissalPolicy
  ) async {
    if #available(iOS 16.2, *) {
      let content = state.map { ActivityContent(state: $0, staleDate: nil) }
      await activity.end(content, dismissalPolicy: policy)
    } else {
      await activity.end(using: state, dismissalPolicy: policy)
    }
  }

  private static func state(_ a: [String: Any]?) -> FocusActivityAttributes.ContentState? {
    guard let a, let start = a["start"] as? Double else { return nil }
    return FocusActivityAttributes.ContentState(
      kind: a["kind"] as? String ?? "focus",
      start: Date(timeIntervalSince1970: start),
      end: (a["end"] as? Double).map { Date(timeIntervalSince1970: $0) },
      paused: a["paused"] as? Bool ?? false,
      frozenClock: a["frozenClock"] as? String ?? "",
      progress: a["progress"] as? Double ?? 0,
      title: a["title"] as? String ?? "",
      detail: a["detail"] as? String ?? "",
      subtitle: a["subtitle"] as? String ?? "",
      image: a["image"] as? String ?? "tree_seed"
    )
  }
}
