import Charts
import SwiftData
import SwiftUI

struct SleepView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query(sort: \SleepRecord.date, order: .reverse) private var records: [SleepRecord]
    @Query(sort: \MoodJournalEntry.date, order: .reverse) private var moodEntries: [MoodJournalEntry]

    @State private var showAddSleep = false
    @State private var syncNote = ""

    private var latest: SleepRecord? { records.first }

    private var averageHours: Double {
        let slice = Array(records.prefix(7))
        guard !slice.isEmpty else { return 0 }
        return slice.reduce(0.0) { $0 + $1.totalHours } / Double(slice.count)
    }

    private var averageRemPct: Double {
        let slice = Array(records.prefix(7))
        guard !slice.isEmpty else { return 0 }
        return slice.reduce(0.0) { $0 + $1.remPercentage } / Double(slice.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                heroSleepCard
                remFocusCard
                stagesChartCard
                correlationCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Sonno & Fase REM")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddSleep = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
            }
        }
        .sheet(isPresented: $showAddSleep) {
            AddSleepSheet()
        }
    }

    private var heroSleepCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 16) {
                    AlbaProgressRing(
                        progress: Double(latest?.sleepScore ?? 0) / 100.0,
                        lineWidth: 10,
                        size: 82,
                        tint: AlbaTheme.accentPrimaryDeep,
                        valueText: latest.map { "\($0.sleepScore)" } ?? "—",
                        labelText: "score"
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        Text(latest.map { "Ultima notte · \($0.date.italianShortDate)" } ?? "Registra la tua notte")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                        Text(latest.map { String(format: "%.1f ore totali", $0.totalHours) } ?? "Nessun dato")
                            .font(AlbaTypography.title)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text(String(format: "Media 7 gg: %.1fh · REM media %.0f%%", averageHours, averageRemPct))
                            .font(AlbaTypography.micro)
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }

                HStack(spacing: 10) {
                    AlbaPrimaryButton(title: "Registra sonno", icon: "bed.double.fill") {
                        showAddSleep = true
                    }
                    AlbaSecondaryButton(title: "Apple Salute", icon: "heart.fill") {
                        syncHealthKitSleep()
                    }
                }
                if !syncNote.isEmpty {
                    Text(syncNote)
                        .font(AlbaTypography.micro)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
            }
        }
    }

    private var remFocusCard: some View {
        let remPct = latest?.remPercentage ?? 0
        let remOptimal = remPct >= 18 && remPct <= 27

        return AlbaCard(background: AlbaTheme.surfaceSecondary.opacity(0.68)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Focus Fase REM", systemImage: "brain.head.profile")
                        .font(AlbaTypography.cardTitle)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Spacer()
                    AlbaStatusBadge(
                        text: latest == nil ? "In attesa" : (remOptimal ? "Ottimale (20–25%)" : "Migliorabile"),
                        tone: latest == nil ? .neutral : (remOptimal ? .optimal : .warning)
                    )
                }
                Text("La fase REM consolida memoria emotiva, creatività e lucidità. Si concentra soprattutto nelle ultime due ore di sonno.")
                    .font(AlbaTypography.caption)
                    .foregroundStyle(AlbaTheme.textSecondary)
                if let latest {
                    HStack(spacing: 10) {
                        phasePill("REM", minutes: latest.remMinutes, pct: latest.remPercentage, tint: AlbaTheme.accentWarm)
                        phasePill("Profondo", minutes: latest.deepMinutes, pct: latest.deepPercentage, tint: AlbaTheme.accentPrimaryDeep)
                        phasePill("Leggero", minutes: latest.lightMinutes, pct: 100 - latest.remPercentage - latest.deepPercentage, tint: AlbaTheme.accentSecondary)
                    }
                }
            }
        }
    }

    private func phasePill(_ title: String, minutes: Int, pct: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.textSecondary)
            Text("\(minutes) min")
                .font(AlbaTypography.metricSmall)
                .foregroundStyle(tint)
            Text("\(Int(max(0, pct).rounded()))%")
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.textSecondary)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: AlbaRadius.sm).fill(AlbaTheme.surfaceElevated))
    }

    private var stagesChartCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Fasi degli ultimi 7 giorni (minuti)")
                    .font(AlbaTypography.cardTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                if records.isEmpty {
                    Text("Aggiungi i dati del sonno per vedere il grafico REM / Profondo / Leggero.")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                } else {
                    Chart(records.prefix(7).reversed()) { rec in
                        BarMark(x: .value("Giorno", rec.date.italianWeekdayShort), y: .value("REM", rec.remMinutes))
                            .foregroundStyle(AlbaTheme.accentWarm)
                        BarMark(x: .value("Giorno", rec.date.italianWeekdayShort), y: .value("Profondo", rec.deepMinutes))
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                        BarMark(x: .value("Giorno", rec.date.italianWeekdayShort), y: .value("Leggero", rec.lightMinutes))
                            .foregroundStyle(AlbaTheme.accentSecondary.opacity(0.65))
                    }
                    .frame(height: 170)
                }
            }
        }
    }

    private var correlationCard: some View {
        let wellRestedMood = moodEntries.filter { entry in
            records.contains { Calendar.current.isDate($0.date, inSameDayAs: entry.date) && $0.totalHours >= 7.2 }
        }
        let avgGoodMood = wellRestedMood.isEmpty
            ? nil
            : Double(wellRestedMood.reduce(0) { $0 + $1.moodLevel }) / Double(wellRestedMood.count)

        return AlbaCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Correlazione Sonno · Energia · Umore")
                    .font(AlbaTypography.cardTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)
                if let avgGoodMood {
                    Text(String(format: "Nei giorni con almeno 7,2 ore di sonno il tuo umore medio sale a %.1f/5.", avgGoodMood))
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textPrimary)
                } else {
                    Text("Continua a tracciare sonno e diario emotivo per scoprire come il riposo influenza la tua energia.")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                }
                Text("Rituale consigliato: luce naturale al risveglio, tisana Pukka Night Time e Magnesio Supremo Natural Point prima di coricarti.")
                    .font(AlbaTypography.micro)
                    .foregroundStyle(AlbaTheme.textSecondary)
            }
        }
    }

    private func syncHealthKitSleep() {
        Task {
            let ok = await HealthKitService.shared.requestAuthorization()
            guard ok else {
                await MainActor.run { syncNote = "Apple Salute non disponibile: usa la registrazione manuale." }
                return
            }
            if let hk = await HealthKitService.shared.fetchLastNightSleep() {
                await MainActor.run {
                    let record = SleepRecord(
                        date: hk.date,
                        bedTime: hk.bedTime,
                        wakeTime: hk.wakeTime,
                        totalMinutes: hk.totalMinutes,
                        remMinutes: hk.remMinutes,
                        deepMinutes: hk.deepMinutes,
                        lightMinutes: hk.lightMinutes,
                        awakeMinutes: hk.awakeMinutes,
                        perceivedQuality: 4,
                        morningEnergy: 4,
                        source: "healthkit"
                    )
                    modelContext.insert(record)
                    progressManager.awardSap(action: .sleepLogged, note: "Sonno sincronizzato da Apple Salute", in: modelContext)
                    syncNote = "Notte importata da Apple Salute."
                }
            } else {
                await MainActor.run { syncNote = "Nessun dato sonno trovato per l'ultima notte in Apple Salute." }
            }
        }
    }
}

private struct AddSleepSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @State private var bedTime = Calendar.current.date(byAdding: .hour, value: -8, to: Date()) ?? Date()
    @State private var wakeTime = Date()
    @State private var remPercent = 22.0
    @State private var deepPercent = 19.0
    @State private var perceivedQuality = 4
    @State private var morningEnergy = 4
    @State private var notes = ""

    private var totalMinutes: Int {
        let diff = Int(wakeTime.timeIntervalSince(bedTime) / 60.0)
        return max(60, min(840, diff))
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Andato a dormire", selection: $bedTime)
                DatePicker("Risveglio", selection: $wakeTime)
                Text("Durata totale: \(String(format: "%.1f", Double(totalMinutes) / 60.0)) ore")
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                Stepper("Quota fase REM: \(Int(remPercent))%", value: $remPercent, in: 5...40, step: 1)
                Stepper("Quota sonno profondo: \(Int(deepPercent))%", value: $deepPercent, in: 5...40, step: 1)
                Stepper("Qualità percepita: \(perceivedQuality)/5", value: $perceivedQuality, in: 1...5)
                Stepper("Energia al risveglio: \(morningEnergy)/5", value: $morningEnergy, in: 1...5)
                TextField("Note (es. risvegli notturni, sogni)", text: $notes)
            }
            .navigationTitle("Registra Sonno")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        let remMin = Int((Double(totalMinutes) * (remPercent / 100.0)).rounded())
                        let deepMin = Int((Double(totalMinutes) * (deepPercent / 100.0)).rounded())
                        let lightMin = max(30, totalMinutes - remMin - deepMin)
                        let rec = SleepRecord(
                            date: wakeTime.startOfDay,
                            bedTime: bedTime,
                            wakeTime: wakeTime,
                            totalMinutes: totalMinutes,
                            remMinutes: remMin,
                            deepMinutes: deepMin,
                            lightMinutes: lightMin,
                            awakeMinutes: 15,
                            perceivedQuality: perceivedQuality,
                            morningEnergy: morningEnergy,
                            source: "manual",
                            notes: notes
                        )
                        modelContext.insert(rec)
                        progressManager.awardSap(action: .sleepLogged, note: "Sonno registrato", in: modelContext)
                        dismiss()
                    }
                }
            }
        }
    }
}
