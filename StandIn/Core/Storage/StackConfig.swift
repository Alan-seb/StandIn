import Foundation

/// One Smart Stack slot on the Widgets page (D7: exactly two stacks).
struct StackConfig: Codable, Identifiable, Equatable, Sendable {
    var id: UUID
    var widgets: [WidgetKind]
    var autoRotate: Bool
    var accent: ColorToken

    init(
        id: UUID = UUID(),
        widgets: [WidgetKind],
        autoRotate: Bool = true,
        accent: ColorToken = .white
    ) {
        self.id = id
        self.widgets = widgets
        self.autoRotate = autoRotate
        self.accent = accent
    }
}
