# Provisional defaults

Values the PRD leaves open. Each is what the code uses today; change the code and this file together.

| Item | Current value | Where |
|---|---|---|
| Minimum OS | macOS 14, iOS 17 | `project.yml`, `Package.swift` |
| Check interval | 15 s | `MonitorConfiguration` |
| Request timeout | 5 s | `MonitorConfiguration` |
| Failures to confirm an outage | 2 consecutive rounds, any success means online | `MonitorConfiguration` |
| Reliability window | 30 days, rounded down | `MonitorConfiguration` |
| Control targets | gstatic.com generate_204, cloudflare.com cdn-cgi/trace | `MonitorConfiguration` |
| Speed test endpoint | speed.cloudflare.com | `SpeedTestRunner` |
| iPhone silence limit | 15 s | `SilenceWatchdog` |
| Heartbeat | 5 s | `SignalSender` |
| License | not chosen | n/a |
