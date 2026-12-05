import Foundation
import SwiftData

@Model
final class MeditationSessionLog {
    var id: UUID = UUID()
    var date: Date = Date()
    var meditationId: String = ""
    var title: String = ""
    var durationMinutes: Int = 6
    var soundscapeRaw: String = SoundscapeType.pioggiaCalda.rawValue
    var moodBefore: Int = 3 // 1...5
    var moodAfter: Int = 4 // 1...5

    init(
        date: Date = Date(),
        meditationId: String,
        title: String,
        durationMinutes: Int,
        soundscape: SoundscapeType,
        moodBefore: Int,
        moodAfter: Int
    ) {
        self.date = date
        self.meditationId = meditationId
        self.title = title
        self.durationMinutes = durationMinutes
        self.soundscapeRaw = soundscape.rawValue
        self.moodBefore = moodBefore
        self.moodAfter = moodAfter
    }

    var soundscape: SoundscapeType {
        get { SoundscapeType(rawValue: soundscapeRaw) ?? .pioggiaCalda }
        set { soundscapeRaw = newValue.rawValue }
    }
}

@Model
final class MoodJournalEntry {
    var id: UUID = UUID()
    var date: Date = Date()
    var moodLevel: Int = 4 // 1...5
    var moodTagRaw: String = MoodTag.sereno.rawValue
    var eventsText: String = ""
    var thoughtsText: String = ""
    var aiReflection: String = ""
    var aiActionTip: String = ""

    init(
        date: Date = Date(),
        moodLevel: Int,
        moodTag: MoodTag,
        eventsText: String,
        thoughtsText: String,
        aiReflection: String,
        aiActionTip: String
    ) {
        self.date = date
        self.moodLevel = moodLevel
        self.moodTagRaw = moodTag.rawValue
        self.eventsText = eventsText
        self.thoughtsText = thoughtsText
        self.aiReflection = aiReflection
        self.aiActionTip = aiActionTip
    }

    var moodTag: MoodTag {
        get { MoodTag(rawValue: moodTagRaw) ?? .sereno }
        set { moodTagRaw = newValue.rawValue }
    }
}
