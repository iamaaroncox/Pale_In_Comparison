import Foundation

/// How the overlay looks. Every value ranges from 0 to 1.
struct PaleSettings: Codable, Equatable {
    var opacity: Float = 0.45
    /// 0 is neutral grey, 1 is amber.
    var warmth: Float = 0
    var grain: Float = 0.06
    var vignette: Float = 0.30
}

/// Everything Pale saves.
struct PaleConfig: Codable, Equatable {
    var enabled = true
    var settings = PaleSettings()
    var lockUntil: Date?

    /// Locking a stronger filter could leave someone stuck with a screen they can't read.
    var canLock: Bool { enabled && settings.opacity <= 0.8 && settings.grain <= 0.2 }

    func isLocked(at date: Date = Date()) -> Bool {
        lockUntil.map { date < $0 } ?? false
    }
}
