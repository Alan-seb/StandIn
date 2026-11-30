import Foundation

/// Per-stack cursor: manual selection, a 10-minute pin after a swipe, and the
/// relevance result when auto-rotate is on (PHASES §Phase 3, DESIGN §13).
struct WidgetRotation: Equatable, Sendable {
    /// A manual swipe pins the card for ten minutes.
    static let pinDuration: TimeInterval = 10 * 60

    private(set) var manualIndex: Int
    private(set) var pinnedIndex: Int?
    private(set) var pinExpiresAt: Date?

    init(manualIndex: Int = 0) {
        self.manualIndex = manualIndex
    }

    func activePin(at date: Date) -> Int? {
        guard let pinnedIndex, let pinExpiresAt, date < pinExpiresAt else { return nil }
        return pinnedIndex
    }

    mutating func select(_ index: Int, at date: Date) {
        manualIndex = index
        pinnedIndex = index
        pinExpiresAt = date.addingTimeInterval(Self.pinDuration)
    }

    func index(
        in widgets: [WidgetKind],
        context: WidgetContext,
        autoRotate: Bool,
        at date: Date
    ) -> Int {
        guard !widgets.isEmpty else { return 0 }

        if let pin = activePin(at: date), widgets.indices.contains(pin) {
            return pin
        }
        if !autoRotate {
            return widgets.indices.contains(manualIndex) ? manualIndex : 0
        }
        return RelevanceEngine.bestIndex(
            in: widgets,
            context: context,
            after: widgets.indices.contains(manualIndex) ? manualIndex : nil
        )
    }
}
