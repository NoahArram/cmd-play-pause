/// Two quick, clean taps of a modifier. `input` counts keys and clicks: any change means it was a shortcut.
struct DoubleTap {
    var limit = 0.3 // longest tap, and longest gap between the two
    private var pressedAt: Double?, releasedAt: Double?
    private var input: UInt32 = 0

    mutating func press(at time: Double, input now: UInt32) {
        if let released = releasedAt, time - released > limit || now != input { releasedAt = nil }
        if releasedAt == nil { input = now }
        pressedAt = time
    }

    /// True when this release completes a double tap.
    mutating func release(at time: Double, input now: UInt32) -> Bool {
        guard let pressed = pressedAt else { return false }
        pressedAt = nil
        guard time - pressed <= limit, now == input else { releasedAt = nil; return false }
        if releasedAt != nil { releasedAt = nil; return true }
        releasedAt = time
        return false
    }

    mutating func cancel() { pressedAt = nil; releasedAt = nil }
}
