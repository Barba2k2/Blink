import AppKit
import BlinkCore
import UserNotifications

final class NotificationActionHandler: NSObject, UNUserNotificationCenterDelegate {
  func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
  ) async {
    guard response.actionIdentifier == NotificationService.openWiFiAction,
      let url = URL(string: "x-apple.systempreferences:com.apple.wifi-settings-extension")
    else { return }
    await MainActor.run { _ = NSWorkspace.shared.open(url) }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification
  ) async -> UNNotificationPresentationOptions {
    [.banner, .sound]
  }
}
