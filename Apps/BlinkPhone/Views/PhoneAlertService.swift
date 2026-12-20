import UserNotifications

/// Local notifications only: iOS suspends the app in the background, so alerts arrive
/// while Blink is open or recently active, not as a guaranteed lock-screen push.
@MainActor
final class PhoneAlertService {
  func requestAuthorization() async {
    _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
  }

  func post(_ display: MacStatusDisplay) {
    let content = UNMutableNotificationContent()
    content.title = display.title
    content.body = display.detail
    content.sound = .default
    let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
    UNUserNotificationCenter.current().add(request)
  }
}
