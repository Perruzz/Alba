import Foundation

// MARK: - Profilo & Preferenze

enum BiologicalSex: String, Codable, CaseIterable, Identifiable, Sendable {
    case uomo
    case donna

    var id: String { rawValue }

    var label: String {
        switch self {
        case .uomo: return "Uomo"
        case .donna: return "Donna"
        }
    }

    var icon: String {
        switch self {
        case .uomo: return "figure.stand"
        case .donna: return "figure.stand.dress"
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case sedentario
    case leggero
    case moderato
    case attivo
    case moltoAttivo

    var id: String { rawValue }

    var label: String {
        switch self {
        case .sedentario: return "Sedentario"
        case .leggero: return "Leggermente attivo"
        case .moderato: return "Moderatamente attivo"
        case .attivo: return "Molto attivo"
        case .moltoAttivo: return "Atletico"
        }
    }

    var description: String {
        switch self {
        case .sedentario: return "Lavoro da scrivania, poco movimento"
        case .leggero: return "1–2 sessioni leggere a settimana"
        case .moderato: return "3–4 allenamenti settimanali"
        case .attivo: return "Movimento quotidiano o 5+ sessioni"
        case .moltoAttivo: return "Allenamento intenso quotidiano"
        }
    }

    var multiplier: Double {
        switch self {
        case .sedentario: return 1.2
        case .leggero: return 1.375
        case .moderato: return 1.55
        case .attivo: return 1.725
        case .moltoAttivo: return 1.9
        }
    }
}

enum WellnessGoal: String, Codable, CaseIterable, Identifiable, Sendable {
    case ricomposizione
    case dimagrimentoDolce
    case equilibrio
    case vitalitaEnergia
    case massaMagra

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ricomposizione: return "Ricomposizione corporea"
        case .dimagrimentoDolce: return "Alleggerimento graduale"
        case .equilibrio: return "Equilibrio & mantenimento"
        case .vitalitaEnergia: return "Vitalità & energia"
        case .massaMagra: return "Tono & massa magra"
        }
    }

    var calorieDelta: Double {
        switch self {
        case .dimagrimentoDolce: return -300
        case .ricomposizione: return -150
        case .equilibrio, .vitalitaEnergia: return 0
        case .massaMagra: return 220
        }
    }
}

enum AppearanceMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case light
    case dark
    case system

    var id: String { rawValue }

    var label: String {
        switch self {
        case .light: return "Chiaro Caldo"
        case .dark: return "Notturno Autunnale"
        case .system: return "Sistema"
        }
    }
}

// MARK: - Albero del Benessere

enum TreeStage: String, Codable, CaseIterable, Identifiable, Sendable {
    case seme
    case germoglio
    case piantina
    case giovaneAlbero
    case chiomaRigogliosa
    case fioritura
    case alberoConFrutti

    var id: String { rawValue }

    var index: Int {
        switch self {
        case .seme: return 0
        case .germoglio: return 1
        case .piantina: return 2
        case .giovaneAlbero: return 3
        case .chiomaRigogliosa: return 4
        case .fioritura: return 5
        case .alberoConFrutti: return 6
        }
    }

    var title: String {
        switch self {
        case .seme: return "Seme"
        case .germoglio: return "Germoglio"
        case .piantina: return "Piantina"
        case .giovaneAlbero: return "Giovane Albero"
        case .chiomaRigogliosa: return "Chioma Rigogliosa"
        case .fioritura: return "Fioritura"
        case .alberoConFrutti: return "Albero con Frutti"
        }
    }

    var subtitle: String {
        switch self {
        case .seme: return "Ogni gesto gentile nutre le radici."
        case .germoglio: return "La prima luce spunta dalla terra tiepida."
        case .piantina: return "Le prime foglie accolgono la costanza."
        case .giovaneAlbero: return "Il tronco si rafforza nel tuo ritmo."
        case .chiomaRigogliosa: return "Un rifugio verde di equilibrio quotidiano."
        case .fioritura: return "Piccoli fiori sbocciano dalla cura di te."
        case .alberoConFrutti: return "I frutti maturi celebrano il tuo percorso."
        }
    }

    var minSap: Int {
        switch self {
        case .seme: return 0
        case .germoglio: return 50
        case .piantina: return 130
        case .giovaneAlbero: return 250
        case .chiomaRigogliosa: return 420
        case .fioritura: return 650
        case .alberoConFrutti: return 950
        }
    }

    var nextStage: TreeStage? {
        let all = TreeStage.allCases
        guard index + 1 < all.count else { return nil }
        return all[index + 1]
    }
}

enum SapAction: String, Codable, CaseIterable, Sendable {
    case stepsGoal
    case mealLogged
    case workoutCompleted
    case meditationCompleted
    case moodJournaled
    case skincareStep
    case sleepLogged
    case labRecorded
    case articleRead
    case outfitLogged

    var defaultPoints: Int {
        switch self {
        case .stepsGoal: return 25
        case .mealLogged: return 15
        case .workoutCompleted: return 30
        case .meditationCompleted: return 25
        case .moodJournaled: return 20
        case .skincareStep: return 15
        case .sleepLogged: return 20
        case .labRecorded: return 30
        case .articleRead: return 10
        case .outfitLogged: return 10
        }
    }

    var displayTitle: String {
        switch self {
        case .stepsGoal: return "Movimento quotidiano"
        case .mealLogged: return "Diario alimentare"
        case .workoutCompleted: return "Micro-workout completato"
        case .meditationCompleted: return "Sessione di meditazione"
        case .moodJournaled: return "Diario emotivo"
        case .skincareStep: return "Routine skincare"
        case .sleepLogged: return "Sonno tracciato"
        case .labRecorded: return "Esami & vitali"
        case .articleRead: return "Lettura culturale"
        case .outfitLogged: return "Diario outfit"
        }
    }
}

// MARK: - 9 Aree Cliniche & Referti

enum LabCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case cardiovascolare
    case metabolismoZuccheri
    case tiroide
    case equilibrioOrmonale
    case energiaNutrienti
    case saluteFegato
    case sangueEmatologia
    case sistemaImmunitario
    case reniFunzioneRenale

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cardiovascolare: return "Salute cardiovascolare"
        case .metabolismoZuccheri: return "Metabolismo e zuccheri"
        case .tiroide: return "Tiroide"
        case .equilibrioOrmonale: return "Equilibrio ormonale"
        case .energiaNutrienti: return "Energia e nutrienti"
        case .saluteFegato: return "Salute del fegato"
        case .sangueEmatologia: return "Sangue ed ematologia"
        case .sistemaImmunitario: return "Sistema immunitario"
        case .reniFunzioneRenale: return "Reni e funzione renale"
        }
    }

    var shortTitle: String {
        switch self {
        case .cardiovascolare: return "Cuore & Lipidi"
        case .metabolismoZuccheri: return "Glicemia"
        case .tiroide: return "Tiroide"
        case .equilibrioOrmonale: return "Ormoni"
        case .energiaNutrienti: return "Nutrienti"
        case .saluteFegato: return "Fegato"
        case .sangueEmatologia: return "Ematologia"
        case .sistemaImmunitario: return "Immunità"
        case .reniFunzioneRenale: return "Reni"
        }
    }

    var icon: String {
        switch self {
        case .cardiovascolare: return "heart.circle.fill"
        case .metabolismoZuccheri: return "drop.degreesign.fill"
        case .tiroide: return "waveform.path.ecg"
        case .equilibrioOrmonale: return "sparkles"
        case .energiaNutrienti: return "sun.max.fill"
        case .saluteFegato: return "leaf.circle.fill"
        case .sangueEmatologia: return "drop.fill"
        case .sistemaImmunitario: return "shield.lefthalf.filled"
        case .reniFunzioneRenale: return "water.waves"
        }
    }
}

enum LabValueStatus: String, Codable, Sendable {
    case optimal
    case borderlineLow
    case borderlineHigh
    case low
    case high

    var label: String {
        switch self {
        case .optimal: return "Ottimale"
        case .borderlineLow: return "Ai limiti inferiori"
        case .borderlineHigh: return "Attenzione"
        case .low: return "Basso"
        case .high: return "Fuori norma"
        }
    }

    var isOutOfRange: Bool {
        self != .optimal
    }
}

enum LabSourceType: String, Codable, CaseIterable, Sendable {
    case manual
    case pdf
    case photoScan

    var label: String {
        switch self {
        case .manual: return "Manuale"
        case .pdf: return "PDF"
        case .photoScan: return "Scansione"
        }
    }
}

// MARK: - Alimentazione, Workout, Mindfulness, Skincare

enum MealType: String, Codable, CaseIterable, Identifiable, Sendable {
    case colazione
    case pranzo
    case cena
    case spuntino

    var id: String { rawValue }

    var label: String {
        switch self {
        case .colazione: return "Colazione"
        case .pranzo: return "Pranzo"
        case .cena: return "Cena"
        case .spuntino: return "Spuntino"
        }
    }

    var icon: String {
        switch self {
        case .colazione: return "sunrise.fill"
        case .pranzo: return "sun.max.fill"
        case .cena: return "moon.stars.fill"
        case .spuntino: return "leaf.fill"
        }
    }
}

enum WorkoutCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case yoga
    case pilates
    case mobilita
    case tonificazioneDolce
    case cardioDolce

    var id: String { rawValue }

    var label: String {
        switch self {
        case .yoga: return "Yoga"
        case .pilates: return "Pilates"
        case .mobilita: return "Mobilità"
        case .tonificazioneDolce: return "Tonificazione dolce"
        case .cardioDolce: return "Cardio dolce"
        }
    }

    var icon: String {
        switch self {
        case .yoga: return "figure.yoga"
        case .pilates: return "figure.pilates"
        case .mobilita: return "figure.flexibility"
        case .tonificazioneDolce: return "figure.strengthtraining.functional"
        case .cardioDolce: return "figure.walk.motion"
        }
    }
}

enum WorkoutPhaseType: String, Codable, Sendable {
    case riscaldamento
    case esercizio
    case pausa
    case defaticamento

    var label: String {
        switch self {
        case .riscaldamento: return "Riscaldamento"
        case .esercizio: return "Esercizio"
        case .pausa: return "Pausa"
        case .defaticamento: return "Defaticamento"
        }
    }
}

enum MoodTag: String, Codable, CaseIterable, Identifiable, Sendable {
    case sereno
    case grato
    case concentrato
    case stanco
    case ansioso
    case ispirato
    case sopraffatto

    var id: String { rawValue }

    var label: String {
        switch self {
        case .sereno: return "Sereno"
        case .grato: return "Grato"
        case .concentrato: return "Concentrato"
        case .stanco: return "Stanco"
        case .ansioso: return "Inquieta/o"
        case .ispirato: return "Ispirato"
        case .sopraffatto: return "Sotto pressione"
        }
    }

    var emoji: String {
        switch self {
        case .sereno: return "🍂"
        case .grato: return "🌾"
        case .concentrato: return "🪵"
        case .stanco: return "🌧️"
        case .ansioso: return "🌬️"
        case .ispirato: return "🌅"
        case .sopraffatto: return "🌫️"
        }
    }
}

enum SoundscapeType: String, Codable, CaseIterable, Identifiable, Sendable {
    case pioggiaCalda
    case armonia432
    case ventoFoglie
    case silenzio

    var id: String { rawValue }

    var label: String {
        switch self {
        case .pioggiaCalda: return "Pioggia calda"
        case .armonia432: return "Armonia 432Hz"
        case .ventoFoglie: return "Vento tra le foglie"
        case .silenzio: return "Solo voce / silenzio"
        }
    }

    var icon: String {
        switch self {
        case .pioggiaCalda: return "cloud.drizzle.fill"
        case .armonia432: return "waveform"
        case .ventoFoglie: return "wind"
        case .silenzio: return "speaker.slash.fill"
        }
    }
}

enum SkinType: String, Codable, CaseIterable, Identifiable, Sendable {
    case secca
    case mista
    case grassa
    case sensibile

    var id: String { rawValue }

    var label: String {
        switch self {
        case .secca: return "Secca"
        case .mista: return "Mista"
        case .grassa: return "Grassa"
        case .sensibile: return "Sensibile"
        }
    }
}

enum WorkEnvironment: String, Codable, CaseIterable, Identifiable, Sendable {
    case ufficioLuceBlu
    case esternoSole
    case ambienteSeccoClimatizzato
    case ambienteUmido

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ufficioLuceBlu: return "Ufficio / Luce blu"
        case .esternoSole: return "Esterno / Sole & vento"
        case .ambienteSeccoClimatizzato: return "Ambiente secco / Aria cond."
        case .ambienteUmido: return "Ambiente umido"
        }
    }
}

enum SkinCondition: String, Codable, CaseIterable, Identifiable, Sendable {
    case nessuna
    case acne
    case rosacea
    case dermatiteAtopica
    case macchieDiscromie

    var id: String { rawValue }

    var label: String {
        switch self {
        case .nessuna: return "Nessuna particolare"
        case .acne: return "Tendenza acneica"
        case .rosacea: return "Rosacea / Rossori"
        case .dermatiteAtopica: return "Dermatite atopica"
        case .macchieDiscromie: return "Discromie / Macchie"
        }
    }
}

enum SkincarePeriod: String, Codable, CaseIterable, Identifiable, Sendable {
    case mattina
    case sera

    var id: String { rawValue }

    var label: String {
        switch self {
        case .mattina: return "Routine Mattina"
        case .sera: return "Routine Sera"
        }
    }

    var icon: String {
        switch self {
        case .mattina: return "sunrise.fill"
        case .sera: return "moon.fill"
        }
    }
}

// MARK: - Calendario Medico, Cultura, Outfit, AI

enum AppointmentCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case visitaSpecialistica
    case esamiSangue
    case controlloPeriodico
    case terapia
    case dentistaOculista

    var id: String { rawValue }

    var label: String {
        switch self {
        case .visitaSpecialistica: return "Visita specialistica"
        case .esamiSangue: return "Esami del sangue"
        case .controlloPeriodico: return "Controllo periodico"
        case .terapia: return "Terapia / Follow-up"
        case .dentistaOculista: return "Dentista / Oculista"
        }
    }

    var icon: String {
        switch self {
        case .visitaSpecialistica: return "stethoscope"
        case .esamiSangue: return "testtube.2"
        case .controlloPeriodico: return "calendar.badge.checkmark"
        case .terapia: return "pills.fill"
        case .dentistaOculista: return "eye.fill"
        }
    }
}

enum ArticleCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case attualita
    case scienza
    case arte
    case letteratura
    case culturaGenerale

    var id: String { rawValue }

    var label: String {
        switch self {
        case .attualita: return "Attualità"
        case .scienza: return "Scienza"
        case .arte: return "Arte"
        case .letteratura: return "Letteratura"
        case .culturaGenerale: return "Cultura generale"
        }
    }
}

enum OutfitMood: String, Codable, CaseIterable, Identifiable, Sendable {
    case accogliente
    case sicuro
    case creativo
    case essenziale
    case energico

    var id: String { rawValue }

    var label: String {
        switch self {
        case .accogliente: return "Accogliente"
        case .sicuro: return "Sicuro di sé"
        case .creativo: return "Creativo"
        case .essenziale: return "Essenziale"
        case .energico: return "Energico"
        }
    }
}

enum OutfitContext: String, Codable, CaseIterable, Identifiable, Sendable {
    case ufficio
    case smartWorking
    case tempoLibero
    case seraCultura
    case viaggio

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ufficio: return "Ufficio"
        case .smartWorking: return "Casa / Smart working"
        case .tempoLibero: return "Tempo libero"
        case .seraCultura: return "Sera / Cultura"
        case .viaggio: return "Viaggio"
        }
    }
}

enum Season: String, Codable, CaseIterable, Identifiable, Sendable {
    case autunno
    case inverno
    case primavera
    case estate

    var id: String { rawValue }

    var label: String {
        switch self {
        case .autunno: return "Autunno"
        case .inverno: return "Inverno"
        case .primavera: return "Primavera"
        case .estate: return "Estate"
        }
    }

    static var current: Season {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3...5: return .primavera
        case 6...8: return .estate
        case 9...11: return .autunno
        default: return .inverno
        }
    }
}

enum AIProviderType: String, Codable, CaseIterable, Identifiable, Sendable {
    case local
    case gemini
    case openai

    var id: String { rawValue }

    var label: String {
        switch self {
        case .local: return "Alba Locale (Offline)"
        case .gemini: return "Google Gemini (API Key)"
        case .openai: return "OpenAI (API Key)"
        }
    }
}
