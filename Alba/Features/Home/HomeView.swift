import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(WellnessProgressManager.self) private var progressManager
    @Environment(AppRouter.self) private var router

    @Query private var profiles: [UserProfile]
    @Query(sort: \SapEvent.date, order: .reverse) private var sapEvents: [SapEvent]
    @Query(sort: \DailyActivityRecord.date, order: .reverse) private var activities: [DailyActivityRecord]
    @Query(sort: \MealEntry.date, order: .reverse) private var meals: [MealEntry]
    @Query(sort: \SleepRecord.date, order: .reverse) private var sleepRecords: [SleepRecord]
    @Query(sort: \MoodJournalEntry.date, order: .reverse) private var moodEntries: [MoodJournalEntry]
    @Query(sort: \BodyMeasurement.date, order: .reverse) private var measurements: [BodyMeasurement]

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    private var treeSnapshot: WellnessTreeSnapshot {
        WellnessTreeEngine.evaluate(events: sapEvents.map { ($0.date, $0.points) })
    }

    private var todaySteps: Int {
        let today = Date().startOfDay
        return activities.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) })?.steps ?? 0
    }

    private var todayCalories: Double {
        let today = Date().startOfDay
        return meals.filter { Calendar.current.isDate($0.date, inSameDayAs: today) }.reduce(0) { $0 + $1.calories }
    }

    private var latestSleep: SleepRecord? { sleepRecords.first }
    private var latestMood: MoodJournalEntry? { moodEntries.first }

    private var calorieTarget: Double {
        let w = measurements.first?.weightKg ?? 65
        return HealthCalculator.dailyNutritionTargets(
            sex: profile.sex,
            weightKg: w,
            heightCm: profile.heightCm,
            ageYears: profile.ageYears,
            activityLevel: profile.activityLevel,
            goal: profile.goal
        ).targetCalories
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                treeHeroCard
                dailyPulseGrid
                modularHubSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("\(Date().italianGreeting), \(profile.name)")
                    .font(AlbaTypography.title)
                    .foregroundStyle(AlbaTheme.textPrimary)
                Text(Date().italianMediumDate)
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)
            }
            Spacer()
            Button {
                router.open(.settings)
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(AlbaTheme.textPrimary)
                    .padding(11)
                    .background(Circle().fill(AlbaTheme.surfaceElevated))
                    .overlay(Circle().strokeBorder(AlbaTheme.divider, lineWidth: 1))
            }
            .accessibilityLabel("Impostazioni")
        }
    }

    private var treeHeroCard: some View {
        AlbaCard(padding: 16) {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text("L'Albero del Benessere")
                                .font(AlbaTypography.caption.weight(.semibold))
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            if treeSnapshot.isInAutumnalRest {
                                AlbaStatusBadge(text: "Riposo autunnale", tone: .warning, icon: "wind")
                            }
                        }
                        Text(treeSnapshot.stage.title)
                            .font(AlbaTypography.title)
                            .foregroundStyle(AlbaTheme.textPrimary)
                    }
                    Spacer()
                    Button {
                        router.open(.immersiveTree)
                    } label: {
                        Label("Esplora", systemImage: "arrow.up.left.and.arrow.down.right")
                            .font(AlbaTypography.micro.weight(.semibold))
                            .foregroundStyle(AlbaTheme.textPrimary)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(AlbaTheme.surfaceSecondary))
                    }
                }

                WellnessTreeCanvas(
                    stage: treeSnapshot.stage,
                    isInAutumnalRest: treeSnapshot.isInAutumnalRest,
                    burstToken: progressManager.treeBurstToken,
                    onTapTree: {
                        router.open(.immersiveTree)
                    }
                )
                .frame(height: 210)
                .clipShape(RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous))

                Text(treeSnapshot.isInAutumnalRest
                     ? "Il tuo albero riposa dolcemente in attesa del prossimo gesto. Anche 3 minuti di respiro lo risvegliano."
                     : treeSnapshot.stage.subtitle)
                    .font(AlbaTypography.quote)
                    .foregroundStyle(AlbaTheme.textSecondary)
                    .multilineTextAlignment(.center)

                VStack(spacing: 6) {
                    HStack {
                        Text("Linfa oggi: \(treeSnapshot.todaySap) / \(treeSnapshot.dailySoftGoal)")
                            .font(AlbaTypography.caption.weight(.medium))
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Spacer()
                        if let next = treeSnapshot.stage.nextStage {
                            Text("-\(treeSnapshot.sapNeededForNextStage) a \(next.title)")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        } else {
                            Text("Stadio massimo (\(treeSnapshot.totalSap) linfa)")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                        }
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(AlbaTheme.surfaceSecondary)
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [AlbaTheme.accentPrimary, AlbaTheme.accentWarm],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(8, geo.size.width * treeSnapshot.progressToNextStage))
                                .animation(AlbaMotion.gentle, value: treeSnapshot.progressToNextStage)
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
    }

    private var dailyPulseGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            AlbaSectionHeader(title: "Il tuo oggi", subtitle: "Sintesi morbida della giornata")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                Button { router.open(.nutritionActivity) } label: {
                    pulseTile(
                        icon: "figure.walk",
                        tint: AlbaTheme.accentPrimaryDeep,
                        title: "Passi",
                        value: "\(todaySteps)",
                        detail: "su \(profile.dailyStepsGoal)"
                    )
                }
                .buttonStyle(.plain)

                Button { router.open(.nutritionActivity) } label: {
                    pulseTile(
                        icon: "fork.knife",
                        tint: AlbaTheme.accentWarm,
                        title: "Energia",
                        value: "\(Int(todayCalories))",
                        detail: "su \(Int(calorieTarget)) kcal"
                    )
                }
                .buttonStyle(.plain)

                Button { router.open(.sleep) } label: {
                    pulseTile(
                        icon: "moon.stars.fill",
                        tint: AlbaTheme.accentSecondary,
                        title: "Sonno & REM",
                        value: latestSleep.map { String(format: "%.1fh", $0.totalHours) } ?? "—",
                        detail: latestSleep.map { "REM \(Int($0.remPercentage.rounded()))%" } ?? "Da registrare"
                    )
                }
                .buttonStyle(.plain)

                Button { router.open(.mindfulness) } label: {
                    pulseTile(
                        icon: "heart.fill",
                        tint: AlbaTheme.accentPrimary,
                        title: "Stato d'animo",
                        value: latestMood?.moodTag.emoji ?? "🍂",
                        detail: latestMood?.moodTag.label ?? "Annota oggi"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func pulseTile(icon: String, tint: Color, title: String, value: String, detail: String) -> some View {
        AlbaCard(padding: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tint)
                        .padding(7)
                        .background(Circle().fill(tint.opacity(0.14)))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AlbaTheme.textTertiary)
                }
                Text(value)
                    .font(AlbaTypography.metric)
                    .foregroundStyle(AlbaTheme.textPrimary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Text(detail)
                        .font(AlbaTypography.micro)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
        }
    }

    private var modularHubSection: some View {
        let items: [(String, String, String, Color, AppRoute)] = [
            ("Profilo & Corpo", "Misure, target, BMI/TDEE", "person.crop.circle.fill", AlbaTheme.accentSecondary, .profile),
            ("Esami & Vitali", "9 aree cliniche, OCR, pressione", "heart.text.square.fill", AlbaTheme.accentWarm, .labs),
            ("Passi & Dieta", "Foto piatti AI e macro", "fork.knife.circle.fill", AlbaTheme.accentPrimaryDeep, .nutritionActivity),
            ("Micro-Workout", "Schede guidate 6–8 min", "figure.yoga", AlbaTheme.accentPrimary, .workouts),
            ("Mente & Diario", "Meditazione audio e pensieri", "sparkles", AlbaTheme.accentSecondary, .mindfulness),
            ("Skincare", "Routine AM/PM e prodotti", "drop.fill", AlbaTheme.accentWarm, .skincare),
            ("Sonno & REM", "Qualità notturna e trend", "bed.double.fill", AlbaTheme.accentPrimaryDeep, .sleep),
            ("Calendario Medico", "Visite, note e promemoria", "calendar.badge.clock", AlbaTheme.accentSecondary, .medicalCalendar),
            ("Cultura & Letture", "Pillole 3–5 min e RSS", "book.closed.fill", AlbaTheme.accentPrimary, .learning),
            ("Stile & Outfit", "Diario look e umore", "tshirt.fill", AlbaTheme.accentWarm, .styleOutfit),
            ("Protocollo PDF", "Report settimanale domenica", "doc.richtext.fill", AlbaTheme.accentPrimaryDeep, .weeklyReport)
        ]

        return VStack(alignment: .leading, spacing: 12) {
            AlbaSectionHeader(title: "Le tue stanze di benessere", subtitle: "Accesso rapido a tutti i moduli")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(items, id: \.0) { title, subtitle, icon, tint, route in
                    Button {
                        router.open(route)
                    } label: {
                        AlbaCard(padding: 13) {
                            HStack(spacing: 10) {
                                Image(systemName: icon)
                                    .font(.system(size: 18))
                                    .foregroundStyle(tint)
                                    .frame(width: 34, height: 34)
                                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(tint.opacity(0.14)))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(title)
                                        .font(AlbaTypography.caption.weight(.semibold))
                                        .foregroundStyle(AlbaTheme.textPrimary)
                                        .lineLimit(1)
                                    Text(subtitle)
                                        .font(AlbaTypography.micro)
                                        .foregroundStyle(AlbaTheme.textSecondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
