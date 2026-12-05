import SwiftData
import SwiftUI

// MARK: - Hub Salute (Moduli A, B, G, H)

struct HealthHubView: View {
    @Environment(AppRouter.self) private var router
    @Query private var profiles: [UserProfile]
    @Query(sort: \BodyMeasurement.date, order: .reverse) private var measurements: [BodyMeasurement]
    @Query(sort: \LabResult.recordedAt, order: .reverse) private var labResults: [LabResult]
    @Query(sort: \SleepRecord.date, order: .reverse) private var sleepRecords: [SleepRecord]
    @Query(sort: \MedicalAppointment.scheduledAt, order: .forward) private var appointments: [MedicalAppointment]

    private var sex: BiologicalSex { profiles.first?.sex ?? .donna }

    private var outOfRangeCount: Int {
        var latestByKey: [String: LabResult] = [:]
        for item in labResults where latestByKey[item.markerKey] == nil {
            latestByKey[item.markerKey] = item
        }
        return latestByKey.values.filter {
            LabReferenceCatalog.evaluate(markerKey: $0.markerKey, value: $0.value, sex: sex).isOutOfRange
        }.count
    }

    private var nextAppointment: MedicalAppointment? {
        appointments.first { !$0.isCompleted && $0.scheduledAt >= Date().addingTimeInterval(-3600) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Salute & Prevenzione")
                    .font(AlbaTypography.heroTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text("Profilo clinico, referti ematochimici, sonno e calendario visite.")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)

                hubCard(
                    title: "Profilo & Parametri Antropometrici",
                    subtitle: measurements.first.map { String(format: "Peso %.1f kg · Vita %.0f cm · Target %.1f kg", $0.weightKg, $0.waistCm, profiles.first?.targetWeightKg ?? 60) } ?? "Imposta misure e obiettivi",
                    icon: "person.crop.circle.fill",
                    badgeText: profiles.first?.sex.label ?? "Profilo",
                    badgeTone: .neutral
                ) { router.open(.profile) }

                hubCard(
                    title: "Esami Ematochimici & Vitali",
                    subtitle: "9 aree cliniche con range per \(sex.label), OCR PDF/Foto, pressione e SpO2",
                    icon: "heart.text.square.fill",
                    badgeText: outOfRangeCount == 0 ? "Tutto in equilibrio" : "\(outOfRangeCount) attenzioni",
                    badgeTone: outOfRangeCount == 0 ? .optimal : .warning
                ) { router.open(.labs) }

                hubCard(
                    title: "Sonno & Fase REM",
                    subtitle: sleepRecords.first.map { String(format: "Ultima notte: %.1fh · REM %.0f%% · Score %d", $0.totalHours, $0.remPercentage, $0.sleepScore) } ?? "Traccia ore, qualità e fase REM",
                    icon: "moon.stars.fill",
                    badgeText: sleepRecords.first.map { "\($0.sleepScore)/100" } ?? "Nuovo",
                    badgeTone: .optimal
                ) { router.open(.sleep) }

                hubCard(
                    title: "Calendario Medico",
                    subtitle: nextAppointment.map { "Prossimo: \($0.title) · \($0.scheduledAt.italianShortDate)" } ?? "Organizza visite, esami e promemoria",
                    icon: "calendar.badge.clock",
                    badgeText: "\(appointments.filter { !$0.isCompleted }.count) in agenda",
                    badgeTone: .neutral
                ) { router.open(.medicalCalendar) }

                MedicalDisclaimerBanner()
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
    }
}

// MARK: - Hub Corpo (Moduli C, D)

struct BodyHubView: View {
    @Environment(AppRouter.self) private var router
    @Query(sort: \DailyActivityRecord.date, order: .reverse) private var activities: [DailyActivityRecord]
    @Query(sort: \MealEntry.date, order: .reverse) private var meals: [MealEntry]
    @Query(sort: \WorkoutLog.date, order: .reverse) private var workouts: [WorkoutLog]

    private var todaySteps: Int {
        activities.first(where: { Calendar.current.isDateInToday($0.date) })?.steps ?? 0
    }

    private var todayCalories: Double {
        meals.filter { Calendar.current.isDateInToday($0.date) }.reduce(0) { $0 + $1.calories }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Corpo & Movimento")
                    .font(AlbaTypography.heroTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text("Passi quotidiani, diario alimentare smart e micro-workout da 6–8 minuti.")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)

                hubCard(
                    title: "Passi & Diario Alimentare Smart",
                    subtitle: "\(todaySteps) passi oggi · \(Int(todayCalories)) kcal registrate con foto AI o catalogo",
                    icon: "fork.knife.circle.fill",
                    badgeText: "Macro & Fibre",
                    badgeTone: .optimal
                ) { router.open(.nutritionActivity) }

                hubCard(
                    title: "Micro-Workout Guidati (6–8 min)",
                    subtitle: "\(workouts.count) sessioni completate · Yoga, Pilates, Mobilità e Tonificazione dolce",
                    icon: "figure.yoga",
                    badgeText: "Timer & Guide",
                    badgeTone: .neutral
                ) { router.open(.workouts) }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
    }
}

// MARK: - Hub Mente & Stile (Moduli E, F, I, J)

struct MindHubView: View {
    @Environment(AppRouter.self) private var router
    @Query(sort: \MeditationSessionLog.date, order: .reverse) private var meditations: [MeditationSessionLog]
    @Query(sort: \MoodJournalEntry.date, order: .reverse) private var moods: [MoodJournalEntry]
    @Query(sort: \CulturalArticle.publishedAt, order: .reverse) private var articles: [CulturalArticle]
    @Query(sort: \OutfitEntry.date, order: .reverse) private var outfits: [OutfitEntry]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Mente, Pelle & Stile")
                    .font(AlbaTypography.heroTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text("Meditazione audio, diario emotivo, skincare guidata, cultura e immagine personale.")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)

                hubCard(
                    title: "Meditazione & Diario Emotivo",
                    subtitle: "\(meditations.count) sessioni guidate · \(moods.count) pagine di riflessione con spunti empatici",
                    icon: "sparkles",
                    badgeText: moods.first?.moodTag.label ?? "Calma",
                    badgeTone: .optimal
                ) { router.open(.mindfulness) }

                hubCard(
                    title: "Skincare Routine Personalizzata",
                    subtitle: "Procedura AM/PM passo-passo calibrata su pelle, ambiente e prodotti reali",
                    icon: "drop.fill",
                    badgeText: "Mattina & Sera",
                    badgeTone: .neutral
                ) { router.open(.skincare) }

                hubCard(
                    title: "Apprendimento & Cultura",
                    subtitle: "\(articles.count) pillole editoriali (3–5 min) · \(articles.filter(\.isBookmarked).count) salvate nei preferiti",
                    icon: "book.closed.fill",
                    badgeText: "Feed & Pillole",
                    badgeTone: .neutral
                ) { router.open(.learning) }

                hubCard(
                    title: "Immagine Personale & Outfit",
                    subtitle: "\(outfits.count) look registrati · Abbinamenti per mood, stagione e contesto",
                    icon: "tshirt.fill",
                    badgeText: Season.current.label,
                    badgeTone: .neutral
                ) { router.open(.styleOutfit) }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
    }
}

// MARK: - Helper condiviso per Hub

@ViewBuilder
private func hubCard(
    title: String,
    subtitle: String,
    icon: String,
    badgeText: String,
    badgeTone: AlbaStatusBadge.Tone,
    action: @escaping () -> Void
) -> some View {
    Button {
        HapticService.shared.impact(.light)
        action()
    } label: {
        AlbaCard {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    .frame(width: 48, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AlbaTheme.accentPrimary.opacity(0.18))
                    )
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(title)
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Spacer()
                        AlbaStatusBadge(text: badgeText, tone: badgeTone)
                    }
                    Text(subtitle)
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
        }
    }
    .buttonStyle(AlbaPressableButtonStyle())
}
