import Charts
import SwiftData
import SwiftUI

struct HealthLabsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]
    @Query(sort: \LabReport.date, order: .reverse) private var reports: [LabReport]
    @Query(sort: \LabResult.recordedAt, order: .reverse) private var results: [LabResult]
    @Query(sort: \VitalSignEntry.recordedAt, order: .reverse) private var vitals: [VitalSignEntry]

    enum SubTab: String, CaseIterable, Identifiable {
        case areas = "9 Aree"
        case archive = "Referti"
        case vitals = "Vitali"
        var id: String { rawValue }
    }

    @State private var selectedSubTab: SubTab = .areas
    @State private var showImportSheet = false
    @State private var showAddVitals = false
    @State private var selectedCategory: LabCategory? = nil

    private var sex: BiologicalSex { profiles.first?.sex ?? .donna }

    private var latestByKey: [String: LabResult] {
        var dict: [String: LabResult] = [:]
        for item in results where dict[item.markerKey] == nil {
            dict[item.markerKey] = item
        }
        return dict
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AlbaSegmentedControl(options: SubTab.allCases, selection: $selectedSubTab) { $0.rawValue }

                switch selectedSubTab {
                case .areas:
                    nineAreasView
                case .archive:
                    reportsArchiveView
                case .vitals:
                    vitalsView
                }

                MedicalDisclaimerBanner()
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Esami & Vitali")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showImportSheet = true
                    } label: {
                        Label("Inserisci / Scansiona Referto", systemImage: "doc.text.viewfinder")
                    }
                    Button {
                        showAddVitals = true
                    } label: {
                        Label("Registra Pressione, SpO2 e FC", systemImage: "waveform.path.ecg")
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
            }
        }
        .sheet(isPresented: $showImportSheet) {
            LabImportSheet()
        }
        .sheet(isPresented: $showAddVitals) {
            AddVitalSignSheet()
        }
        .navigationDestination(item: $selectedCategory) { category in
            LabCategoryDetailView(category: category)
        }
    }

    // MARK: - Tab 1: 9 Aree Cliniche

    private var nineAreasView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Range attivi per profilo \(sex.label)")
                    .font(AlbaTypography.caption.weight(.semibold))
                    .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                Spacer()
                Button("Importa PDF / Foto") {
                    showImportSheet = true
                }
                .font(AlbaTypography.caption.weight(.semibold))
                .foregroundStyle(AlbaTheme.accentWarm)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(LabCategory.allCases) { category in
                    let markers = LabReferenceCatalog.markers(in: category)
                    let recorded = markers.compactMap { latestByKey[$0.key] }
                    let outCount = recorded.filter {
                        LabReferenceCatalog.evaluate(markerKey: $0.markerKey, value: $0.value, sex: sex).isOutOfRange
                    }.count

                    let tone: AlbaStatusBadge.Tone = recorded.isEmpty ? .neutral : (outCount == 0 ? .optimal : .warning)
                    let badgeText = recorded.isEmpty ? "Da compilare" : (outCount == 0 ? "Ottimale" : "\(outCount) attenz.")

                    Button {
                        selectedCategory = category
                    } label: {
                        AlbaCard(padding: 13) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: category.icon)
                                        .font(.system(size: 18))
                                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                    Spacer()
                                    AlbaStatusBadge(text: badgeText, tone: tone)
                                }
                                Text(category.title)
                                    .font(AlbaTypography.cardTitle)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Text("\(recorded.count)/\(markers.count) valori registrati")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                            .frame(minHeight: 112, alignment: .topLeading)
                        }
                    }
                    .buttonStyle(AlbaPressableButtonStyle())
                }
            }
        }
    }

    // MARK: - Tab 2: Archivio Referti

    private var reportsArchiveView: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlbaPrimaryButton(title: "Carica PDF, Foto o Inserisci Manualmente", icon: "doc.badge.plus") {
                showImportSheet = true
            }

            if reports.isEmpty {
                AlbaEmptyStateView(
                    icon: "folder.fill",
                    title: "Archivio referti vuoto",
                    message: "Carica un referto PDF, scatta una foto o inserisci i valori manualmente: restano cifrati sul dispositivo.",
                    buttonTitle: "Aggiungi primo referto"
                ) {
                    showImportSheet = true
                }
            } else {
                ForEach(reports) { report in
                    AlbaCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(report.title)
                                    .font(AlbaTypography.cardTitle)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                Spacer()
                                AlbaStatusBadge(text: report.sourceType.label, tone: .neutral)
                            }
                            Text("\(report.date.italianMediumDate)\(report.laboratoryName.isEmpty ? "" : " · \(report.laboratoryName)")")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                            let outCount = report.results.filter {
                                LabReferenceCatalog.evaluate(markerKey: $0.markerKey, value: $0.value, sex: sex).isOutOfRange
                            }.count
                            HStack {
                                Text("\(report.results.count) parametri analizzati")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                                Spacer()
                                AlbaStatusBadge(
                                    text: outCount == 0 ? "Tutti nella norma" : "\(outCount) fuori soglia",
                                    tone: outCount == 0 ? .optimal : .warning
                                )
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Tab 3: Parametri Vitali

    private var vitalsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            AlbaPrimaryButton(title: "Registra Pressione, SpO2 e Battito", icon: "heart.circle.fill") {
                showAddVitals = true
            }

            if let latest = vitals.first {
                let bpStatus = HealthCalculator.bloodPressureStatus(systolic: latest.systolicMmHg, diastolic: latest.diastolicMmHg)
                let spo2Status = HealthCalculator.spo2Status(latest.spo2Percent)

                AlbaCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Ultima rilevazione · \(latest.recordedAt.italianDateTime)")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                            Spacer()
                            AlbaStatusBadge(
                                text: bpStatus == .optimal && spo2Status == .optimal ? "Stabili" : "Attenzione",
                                tone: bpStatus == .optimal && spo2Status == .optimal ? .optimal : .warning
                            )
                        }
                        HStack(spacing: 12) {
                            vitalPill(title: "Pressione", value: "\(latest.systolicMmHg)/\(latest.diastolicMmHg)", unit: "mmHg")
                            vitalPill(title: "SpO2", value: "\(Int(latest.spo2Percent.rounded()))%", unit: "Saturazione")
                            vitalPill(title: "Frequenza", value: "\(latest.heartRateBPM)", unit: "bpm")
                        }
                    }
                }
            }

            if vitals.count >= 2 {
                AlbaCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Trend Pressione & Frequenza")
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Chart(vitals.reversed()) { v in
                            LineMark(x: .value("Data", v.recordedAt), y: .value("Sistolica", v.systolicMmHg))
                                .foregroundStyle(AlbaTheme.accentWarm)
                                .interpolationMethod(.catmullRom)
                            LineMark(x: .value("Data", v.recordedAt), y: .value("Diastolica", v.diastolicMmHg))
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                .interpolationMethod(.catmullRom)
                        }
                        .frame(height: 170)
                    }
                }
            }

            if vitals.isEmpty {
                AlbaEmptyStateView(
                    icon: "waveform.path.ecg",
                    title: "Nessun parametro vitale",
                    message: "Registra pressione arteriosa, saturazione SpO2 e battito cardiaco per seguire l'andamento nel tempo."
                )
            }
        }
    }

    private func vitalPill(title: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.textSecondary)
            Text(value)
                .font(AlbaTypography.metric)
                .foregroundStyle(AlbaTheme.textPrimary)
            Text(unit)
                .font(AlbaTypography.micro)
                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                .fill(AlbaTheme.surfaceSecondary.opacity(0.6))
        )
    }
}

private struct AddVitalSignSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @State private var systolic = 118
    @State private var diastolic = 76
    @State private var spo2 = 98.0
    @State private var heartRate = 66
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Stepper("Sistolica (Max): \(systolic) mmHg", value: $systolic, in: 70...220)
                Stepper("Diastolica (Min): \(diastolic) mmHg", value: $diastolic, in: 40...130)
                Stepper("Saturazione SpO2: \(Int(spo2))%", value: $spo2, in: 85...100, step: 1)
                Stepper("Frequenza cardiaca: \(heartRate) bpm", value: $heartRate, in: 35...180)
                TextField("Note (es. dopo 5 min di riposo)", text: $notes)
            }
            .navigationTitle("Parametri Vitali")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        let entry = VitalSignEntry(
                            systolicMmHg: systolic,
                            diastolicMmHg: diastolic,
                            spo2Percent: spo2,
                            heartRateBPM: heartRate,
                            notes: notes
                        )
                        modelContext.insert(entry)
                        progressManager.awardSap(action: .labRecorded, points: 15, note: "Parametri vitali registrati", in: modelContext)
                        dismiss()
                    }
                }
            }
        }
    }
}
