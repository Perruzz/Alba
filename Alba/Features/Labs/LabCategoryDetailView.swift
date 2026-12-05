import Charts
import SwiftData
import SwiftUI

struct LabCategoryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]
    @Query(sort: \LabResult.recordedAt, order: .forward) private var allResults: [LabResult]

    let category: LabCategory
    @State private var editingMarker: LabMarkerDefinition? = nil
    @State private var inputValueText = ""

    private var sex: BiologicalSex { profiles.first?.sex ?? .donna }
    private var markers: [LabMarkerDefinition] { LabReferenceCatalog.markers(in: category) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                AlbaCard(background: AlbaTheme.surfaceSecondary.opacity(0.6)) {
                    HStack(spacing: 12) {
                        Image(systemName: category.icon)
                            .font(.system(size: 24))
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(category.title)
                                .font(AlbaTypography.sectionTitle)
                                .foregroundStyle(AlbaTheme.textPrimary)
                            Text("Valori di riferimento differenziati per profilo \(sex.label)")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                }

                ForEach(markers) { def in
                    let history = allResults.filter { $0.markerKey == def.key }
                    markerCard(def: def, history: history)
                }

                MedicalDisclaimerBanner()
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle(category.shortTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editingMarker) { def in
            NavigationStack {
                Form {
                    Section(def.displayName) {
                        TextField("Valore (\(def.unit))", text: $inputValueText)
                            .keyboardType(.decimalPad)
                        let r = def.range(for: sex)
                        Text("Range \(sex.label): \(formatNumber(r.min)) – \(formatNumber(r.max)) \(def.unit)")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                }
                .navigationTitle("Aggiorna valore")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Annulla") { editingMarker = nil } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Salva") {
                            let normalized = inputValueText.replacingOccurrences(of: ",", with: ".")
                            if let val = Double(normalized) {
                                let res = LabResult(
                                    markerKey: def.key,
                                    displayName: def.displayName,
                                    category: def.category,
                                    value: val,
                                    unit: def.unit
                                )
                                modelContext.insert(res)
                                progressManager.awardSap(action: .labRecorded, points: 15, note: "\(def.displayName) aggiornato", in: modelContext)
                            }
                            editingMarker = nil
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func markerCard(def: LabMarkerDefinition, history: [LabResult]) -> some View {
        let range = def.range(for: sex)
        let latest = history.last

        AlbaCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(def.displayName)
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text("Range \(sex.label): \(formatNumber(range.min)) – \(formatNumber(range.max)) \(def.unit)")
                            .font(AlbaTypography.micro)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                    Spacer()
                    if let latest {
                        let status = LabReferenceCatalog.evaluate(markerKey: def.key, value: latest.value, sex: sex)
                        AlbaStatusBadge(text: status.label, tone: badgeTone(for: status))
                    } else {
                        AlbaStatusBadge(text: "Assente", tone: .neutral)
                    }
                }

                if let latest {
                    HStack(alignment: .firstTextBaseline) {
                        Text(formatNumber(latest.value))
                            .font(AlbaTypography.metric)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        Text(def.unit)
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                        Spacer()
                        Button("Aggiorna") {
                            inputValueText = formatNumber(latest.value)
                            editingMarker = def
                        }
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }

                    if history.count >= 2 {
                        Chart(history) { point in
                            LineMark(x: .value("Data", point.recordedAt), y: .value("Valore", point.value))
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            PointMark(x: .value("Data", point.recordedAt), y: .value("Valore", point.value))
                                .foregroundStyle(AlbaTheme.accentWarm)
                        }
                        .frame(height: 95)
                    }

                    let status = LabReferenceCatalog.evaluate(markerKey: def.key, value: latest.value, sex: sex)
                    if status.isOutOfRange {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Suggerimento pratico")
                                .font(AlbaTypography.caption.weight(.semibold))
                                .foregroundStyle(AlbaTheme.accentWarm)
                            Text(LabReferenceCatalog.advice(for: def.key, status: status))
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textPrimary)
                            Text("Esempi concreti: " + def.exampleProducts.joined(separator: " · "))
                                .font(AlbaTypography.micro)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: AlbaRadius.sm, style: .continuous)
                                .fill(AlbaTheme.statusWarningBg.opacity(0.65))
                        )
                    }
                } else {
                    HStack {
                        Text(def.summary)
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                        Spacer()
                        Button("Inserisci") {
                            inputValueText = ""
                            editingMarker = def
                        }
                        .font(AlbaTypography.caption.weight(.semibold))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }
            }
        }
    }

    private func badgeTone(for status: LabValueStatus) -> AlbaStatusBadge.Tone {
        switch status {
        case .optimal: return .optimal
        case .borderlineLow, .borderlineHigh: return .warning
        case .low, .high: return .alert
        }
    }

    private func formatNumber(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(format: "%.2f", value)
    }
}
