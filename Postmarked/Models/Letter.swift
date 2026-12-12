import Foundation
import SwiftData

@Model
final class Letter {
    var id: UUID
    var createdAt: Date
    var unlockAt: Date
    var title: String
    var textContent: String
    var audioPath: String
    var isOpened: Bool

    init(title: String, unlockAt: Date, textContent: String = "", audioPath: String = "") {
        self.id = UUID()
        self.createdAt = Date()
        self.unlockAt = unlockAt
        self.title = title
        self.textContent = textContent
        self.audioPath = audioPath
        self.isOpened = false
    }

    var isUnlocked: Bool {
        unlockAt <= Date()
    }

    var hasAudio: Bool {
        !audioPath.isEmpty
    }
}
