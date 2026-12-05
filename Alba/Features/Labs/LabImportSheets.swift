import PhotosUI
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct LabImportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]

    @State private var reportTitle = "Referto Ematochimico"
    @State private var laboratoryName = ""
    @State private var reportDate = Date()
    @State private var sourceType: LabSourceType = .manual
    @State private var rawExtractedText = ""
    @State private var parsedMarkers: [ParsedLabMarker] = []
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showPDFImporter = false
    @State private var isProcessing = false
    @State private var pendingAttachmentData: Data?
    @State private var pendingAttachmentExt = "pdf"

    // Inserimento manuale singolo parametro
    @State private var manualMarkerKey = LabReferenceCatalog.allMarkers.first?.key ?? "glicemia"
    @State private var manualValueText = ""

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    var body: some View {
        NavigationStack {
            Form {
                Section("Dettagli Referto") {
                    TextField("Titolo referto", text: $reportTitle)
                    TextField("Laboratorio / Centro medico", text: $laboratoryName)
                    DatePicker("Data prelievo", selection: $reportDate, displayedComponents: .date)
                }

                Section("Scansione automatica (Vision OCR / PDF)") {
                    Button {
                        showPDFImporter = true
                    } label: {
                        Label("Carica PDF referto", systemImage: "doc.fill")
                    }

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label("Scansiona foto del referto", systemImage: "camera.viewfinder")
                    }

                    Button {
                        runSampleOCR()
                    } label: {
                        Label("Simula scansione referto d'esempio", systemImage: "wand.and.stars")
                    }

                    if isProcessing {
                        HStack {
                            ProgressView()
                            Text("Analisi Vision OCR in corso...")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                }

                Section("Aggiungi parametro manualmente") {
                    Picker("Parametro", selection: $manualMarkerKey) {
                        ForEach(LabReferenceCatalog.allMarkers) { def in
                            Text("\(def.displayName) (\(def.unit))").tag(def.key)
                        }
                    }
                    HStack {
                        TextField("Valore numerico", text: $manualValueText)
                            .keyboardType(.decimalPad)
                        Button("Aggiungi") {
                            addManualMarker()
                        }
                        .disabled(manualValueText.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                if !parsedMarkers.isEmpty {
                    Section("Valori pronti per il salvataggio (\(parsedMarkers.count))") {
                        ForEach($parsedMarkers) { $marker in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(marker.displayName)
                                        .font(AlbaTypography.bodyMedium)
                                    Text(marker.category.shortTitle)
                                        .font(AlbaTypography.micro)
                                        .foregroundStyle(AlbaTheme.textSecondary)
                                }
                                Spacer()
                                TextField("Val", value: $marker.value, format: .number)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 72)
                                Text(marker.unit)
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                            }
                        }
                        .onDelete { offsets in
                            parsedMarkers.remove(atOffsets: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Nuovo Referto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        saveReport()
                        dismiss()
                    }
                    .disabled(parsedMarkers.isEmpty)
                }
            }
            .fileImporter(isPresented: $showPDFImporter, allowedContentTypes: [.pdf]) { result in
                guard case .success(let url) = result else { return }
                handlePDFSelection(url: url)
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                handlePhotoSelection(item: newItem)
            }
        }
    }

    private func addManualMarker() {
        let normalized = manualValueText.replacingOccurrences(of: ",", with: ".")
        guard let val = Double(normalized),
              let def = LabReferenceCatalog.marker(forKey: manualMarkerKey) else { return }
        parsedMarkers.removeAll { $0.markerKey == def.key }
        parsedMarkers.append(
            ParsedLabMarker(
                markerKey: def.key,
                displayName: def.displayName,
                category: def.category,
                value: val,
                unit: def.unit,
                confidenceNote: "Inserito manualmente"
            )
        )
        manualValueText = ""
    }

    private func handlePDFSelection(url: URL) {
        isProcessing = true
        sourceType = .pdf
        Task {
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            let data = (try? Data(contentsOf: url)) ?? Data()
            pendingAttachmentData = data
            pendingAttachmentExt = "pdf"
            let text = await VisionOCRService.extractText(fromPDFData: data)
            let service = AIServiceFactory.current(provider: profile.aiProvider)
            let extracted = await service.extractLabValues(fromText: text)
            await MainActor.run {
                rawExtractedText = text
                parsedMarkers = extracted
                isProcessing = false
            }
        }
    }

    private func handlePhotoSelection(item: PhotosPickerItem) {
        isProcessing = true
        sourceType = .photoScan
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let img = UIImage(data: data) {
                pendingAttachmentData = img.jpegData(compressionQuality: 0.8)
                pendingAttachmentExt = "jpg"
                let text = (try? await VisionOCRService.extractText(from: img)) ?? ""
                let service = AIServiceFactory.current(provider: profile.aiProvider)
                let extracted = await service.extractLabValues(fromText: text)
                await MainActor.run {
                    rawExtractedText = text
                    parsedMarkers = extracted
                    isProcessing = false
                }
            } else {
                await MainActor.run { isProcessing = false }
            }
        }
    }

    private func runSampleOCR() {
        sourceType = .photoScan
        let sample = """
        Colesterolo totale 184 mg/dL
        Colesterolo HDL 56 mg/dL
        Colesterolo LDL 118 mg/dL
        Trigliceridi 92 mg/dL
        Glicemia 88 mg/dL
        Emoglobina glicata 5,2 %
        TSH 1,85 mUI/L
        Vitamina D 26 ng/mL
        Ferritina 42 ng/mL
        Creatinina 0,84 mg/dL
        """
        rawExtractedText = sample
        parsedMarkers = LabReportParser.parse(rawText: sample)
    }

    private func saveReport() {
        var relPath: String? = nil
        if let pendingAttachmentData, !pendingAttachmentData.isEmpty {
            relPath = try? SecureFileStore.saveData(
                pendingAttachmentData,
                subfolder: .labReports,
                fileName: "referto_\(UUID().uuidString).\(pendingAttachmentExt)"
            )
        }

        let report = LabReport(
            title: reportTitle.isEmpty ? "Referto" : reportTitle,
            date: reportDate,
            sourceType: sourceType,
            laboratoryName: laboratoryName,
            attachmentRelativePath: relPath,
            extractedRawText: rawExtractedText
        )
        modelContext.insert(report)

        for marker in parsedMarkers {
            let result = LabResult(
                markerKey: marker.markerKey,
                displayName: marker.displayName,
                category: marker.category,
                value: marker.value,
                unit: marker.unit,
                recordedAt: reportDate,
                report: report
            )
            modelContext.insert(result)
        }

        progressManager.awardSap(action: .labRecorded, points: 30, note: "Referto salvato (\(parsedMarkers.count) valori)", in: modelContext)
    }
}
