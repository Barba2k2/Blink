import UserNotifications

/// Local notifications only: iOS suspends the app in the background, so alerts arrive
/// while Blink is open or recently active, not as a guaranteed lock-screen push.
@MainActor
final class PhoneAlertService {
  func requestAuthorization() async {
    _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
  }

  func post(_ appearance: LinkAppearance) {
    let content = UNMutableNotificationContent()
    content.title = appearance.title
    content.body = appearance.detail
    content.sound = .default
    let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
    UNUserNotificationCenter.current().add(request)
  }
}
