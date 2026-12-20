import Foundation

/// Default destination is Cloudflare's public speed endpoint; the PRD asks for
/// configurable destinations, so the base URL is injectable.
public struct SpeedTestRunner: Sendable {
  private let baseURL: URL
  private let downloadBytes: Int
  private let uploadBytes: Int

  public init(
    baseURL: URL = URL(string: "https://speed.cloudflare.com")!,
    downloadBytes: Int = 25_000_000,
    uploadBytes: Int = 10_000_000
  ) {
    self.baseURL = baseURL
    self.downloadBytes = downloadBytes
    self.uploadBytes = uploadBytes
  }

  public func run(onPhase: @MainActor @Sendable (SpeedTestPhase) -> Void) async throws -> SpeedSample {
    await onPhase(.measuringLatency)
    let idle = try await latencySamples(count: 5)
    await onPhase(.downloading)
    async let loaded = latencySamples(count: 3, spacing: .milliseconds(400))
    let download = try await measureDownload()
    let loadedSamples = try await loaded
    await onPhase(.uploading)
    let upload = try await measureUpload()
    return SpeedSample(
      downloadMbps: download,
      uploadMbps: upload,
      idleLatencyMs: SpeedMath.median(idle),
      loadedLatencyMs: SpeedMath.median(loadedSamples)
    )
  }

  private func url(_ path: String, bytes: Int? = nil) -> URL {
    var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
    if let bytes { components.queryItems = [URLQueryItem(name: "bytes", value: String(bytes))] }
    return components.url!
  }

  private func latencySamples(count: Int, spacing: Duration = .zero) async throws -> [Double] {
    let session = URLSession(configuration: .ephemeral)
    var samples: [Double] = []
    for _ in 0..<count {
      let clock = ContinuousClock()
      let start = clock.now
      _ = try await session.data(from: url("__down", bytes: 0))
      samples.append(Self.milliseconds(start.duration(to: clock.now)))
      if spacing > .zero { try await Task.sleep(for: spacing) }
    }
    return samples
  }

  private func measureDownload() async throws -> Double {
    let session = URLSession(configuration: .ephemeral)
    let clock = ContinuousClock()
    let start = clock.now
    let (file, _) = try await session.download(from: url("__down", bytes: downloadBytes))
    let seconds = Self.seconds(start.duration(to: clock.now))
    let size = (try? FileManager.default.attributesOfItem(atPath: file.path)[.size] as? Int) ?? 0
    try? FileManager.default.removeItem(at: file)
    return SpeedMath.mbps(bytes: size, seconds: seconds)
  }

  private func measureUpload() async throws -> Double {
    let session = URLSession(configuration: .ephemeral)
    var request = URLRequest(url: url("__up"))
    request.httpMethod = "POST"
    let clock = ContinuousClock()
    let start = clock.now
    _ = try await session.upload(for: request, from: Data(count: uploadBytes))
    return SpeedMath.mbps(bytes: uploadBytes, seconds: Self.seconds(start.duration(to: clock.now)))
  }

  private static func seconds(_ duration: Duration) -> Double {
    Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
  }

  private static func milliseconds(_ duration: Duration) -> Double { seconds(duration) * 1_000 }
}
