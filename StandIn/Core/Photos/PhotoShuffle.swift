import Foundation

/// One shuffled pass through the deduplicated library selection at a time.
struct PhotoShuffle {
    let assetIDs: [String]
    private var remaining: [String] = []
    private var lastShown: String?

    init(assetIDs: [String]) {
        var seen = Set<String>()
        self.assetIDs = assetIDs.filter { seen.insert($0).inserted }
    }

    mutating func nextCandidate() -> String? {
        if remaining.isEmpty {
            remaining = assetIDs.shuffled()
            if remaining.count > 1, remaining.last == lastShown {
                remaining.swapAt(0, remaining.count - 1)
            }
        }
        return remaining.popLast()
    }

    mutating func didShow(_ id: String) {
        lastShown = id
    }
}
