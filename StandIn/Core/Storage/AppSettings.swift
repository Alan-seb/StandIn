import Foundation

/// Persisted app configuration (ARCHITECTURE §5).
///
/// Decoding is forgiving: every key falls back to its default, so an older or
/// partial JSON file never blocks launch. Call `normalized()` after decoding or
/// after any mutation — it repairs invariants (2 stacks, ≥1 face, clamped values).
struct AppSettings: Codable, Equatable, Sendable {
    static let schemaVersion = 2

    var version: Int
    var clockFaces: [FaceConfig]
    var stacks: [StackConfig]
    var photoAlbumIds: [String]

    var batteryGuardPercent: Int
    /// `nil` = Auto-Off disabled.
    var autoOffMinutes: Int?
    var dimAfterSeconds: Int
    var nightSchedule: NightSchedule
    var nightBrightness: Double

    var motionWake: Bool
    var requireFaceID: Bool
    var haptics: Bool

    var lastPage: Int
    var lastFaceID: UUID?

    var photoIntervalSeconds: Int
    var showsPhotoTime: Bool
    var softPortraitEdges: Bool
    var pixelShiftEnabled: Bool
    var snoozeMinutes: Int
    var alarms: [StandInAlarm]
    var musicControlsEnabled: Bool
    var nowPlayingTakeover: Bool
    var hasCompletedOnboarding: Bool
    /// Display brightness while Active. `nil` = follow the system brightness.
    var preferredBrightness: Double?

    init(
        version: Int = AppSettings.schemaVersion,
        clockFaces: [FaceConfig] = AppSettings.defaultFaces,
        stacks: [StackConfig] = AppSettings.defaultStacks,
        photoAlbumIds: [String] = [],
        batteryGuardPercent: Int = 20,
        autoOffMinutes: Int? = nil,
        dimAfterSeconds: Int = 120,
        nightSchedule: NightSchedule = .standard,
        nightBrightness: Double = PowerLevels.night,
        motionWake: Bool = false,
        requireFaceID: Bool = false,
        haptics: Bool = false,
        lastPage: Int = SettingsLimits.defaultPage,
        lastFaceID: UUID? = nil,
        photoIntervalSeconds: Int = 30,
        showsPhotoTime: Bool = false,
        softPortraitEdges: Bool = true,
        pixelShiftEnabled: Bool = true,
        snoozeMinutes: Int = 9,
        alarms: [StandInAlarm] = [],
        musicControlsEnabled: Bool = false,
        nowPlayingTakeover: Bool = false,
        hasCompletedOnboarding: Bool = false,
        preferredBrightness: Double? = nil
    ) {
        self.version = version
        self.clockFaces = clockFaces
        self.stacks = stacks
        self.photoAlbumIds = photoAlbumIds
        self.batteryGuardPercent = batteryGuardPercent
        self.autoOffMinutes = autoOffMinutes
        self.dimAfterSeconds = dimAfterSeconds
        self.nightSchedule = nightSchedule
        self.nightBrightness = nightBrightness
        self.motionWake = motionWake
        self.requireFaceID = requireFaceID
        self.haptics = haptics
        self.lastPage = lastPage
        self.lastFaceID = lastFaceID
        self.photoIntervalSeconds = photoIntervalSeconds
        self.showsPhotoTime = showsPhotoTime
        self.softPortraitEdges = softPortraitEdges
        self.pixelShiftEnabled = pixelShiftEnabled
        self.snoozeMinutes = snoozeMinutes
        self.alarms = alarms
        self.musicControlsEnabled = musicControlsEnabled
        self.nowPlayingTakeover = nowPlayingTakeover
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.preferredBrightness = preferredBrightness
    }

    static let standard = AppSettings().normalized()

    // MARK: - Defaults

    /// Accent choices from the reference board. Previously saved faces keep their settings.
    static var defaultFaces: [FaceConfig] {
        [
            FaceConfig(kind: .digital, color: .orange, showDate: true),
            FaceConfig(kind: .analog, color: .orange, showDate: true),
            FaceConfig(kind: .world, color: .cyan, showDate: false, use24Hour: true),
            FaceConfig(kind: .solar, color: .orange, showDate: true),
            FaceConfig(kind: .float, color: .purple, showDate: true)
        ]
    }

    /// Two stacks (D7). Now Playing is not included by default: it needs a
    /// Media Library permission that should be asked just-in-time.
    static var defaultStacks: [StackConfig] {
        [
            StackConfig(widgets: [.date, .weather, .calendar, .clock, .timer, .stopwatch], accent: .orange),
            StackConfig(widgets: [.battery, .monthCalendar], accent: .green)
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

        if version < 2 {
            if copy.stacks.map(\.widgets) == [[.date, .weather, .calendar], [.battery, .timer, .stopwatch]] {
                for index in copy.stacks.indices {
                    copy.stacks[index].widgets = Self.defaultStacks[index].widgets
                }
            } else if copy.stacks.count == 2 {
                for (index, kind) in [WidgetKind.clock, .monthCalendar].enumerated() {
                    if !copy.stacks.contains(where: { $0.widgets.contains(kind) }) {
                        copy.stacks[index].widgets.append(kind)
                    }
                }
            }
        }
        copy.stacks = Self.normalizedStacks(copy.stacks)

        copy.batteryGuardPercent = copy.batteryGuardPercent.clamped(to: SettingsLimits.batteryGuard)
        copy.autoOffMinutes = copy.autoOffMinutes.map { $0.clamped(to: SettingsLimits.autoOffMinutes) }
        copy.dimAfterSeconds = copy.dimAfterSeconds.clamped(to: SettingsLimits.dimAfterSeconds)
        copy.lastPage = copy.lastPage.clamped(to: 0...(SettingsLimits.pageCount - 1))
        copy.photoIntervalSeconds = copy.photoIntervalSeconds.clamped(to: SettingsLimits.photoIntervalSeconds)
        copy.snoozeMinutes = copy.snoozeMinutes.clamped(to: SettingsLimits.snoozeMinutes)
        copy.nightBrightness = min(max(copy.nightBrightness, SettingsLimits.nightBrightness.lowerBound), SettingsLimits.nightBrightness.upperBound)
        copy.nightSchedule = copy.nightSchedule.normalized()
        if let brightness = copy.preferredBrightness {
            let clamped = Swift.min(Swift.max(brightness, SettingsLimits.brightness.lowerBound), SettingsLimits.brightness.upperBound)
            copy.preferredBrightness = clamped
        }

        return copy
    }

    private static func normalizedStacks(_ stacks: [StackConfig]) -> [StackConfig] {
        var result = Array(stacks.prefix(2))
        while result.count < 2 {
            result.append(defaultStacks[result.count])
        }
        for index in result.indices {
            var seen = Set<WidgetKind>()
            result[index].widgets = result[index].widgets.filter { seen.insert($0).inserted }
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

        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1
        clockFaces = try container.decodeIfPresent([FaceConfig].self, forKey: .clockFaces) ?? fallback.clockFaces
        stacks = try container.decodeIfPresent([StackConfig].self, forKey: .stacks) ?? fallback.stacks
        photoAlbumIds = try container.decodeIfPresent([String].self, forKey: .photoAlbumIds) ?? fallback.photoAlbumIds
        batteryGuardPercent = try container.decodeIfPresent(Int.self, forKey: .batteryGuardPercent) ?? fallback.batteryGuardPercent
        autoOffMinutes = try container.decodeIfPresent(Int.self, forKey: .autoOffMinutes)
        dimAfterSeconds = try container.decodeIfPresent(Int.self, forKey: .dimAfterSeconds) ?? fallback.dimAfterSeconds
        nightSchedule = try container.decodeIfPresent(NightSchedule.self, forKey: .nightSchedule) ?? fallback.nightSchedule
        nightBrightness = (try? container.decode(Double.self, forKey: .nightBrightness)) ?? PowerLevels.night
        motionWake = try container.decodeIfPresent(Bool.self, forKey: .motionWake) ?? fallback.motionWake
        requireFaceID = try container.decodeIfPresent(Bool.self, forKey: .requireFaceID) ?? fallback.requireFaceID
        haptics = (try? container.decode(Bool.self, forKey: .haptics)) ?? false
        lastPage = try container.decodeIfPresent(Int.self, forKey: .lastPage) ?? fallback.lastPage
        lastFaceID = try container.decodeIfPresent(UUID.self, forKey: .lastFaceID)
        photoIntervalSeconds = try container.decodeIfPresent(Int.self, forKey: .photoIntervalSeconds) ?? fallback.photoIntervalSeconds
        pixelShiftEnabled = try container.decodeIfPresent(Bool.self, forKey: .pixelShiftEnabled) ?? fallback.pixelShiftEnabled
        showsPhotoTime = try container.decodeIfPresent(Bool.self, forKey: .showsPhotoTime) ?? fallback.showsPhotoTime
        softPortraitEdges = try container.decodeIfPresent(Bool.self, forKey: .softPortraitEdges) ?? fallback.softPortraitEdges
        snoozeMinutes = try container.decodeIfPresent(Int.self, forKey: .snoozeMinutes) ?? fallback.snoozeMinutes
        alarms = (try? container.decode([StandInAlarm].self, forKey: .alarms)) ?? []
        musicControlsEnabled = (try? container.decode(Bool.self, forKey: .musicControlsEnabled)) ?? false
        nowPlayingTakeover = try container.decodeIfPresent(Bool.self, forKey: .nowPlayingTakeover) ?? false
        hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? fallback.hasCompletedOnboarding
        preferredBrightness = try container.decodeIfPresent(Double.self, forKey: .preferredBrightness)
    }
}
