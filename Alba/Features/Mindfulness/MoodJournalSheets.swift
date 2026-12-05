import SwiftData
import SwiftUI

struct NewMoodJournalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]
    let recentEntries: [MoodJournalEntry]

    @State private var moodLevel = 4
    @State private var moodTag: MoodTag = .sereno
    @State private var eventsText = ""
    @State private var thoughtsText = ""
    @State private var isGenerating = false

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    private var recentAverage: Double {
        guard !recentEntries.isEmpty else { return Double(moodLevel) }
        return Double(recentEntries.reduce(0) { $0 + $1.moodLevel }) / Double(recentEntries.count)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Come ti senti oggi?") {
                    Stepper("Livello emotivo: \(moodLevel) / 5", value: $moodLevel, in: 1...5)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(MoodTag.allCases) { tag in
                                let picked = moodTag == tag
                                Button {
                                    moodTag = tag
                                    HapticService.shared.selection()
                                } label: {
                                    Text("\(tag.emoji) \(tag.label)")
                                        .font(AlbaTypography.caption.weight(picked ? .semibold : .regular))
                                        .padding(.horizontal, 11)
                                        .padding(.vertical, 7)
                                        .foregroundStyle(picked ? Color.white : AlbaTheme.textPrimary)
                                        .background(Capsule().fill(picked ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceSecondary))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Section("Cosa è successo oggi?") {
                    TextEditor(text: $eventsText)
                        .frame(minHeight: 85)
                }

                Section("Pensieri & riflessioni libere") {
                    TextEditor(text: $thoughtsText)
                        .frame(minHeight: 95)
                }

                if isGenerating {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Alba sta preparando uno spunto empatico...")
                            .font(AlbaTypography.caption)
                    }
                }
            }
            .navigationTitle("Diario Emotivo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        saveJournal()
                    }
                    .disabled((eventsText + thoughtsText).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isGenerating)
                }
            }
        }
    }

    private func saveJournal() {
        isGenerating = true
        Task {
            let ai = AIServiceFactory.current(provider: profile.aiProvider)
            let result = await ai.reflectOnMoodJournal(
                moodLevel: moodLevel,
                moodTag: moodTag,
                eventsText: eventsText,
                thoughtsText: thoughtsText,
                recentMoodAverage: recentAverage
            )
            await MainActor.run {
                let entry = MoodJournalEntry(
                    moodLevel: moodLevel,
                    moodTag: moodTag,
                    eventsText: eventsText,
                    thoughtsText: thoughtsText,
                    aiReflection: result.empatheticReflection,
                    aiActionTip: result.practicalTip
                )
                modelContext.insert(entry)
                progressManager.awardSap(action: .moodJournaled, note: "Pagina di diario salvata", in: modelContext)
                isGenerating = false
                dismiss()
            }
        }
    }
}
