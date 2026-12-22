import DeviceActivity
import ManagedSettings

/// Seansın bitiş zamanı gelince kalkanı kaldırır; uygulama kapatılmış olsa
/// bile çalışır. Ad ve mağaza adı ana uygulamadakiyle aynı olmalı.
class DeviceActivityMonitorExtension: DeviceActivityMonitor {
  private let store = ManagedSettingsStore(named: ManagedSettingsStore.Name("fidan"))

  override func intervalDidEnd(for activity: DeviceActivityName) {
    super.intervalDidEnd(for: activity)
    if activity == DeviceActivityName("fidan.focus") {
      store.clearAllSettings()
    }
  }
}
