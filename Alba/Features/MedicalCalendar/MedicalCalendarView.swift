import PhotosUI
import SwiftData
import SwiftUI

struct MedicalCalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MedicalAppointment.scheduledAt, order: .forward) private var appointments: [MedicalAppointment]

    @State private var selectedMonth = Date()
    @State private var showAddSheet = false

    private var upcomingAppointments: [MedicalAppointment] {
        appointments.filter { !$0.isCompleted }
    }

    private var completedAppointments: [MedicalAppointment] {
        appointments.filter(\.isCompleted).reversed()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                monthCalendarCard
                AlbaPrimaryButton(title: "Aggiungi visita, esame o terapia", icon: "calendar.badge.plus") {
                    showAddSheet = true
                }

                VStack(alignment: .leading, spacing: 12) {
                    AlbaSectionHeader(title: "Prossimi appuntamenti", subtitle: "\(upcomingAppointments.count) in agenda")
                    if upcomingAppointments.isEmpty {
                        AlbaEmptyStateView(
                            icon: "calendar",
                            title: "Agenda medica libera",
                            message: "Aggiungi visite specialistiche, prelievi o terapie periodiche con promemoria locali e note di preparazione."
                        )
                    } else {
                        ForEach(upcomingAppointments) { item in
                            appointmentCard(item)
                        }
                    }
                }

                if !completedAppointments.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        AlbaSectionHeader(title: "Storico completati", subtitle: "\(completedAppointments.count)")
                        ForEach(completedAppointments) { item in
                            appointmentCard(item)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Calendario Medico")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddSheet) {
            AddAppointmentSheet()
        }
    }

    private var monthCalendarCard: some View {
        let cal = Calendar.current
        let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: selectedMonth)) ?? selectedMonth
        let daysInMonth = cal.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        let firstWeekday = (cal.component(.weekday, from: monthStart) + 5) % 7 // 0 = Lun
        let appointmentDays = Set(
            appointments
                .filter { cal.isDate($0.scheduledAt, equalTo: monthStart, toGranularity: .month) }
                .map { cal.component(.day, from: $0.scheduledAt) }
        )

        return AlbaCard {
            VStack(spacing: 12) {
                HStack {
                    Button {
                        selectedMonth = cal.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(AlbaTheme.textPrimary)
                    }
                    Spacer()
                    Text(selectedMonth.italianMonthYear)
                        .font(AlbaTypography.cardTitle)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Spacer()
                    Button {
                        selectedMonth = cal.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                    } label: {
                        Image(systemName: "chevron.right")
                            .foregroundStyle(AlbaTheme.textPrimary)
                    }
                }

                let headers = ["L", "M", "M", "G", "V", "S", "D"]
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    ForEach(headers.indices, id: \.self) { i in
                        Text(headers[i])
                            .font(AlbaTypography.micro.weight(.semibold))
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                    ForEach(0..<firstWeekday, id: \.self) { _ in
                        Text("")
                    }
                    ForEach(1...daysInMonth, id: \.self) { day in
                        let hasApp = appointmentDays.contains(day)
                        let isToday = cal.isDateInToday(cal.date(byAdding: .day, value: day - 1, to: monthStart) ?? Date())
                        VStack(spacing: 2) {
                            Text("\(day)")
                                .font(AlbaTypography.caption.weight(isToday ? .bold : .regular))
                                .foregroundStyle(isToday ? Color.white : AlbaTheme.textPrimary)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(isToday ? AlbaTheme.accentPrimaryDeep : Color.clear))
                            Circle()
                                .fill(hasApp ? AlbaTheme.accentWarm : Color.clear)
                                .frame(width: 5, height: 5)
                        }
                    }
                }
            }
        }
    }

    private func appointmentCard(_ item: MedicalAppointment) -> some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    Image(systemName: item.category.icon)
                        .font(.system(size: 18))
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                        .padding(8)
                        .background(Circle().fill(AlbaTheme.accentPrimary.opacity(0.16)))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.title)
                            .font(AlbaTypography.cardTitle)
                            .foregroundStyle(AlbaTheme.textPrimary)
                            .strikethrough(item.isCompleted)
                        Text(item.scheduledAt.italianDateTime)
                            .font(AlbaTypography.caption.weight(.semibold))
                            .foregroundStyle(AlbaTheme.accentWarm)
                        if !item.specialistName.isEmpty || !item.location.isEmpty {
                            Text([item.specialistName, item.location].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(AlbaTypography.micro)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                    Spacer()
                    Button {
                        item.isCompleted.toggle()
                        if item.isCompleted {
                            NotificationService.cancelAppointmentReminder(identifier: item.notificationIdentifier)
                        }
                        try? modelContext.save()
                        HapticService.shared.impact(.light)
                    } label: {
                        Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundStyle(item.isCompleted ? AlbaTheme.accentPrimaryDeep : AlbaTheme.textTertiary)
                    }
                    .buttonStyle(.plain)
                }

                if !item.preparationNotes.isEmpty {
                    Text("Preparazione: \(item.preparationNotes)")
                        .font(AlbaTypography.caption)
                        .foregroundStyle(AlbaTheme.textSecondary)
                        .padding(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 10).fill(AlbaTheme.surfaceSecondary.opacity(0.6)))
                }

                if let image = SecureFileStore.loadImage(forRelativePath: item.attachmentRelativePath) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}

private struct AddAppointmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var title = ""
    @State private var specialistName = ""
    @State private var location = ""
    @State private var scheduledAt = Date().addingDays(3)
    @State private var category: AppointmentCategory = .visitaSpecialistica
    @State private var preparationNotes = ""
    @State private var reminderMinutes = 1440
    @State private var photoItem: PhotosPickerItem?
    @State private var attachedImage: UIImage?

    var body: some View {
        NavigationStack {
            Form {
                Section("Appuntamento") {
                    TextField("Titolo (es. Visita cardiologica)", text: $title)
                    Picker("Categoria", selection: $category) {
                        ForEach(AppointmentCategory.allCases) { c in
                            Text(c.label).tag(c)
                        }
                    }
                    DatePicker("Data e ora", selection: $scheduledAt)
                    TextField("Medico / Specialista", text: $specialistName)
                    TextField("Luogo / Studio", text: $location)
                }

                Section("Preparazione & Promemoria") {
                    TextField("Es. Presentarsi a digiuno da 8 ore", text: $preparationNotes)
                    Picker("Notifica locale", selection: $reminderMinutes) {
                        Text("24 ore prima").tag(1440)
                        Text("2 ore prima").tag(120)
                        Text("30 minuti prima").tag(30)
                        Text("Nessun promemoria").tag(-1)
                    }
                }

                Section("Allegato (impegnativa / promemoria)") {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Allega foto documento", systemImage: "paperclip")
                    }
                    if let attachedImage {
                        Image(uiImage: attachedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 120)
                    }
                }
            }
            .navigationTitle("Nuovo Appuntamento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        save()
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run { attachedImage = img }
                    }
                }
            }
        }
    }

    private func save() {
        var relPath: String? = nil
        if let attachedImage {
            relPath = try? SecureFileStore.saveJPEG(attachedImage, subfolder: .appointments, prefix: "visit")
        }
        let app = MedicalAppointment(
            title: title,
            specialistName: specialistName,
            location: location,
            scheduledAt: scheduledAt,
            category: category,
            preparationNotes: preparationNotes,
            attachmentRelativePath: relPath,
            reminderMinutesBefore: reminderMinutes
        )
        modelContext.insert(app)
        try? modelContext.save()

        if reminderMinutes >= 0 {
            let identifier = app.notificationIdentifier
            let appTitle = app.title
            let when = app.scheduledAt
            let mins = app.reminderMinutesBefore
            let prep = app.preparationNotes
            Task {
                _ = await NotificationService.requestAuthorization()
                await NotificationService.scheduleAppointmentReminder(
                    identifier: identifier,
                    title: appTitle,
                    scheduledAt: when,
                    minutesBefore: mins,
                    preparationNotes: prep
                )
            }
        }
    }
}
