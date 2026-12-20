import ActivityKit
import Foundation

/// Runner/AppDelegate.swift'teki tanımla birebir aynı olmalı.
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
