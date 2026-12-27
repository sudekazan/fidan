import ActivityKit
import SwiftUI
import WidgetKit

/// EK D 10: kilit ekranı kartı ve Dynamic Island.
/// Kalan süreyi iOS sayar (Text(timerInterval:)); uygulama yalnızca
/// bitiş zamanını gönderir.
private enum Palette {
  static let card = Color(red: 0x1C / 255, green: 0x26 / 255, blue: 0x21 / 255)
  static let focus = Color(red: 0x7B / 255, green: 0xC4 / 255, blue: 0xA0 / 255)
  static let rest = Color(red: 0xF0 / 255, green: 0xA6 / 255, blue: 0x72 / 255)
  static let track = Color(red: 0x33 / 255, green: 0x49 / 255, blue: 0x3D / 255)
  static let box = Color.white.opacity(0.08)
}

private extension FocusActivityAttributes.ContentState {
  var accent: Color { kind == "break" ? Palette.rest : Palette.focus }
}

/// Kalan süre (geri sayım), kronometre (ileri sayım) ya da donmuş süre.
private struct Clock: View {
  let state: FocusActivityAttributes.ContentState

  var body: some View {
    if state.kind == "planted" {
      Image(systemName: "checkmark.circle.fill")
    } else if state.paused {
      Text(state.frozenClock)
    } else if let end = state.end {
      Text(timerInterval: state.start...max(end, state.start), countsDown: true)
    } else {
      Text(state.start, style: .timer)
    }
  }
}

private struct Bar: View {
  let state: FocusActivityAttributes.ContentState

  var body: some View {
    Group {
      if !state.paused, state.kind != "planted", let end = state.end, end > state.start {
        ProgressView(timerInterval: state.start...end, countsDown: false) {
          EmptyView()
        } currentValueLabel: {
          EmptyView()
        }
      } else {
        ProgressView(value: state.progress)
      }
    }
    .progressViewStyle(.linear)
    .tint(state.accent)
    .background(Palette.track, in: Capsule())
  }
}

private struct TreeBox: View {
  let image: String
  let size: CGFloat

  var body: some View {
    Image(image)
      .resizable()
      .scaledToFit()
      .padding(size * 0.08)
      .frame(width: size, height: size)
      .background(Palette.box, in: RoundedRectangle(cornerRadius: size * 0.25))
  }
}

/// Dynamic Island'ın ve Mac menü çubuğunun küçük görünümündeki Fidan logosu.
private struct CompactLogo: View {
  let size: CGFloat

  var body: some View {
    Image("fidan_logo")
      .resizable()
      .scaledToFit()
      .frame(width: size, height: size)
      .accessibilityLabel("Fidan")
  }
}

/// Küçük görünümdeki süre. Yer yalnızca rakamlar kadar tutulur; Mac menü
/// çubuğu gibi dar yerlerde yazı kesilmez, küçülür.
private struct CompactClock: View {
  let state: FocusActivityAttributes.ContentState

  private var template: String {
    if state.paused { return state.frozenClock }
    guard let end = state.end else { return "00:00" }
    return end.timeIntervalSince(state.start) >= 3600 ? "0:00:00" : "00:00"
  }

  var body: some View {
    Group {
      if state.kind == "planted" {
        Clock(state: state)
      } else {
        Text(template)
          .hidden()
          .overlay(alignment: .trailing) {
            Clock(state: state).multilineTextAlignment(.trailing)
          }
      }
    }
    .font(.system(size: 14, weight: .heavy, design: .rounded).monospacedDigit())
    .lineLimit(1)
    .minimumScaleFactor(0.5)
    .foregroundStyle(state.accent)
  }
}

private struct LockScreenView: View {
  let state: FocusActivityAttributes.ContentState

  var body: some View {
    HStack(spacing: 14) {
      TreeBox(image: state.image, size: 64)
      VStack(alignment: .leading, spacing: 4) {
        Text(state.title)
          .font(.system(size: 15, weight: .bold, design: .rounded))
          .foregroundStyle(.white)
        Clock(state: state)
          .font(.system(size: 22, weight: .heavy, design: .rounded).monospacedDigit())
          .foregroundStyle(state.accent)
        if state.kind != "planted" {
          Bar(state: state).frame(height: 6)
        }
        Text(state.kind == "planted" ? state.detail : state.subtitle)
          .font(.system(size: 12, weight: .semibold, design: .rounded))
          .foregroundStyle(.white.opacity(0.7))
          .lineLimit(1)
      }
      Spacer(minLength: 0)
    }
    .padding(16)
  }
}

struct FidanLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: FocusActivityAttributes.self) { context in
      LockScreenView(state: context.state)
        .activityBackgroundTint(Palette.card.opacity(0.92))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      let state = context.state
      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          TreeBox(image: state.image, size: 60)
        }
        DynamicIslandExpandedRegion(.center) {
          VStack(alignment: .leading, spacing: 2) {
            Text(state.kind == "focus" ? state.detail : state.title)
              .font(.system(size: 14, weight: .bold, design: .rounded))
              .lineLimit(1)
            Clock(state: state)
              .font(.system(size: 26, weight: .heavy, design: .rounded).monospacedDigit())
              .foregroundStyle(state.accent)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        DynamicIslandExpandedRegion(.bottom) {
          if state.kind != "planted" {
            Bar(state: state).frame(height: 6)
          } else {
            Text(state.detail)
              .font(.system(size: 13, weight: .semibold, design: .rounded))
          }
        }
      } compactLeading: {
        CompactLogo(size: 22)
      } compactTrailing: {
        CompactClock(state: state)
      } minimal: {
        CompactLogo(size: 20)
      }
    }
  }
}
