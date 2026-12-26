import ActivityKit
import CallKit
import DeviceActivity
import FamilyControls
import Flutter
import ManagedSettings
import SwiftUI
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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AppBlockingPlugin") {
      AppBlockingPlugin.register(with: registrar)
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
      image: a["image"] as? String ?? "farm_field"
    )
  }
}

// MARK: - Uygulama engelleme (Screen Time)

/// Ana uygulama ile engelleme eklentilerinin ortak bilgileri (App Group).
/// Eklentiler bu değerleri kendi kodlarında tekrar eder.
enum BlockingShared {
  static let group = "group.com.sudekazan.fidan"
  static let storeName = ManagedSettingsStore.Name("fidan")
  static let activityName = DeviceActivityName("fidan.focus")
  static let selectionKey = "blocking.selection"
  static var defaults: UserDefaults? { UserDefaults(suiteName: group) }
}

/// "fidan/app_blocking" kanalı: status, requestAuthorization, pickApps,
/// commitSelection, setShieldLook, startShield, stopShield.
final class AppBlockingPlugin: NSObject {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "fidan/app_blocking", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      Task { @MainActor in AppBlockingController.shared.handle(call, result: result) }
    }
  }
}

@MainActor
final class AppBlockingController {
  static let shared = AppBlockingController()
  private let store = ManagedSettingsStore(named: BlockingShared.storeName)
  private let center = DeviceActivityCenter()
  /// Seçici kapandı ama Dart henüz onaylamadı (ücretsiz sınır kontrolü için).
  private var pending: FamilyActivitySelection?

  private var saved: FamilyActivitySelection {
    guard let data = BlockingShared.defaults?.data(forKey: BlockingShared.selectionKey),
          let sel = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    else { return FamilyActivitySelection() }
    return sel
  }

  private static func counts(_ s: FamilyActivitySelection) -> [String: Int] {
    ["apps": s.applicationTokens.count,
     "categories": s.categoryTokens.count,
     "domains": s.webDomainTokens.count]
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "status":
      var r: [String: Any] = Self.counts(saved)
      r["authorized"] = AuthorizationCenter.shared.authorizationStatus == .approved
      result(r)
    case "requestAuthorization":
      Task {
        do {
          try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
          result(AuthorizationCenter.shared.authorizationStatus == .approved)
        } catch {
          result(false)
        }
      }
    case "pickApps":
      presentPicker(args, result: result)
    case "commitSelection":
      if (args["keep"] as? Bool) == true, let sel = pending,
         let data = try? JSONEncoder().encode(sel) {
        BlockingShared.defaults?.set(data, forKey: BlockingShared.selectionKey)
      }
      pending = nil
      result(Self.counts(saved))
    case "setShieldLook":
      // Engel ekranının metni ve renkleri (Flutter'daki çeviri ve temadan).
      let d = BlockingShared.defaults
      for key in ["title", "subtitle", "button"] {
        d?.set(args[key] as? String, forKey: "blocking.\(key)")
      }
      for key in ["background", "text", "accent"] {
        d?.set(args[key] as? Int, forKey: "blocking.\(key)")
      }
      result(nil)
    case "startShield":
      guard let endsAt = args["endsAt"] as? Double else { return result(false) }
      result(startShield(until: Date(timeIntervalSince1970: endsAt)))
    case "stopShield":
      stopShield()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func presentPicker(_ args: [String: Any], result: @escaping FlutterResult) {
    guard let root = UIApplication.shared.connectedScenes
      .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController }).first
    else { return result(nil) }
    var top = root
    while let next = top.presentedViewController { top = next }
    var host: UIViewController?
    let view = BlockingPickerView(
      initial: saved,
      title: args["title"] as? String ?? "",
      cancel: args["cancel"] as? String ?? "",
      done: args["done"] as? String ?? ""
    ) { [weak self] picked in
      host?.dismiss(animated: true)
      guard let self, let picked else { return result(nil) }
      self.pending = picked
      result(Self.counts(picked))
    }
    let controller = UIHostingController(rootView: view)
    host = controller
    top.present(controller, animated: true)
  }

  /// Kalkanı açar; bitiş zamanında DeviceActivity eklentisi de kaldırır
  /// (uygulama kapatılmış olsa bile). Kalkan takılı kalmamalı.
  private func startShield(until end: Date) -> Bool {
    let sel = saved
    if sel.applicationTokens.isEmpty && sel.categoryTokens.isEmpty && sel.webDomainTokens.isEmpty {
      return false
    }
    guard end > Date() else { return false }
    store.shield.applications = sel.applicationTokens.isEmpty ? nil : sel.applicationTokens
    store.shield.applicationCategories =
      sel.categoryTokens.isEmpty ? nil : .specific(sel.categoryTokens)
    store.shield.webDomains = sel.webDomainTokens.isEmpty ? nil : sel.webDomainTokens

    // DeviceActivity en az 15 dakikalık aralık ister: kısa seansta başlangıç
    // geriye alınır, bitiş yine seansın bitişidir.
    var start = Date()
    if end.timeIntervalSince(start) < 15 * 60 { start = end.addingTimeInterval(-15 * 60) }
    let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
    let schedule = DeviceActivitySchedule(
      intervalStart: Calendar.current.dateComponents(parts, from: start),
      intervalEnd: Calendar.current.dateComponents(parts, from: end),
      repeats: false
    )
    center.stopMonitoring([BlockingShared.activityName])
    try? center.startMonitoring(BlockingShared.activityName, during: schedule)
    return true
  }

  private func stopShield() {
    store.clearAllSettings()
    center.stopMonitoring([BlockingShared.activityName])
  }
}

/// iOS'un kendi uygulama seçicisi. Apple seçilen uygulamaların adlarını
/// vermez, yalnızca şifreli kimlikler verir.
struct BlockingPickerView: View {
  @State var selection: FamilyActivitySelection
  let title: String
  let cancel: String
  let done: String
  let onFinish: (FamilyActivitySelection?) -> Void

  init(initial: FamilyActivitySelection, title: String, cancel: String, done: String,
       onFinish: @escaping (FamilyActivitySelection?) -> Void) {
    _selection = State(initialValue: initial)
    self.title = title
    self.cancel = cancel
    self.done = done
    self.onFinish = onFinish
  }

  var body: some View {
    NavigationView {
      FamilyActivityPicker(selection: $selection)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button(cancel) { onFinish(nil) }
          }
          ToolbarItem(placement: .confirmationAction) {
            Button(done) { onFinish(selection) }
          }
        }
    }
    .navigationViewStyle(.stack)
  }
}
