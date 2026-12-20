import Observation
import ServiceManagement

@MainActor
@Observable
final class LaunchAtLoginService {
  private(set) var status: SMAppService.Status = SMAppService.mainApp.status
  private(set) var lastChangeFailed = false

  var isEnabled: Bool { status == .enabled }
  var needsApproval: Bool { status == .requiresApproval }

  func setEnabled(_ enabled: Bool) {
    do {
      if enabled {
        try SMAppService.mainApp.register()
      } else {
        try SMAppService.mainApp.unregister()
      }
      lastChangeFailed = false
    } catch {
      lastChangeFailed = true
    }
    status = SMAppService.mainApp.status
  }

  func refresh() {
    status = SMAppService.mainApp.status
  }
}
