import Foundation

/// Persisted app configuration (ARCHITECTURE §5).
///
/// Decoding is forgiving: every key falls back to its default, so an older or
/// partial JSON file never blocks launch. Call `normalized()` after decoding or
/// after any mutation — it repairs invariants (2 stacks, ≥1 face, clamped values).
struct AppSettings: Codable, Equatable, Sendable {
    static let schemaVersion = 1

    var version: Int
    var clockFaces: [FaceConfig]
    var stacks: [StackConfig]
    var photoAlbumIds: [String]

    var batteryGuardPercent: Int
    /// `nil` = Auto-Off disabled.
    var autoOffMinutes: Int?
    var dimAfterSeconds: Int
    var nightSchedule: NightSchedule

    var motionWake: Bool
    var requireFaceID: Bool

    var lastPage: Int
    var lastFaceID: UUID?

    var photoIntervalSeconds: Int
    var pixelShiftEnabled: Bool
    var snoozeMinutes: Int
    var hasCompletedOnboarding: Bool

    init(
        version: Int = AppSettings.schemaVersion,
        clockFaces: [FaceConfig] = AppSettings.defaultFaces,
        stacks: [StackConfig] = AppSettings.defaultStacks,
        photoAlbumIds: [String] = [],
        batteryGuardPercent: Int = 20,
        autoOffMinutes: Int? = nil,
        dimAfterSeconds: Int = 120,
        nightSchedule: NightSchedule = .standard,
        motionWake: Bool = false,
        requireFaceID: Bool = false,
        lastPage: Int = SettingsLimits.defaultPage,
        lastFaceID: UUID? = nil,
        photoIntervalSeconds: Int = 30,
        pixelShiftEnabled: Bool = true,
        snoozeMinutes: Int = 9,
        hasCompletedOnboarding: Bool = false
    ) {
        self.version = version
        self.clockFaces = clockFaces
        self.stacks = stacks
        self.photoAlbumIds = photoAlbumIds
        self.batteryGuardPercent = batteryGuardPercent
        self.autoOffMinutes = autoOffMinutes
        self.dimAfterSeconds = dimAfterSeconds
        self.nightSchedule = nightSchedule
        self.motionWake = motionWake
        self.requireFaceID = requireFaceID
        self.lastPage = lastPage
        self.lastFaceID = lastFaceID
        self.photoIntervalSeconds = photoIntervalSeconds
        self.pixelShiftEnabled = pixelShiftEnabled
        self.snoozeMinutes = snoozeMinutes
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    static let standard = AppSettings().normalized()

    // MARK: - Defaults

    /// New-install faces: Digital (white) · Analog · World · Solar · Float (DESIGN §12).
    static var defaultFaces: [FaceConfig] {
        [
            FaceConfig(kind: .digital, color: .white, showDate: true),
            FaceConfig(kind: .analog, color: .white, showDate: true),
            FaceConfig(kind: .world, color: .white, showDate: true),
            FaceConfig(kind: .solar, color: .white, showDate: false),
            FaceConfig(kind: .float, color: .white, showDate: false)
        ]
    }

    /// Two stacks (D7). Now Playing is not included by default: it needs a
    /// Media Library permission that should be asked just-in-time.
    static var defaultStacks: [StackConfig] {
        [
            StackConfig(widgets: [.date, .weather, .calendar], accent: .white),
            StackConfig(widgets: [.battery, .timer, .stopwatch], accent: .orange)
        ]
    }

    // MARK: - Normalization

    func normalized() -> AppSettings {
        var copy = self
        copy.version = Self.schemaVersion

        if copy.clockFaces.isEmpty {
            copy.clockFaces = Self.defaultFaces
        }
        if copy.clockFaces.count > SettingsLimits.maxClockFaces {
            copy.clockFaces = Array(copy.clockFaces.prefix(SettingsLimits.maxClockFaces))
        }
        let faceIDs = Set(copy.clockFaces.map(\.id))
        if let last = copy.lastFaceID, !faceIDs.contains(last) {
            copy.lastFaceID = nil
        }
        if copy.lastFaceID == nil {
            copy.lastFaceID = copy.clockFaces.first?.id
        }

        copy.stacks = Self.normalizedStacks(copy.stacks)

        copy.batteryGuardPercent = copy.batteryGuardPercent.clamped(to: SettingsLimits.batteryGuard)
        copy.autoOffMinutes = copy.autoOffMinutes.map { $0.clamped(to: SettingsLimits.autoOffMinutes) }
        copy.dimAfterSeconds = copy.dimAfterSeconds.clamped(to: SettingsLimits.dimAfterSeconds)
        copy.lastPage = copy.lastPage.clamped(to: 0...(SettingsLimits.pageCount - 1))
        copy.photoIntervalSeconds = copy.photoIntervalSeconds.clamped(to: SettingsLimits.photoIntervalSeconds)
        copy.snoozeMinutes = copy.snoozeMinutes.clamped(to: SettingsLimits.snoozeMinutes)
        copy.nightSchedule = copy.nightSchedule.normalized()

        return copy
    }

    private static func normalizedStacks(_ stacks: [StackConfig]) -> [StackConfig] {
        var result = Array(stacks.prefix(2))
        while result.count < 2 {
            result.append(defaultStacks[result.count])
        }
        for index in result.indices {
            if result[index].widgets.isEmpty {
                result[index].widgets = defaultStacks[index].widgets
            }
            if result[index].widgets.count > SettingsLimits.maxWidgetsPerStack {
                result[index].widgets = Array(result[index].widgets.prefix(SettingsLimits.maxWidgetsPerStack))
            }
        }
        return result
    }

    // MARK: - Codable (forgiving)

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let fallback = AppSettings.standard

        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? fallback.version
        clockFaces = try container.decodeIfPresent([FaceConfig].self, forKey: .clockFaces) ?? fallback.clockFaces
        stacks = try container.decodeIfPresent([StackConfig].self, forKey: .stacks) ?? fallback.stacks
        photoAlbumIds = try container.decodeIfPresent([String].self, forKey: .photoAlbumIds) ?? fallback.photoAlbumIds
        batteryGuardPercent = try container.decodeIfPresent(Int.self, forKey: .batteryGuardPercent) ?? fallback.batteryGuardPercent
        autoOffMinutes = try container.decodeIfPresent(Int.self, forKey: .autoOffMinutes)
        dimAfterSeconds = try container.decodeIfPresent(Int.self, forKey: .dimAfterSeconds) ?? fallback.dimAfterSeconds
        nightSchedule = try container.decodeIfPresent(NightSchedule.self, forKey: .nightSchedule) ?? fallback.nightSchedule
        motionWake = try container.decodeIfPresent(Bool.self, forKey: .motionWake) ?? fallback.motionWake
        requireFaceID = try container.decodeIfPresent(Bool.self, forKey: .requireFaceID) ?? fallback.requireFaceID
        lastPage = try container.decodeIfPresent(Int.self, forKey: .lastPage) ?? fallback.lastPage
        lastFaceID = try container.decodeIfPresent(UUID.self, forKey: .lastFaceID)
        photoIntervalSeconds = try container.decodeIfPresent(Int.self, forKey: .photoIntervalSeconds) ?? fallback.photoIntervalSeconds
        pixelShiftEnabled = try container.decodeIfPresent(Bool.self, forKey: .pixelShiftEnabled) ?? fallback.pixelShiftEnabled
        snoozeMinutes = try container.decodeIfPresent(Int.self, forKey: .snoozeMinutes) ?? fallback.snoozeMinutes
        hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? fallback.hasCompletedOnboarding
    }
}
