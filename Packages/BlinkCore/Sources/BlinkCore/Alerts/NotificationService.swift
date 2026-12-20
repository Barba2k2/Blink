import Foundation
import Observation
import UserNotifications

@MainActor
@Observable
public final class NotificationService {
  public private(set) var permission: NotificationPermission = .notDetermined
  public private(set) var lastDeliveryFailed = false

  public nonisolated static let outageCategory = "outage"
  public nonisolated static let openWiFiAction = "openWiFi"

  public init() {}

  public func requestAuthorization() async {
    let center = UNUserNotificationCenter.current()
    let openWiFi = UNNotificationAction(identifier: Self.openWiFiAction, title: "Open Wi-Fi settings", options: [.foreground])
    center.setNotificationCategories([
      UNNotificationCategory(identifier: Self.outageCategory, actions: [openWiFi], intentIdentifiers: [])
    ])
    _ = try? await center.requestAuthorization(options: [.alert, .sound])
    await refreshPermission()
  }

  public func refreshPermission() async {
    let settings = await UNUserNotificationCenter.current().notificationSettings()
    switch settings.authorizationStatus {
    case .notDetermined: permission = .notDetermined
    case .denied: permission = .blocked
    default: permission = .allowed
    }
  }

  public func notify(_ event: DetectionEvent) {
    guard permission == .allowed else { return }
    let message = AlertMessageHelper.message(for: event)
    let content = UNMutableNotificationContent()
    content.title = message.title
    content.body = message.body
    content.sound = .default
    if !event.isRecovery { content.categoryIdentifier = Self.outageCategory }
    let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
    Task {
      do {
        try await UNUserNotificationCenter.current().add(request)
        lastDeliveryFailed = false
      } catch {
        lastDeliveryFailed = true
      }
    }
  }
}
