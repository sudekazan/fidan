import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Engel ekranının görünümü. Metin ve renkleri ana uygulama App Group'a yazar
/// (Flutter'daki çeviri ve temadan); burada metin ya da renk sabiti yok.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
  override func configuration(shielding application: Application) -> ShieldConfiguration {
    make()
  }

  override func configuration(
    shielding application: Application, in category: ActivityCategory
  ) -> ShieldConfiguration {
    make()
  }

  override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
    make()
  }

  override func configuration(
    shielding webDomain: WebDomain, in category: ActivityCategory
  ) -> ShieldConfiguration {
    make()
  }

  private func make() -> ShieldConfiguration {
    let d = UserDefaults(suiteName: "group.com.sudekazan.fidan")
    func color(_ key: String) -> UIColor? {
      guard let v = d?.object(forKey: "blocking.\(key)") as? Int else { return nil }
      return UIColor(
        red: CGFloat((v >> 16) & 0xFF) / 255,
        green: CGFloat((v >> 8) & 0xFF) / 255,
        blue: CGFloat(v & 0xFF) / 255,
        alpha: CGFloat((v >> 24) & 0xFF) / 255
      )
    }
    let text = color("text") ?? .label
    return ShieldConfiguration(
      backgroundBlurStyle: .systemMaterial,
      backgroundColor: color("background"),
      icon: UIImage(named: "ShieldIcon"),
      title: ShieldConfiguration.Label(text: d?.string(forKey: "blocking.title") ?? "", color: text),
      subtitle: ShieldConfiguration.Label(
        text: d?.string(forKey: "blocking.subtitle") ?? "", color: text),
      primaryButtonLabel: ShieldConfiguration.Label(
        text: d?.string(forKey: "blocking.button") ?? "", color: .white),
      primaryButtonBackgroundColor: color("accent")
    )
  }
}
