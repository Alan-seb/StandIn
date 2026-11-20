import Foundation
import OSLog

/// Storage seam so `SettingsStore` can run against disk, memory, or a test double.
protocol SettingsPersisting {
    func load() -> AppSettings?
    func save(_ settings: AppSettings)
}

/// JSON file in `Application Support/StandIn/settings.json`.
///
/// Synchronous by design: the file is a few KB and is read once at launch.
/// Failures are logged and never thrown — a missing or corrupt file falls back
/// to defaults instead of blocking the app.
final class FileSettingsPersistence: SettingsPersisting {
    private static let logger = Logger(subsystem: "com.alox.standin", category: "Settings")
    private static let fileName = "settings.json"

    private let fileURL: URL

    init(fileManager: FileManager = .default) {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let directory = base.appendingPathComponent("StandIn", isDirectory: true)
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            Self.logger.error("Could not create settings directory: \(error.localizedDescription, privacy: .public)")
        }
        fileURL = directory.appendingPathComponent(Self.fileName, conformingTo: .json)
    }

    func load() -> AppSettings? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        do {
            return try JSONDecoder().decode(AppSettings.self, from: data)
        } catch {
            Self.logger.error("Settings decode failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    func save(_ settings: AppSettings) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            let data = try encoder.encode(settings)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            Self.logger.error("Settings save failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

/// Test/preview double. Records writes so tests can assert persistence behavior.
final class InMemorySettingsPersistence: SettingsPersisting {
    private(set) var stored: AppSettings?
    private(set) var saveCount = 0

    init(stored: AppSettings? = nil) {
        self.stored = stored
    }

    func load() -> AppSettings? {
        stored
    }

    func save(_ settings: AppSettings) {
        stored = settings
        saveCount += 1
    }
}
