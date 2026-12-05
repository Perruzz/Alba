import Foundation

enum WorkoutPoseKind: String, Sendable {
    case breathWarmup
    case catCow
    case squatFlow
    case plankCore
    case bridgeGlute
    case twistStretch
    case marchCardio
    case childPoseCooldown
}

struct WorkoutStep: Identifiable, Sendable, Equatable {
    let id: String
    let title: String
    let phase: WorkoutPhaseType
    let durationSeconds: Int
    let instruction: String
    let breathingCue: String
    let poseKind: WorkoutPoseKind
}

struct MicroWorkoutRoutine: Identifiable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let category: WorkoutCategory
    let intensityLabel: String
    let estimatedCalories: Int
    let equipment: String
    let targetBenefits: [String]
    let videoURLString: String?
    let steps: [WorkoutStep]

    var totalDurationSeconds: Int {
        steps.reduce(0) { $0 + $1.durationSeconds }
    }

    var formattedDuration: String {
        let mins = totalDurationSeconds / 60
        let secs = totalDurationSeconds % 60
        return secs == 0 ? "\(mins) min" : "\(mins)m \(secs)s"
    }
}

enum WorkoutCatalog {
    /// Tutte le sessioni hanno durata totale tra 360 e 480 secondi (6–8 minuti esatti)
    /// e struttura obbligatoria: Riscaldamento → Blocchi esercizi con pause → Defaticamento.
    static let allRoutines: [MicroWorkoutRoutine] = [
        MicroWorkoutRoutine(
            id: "risveglio_schiena_yoga",
            title: "Risveglio Dolcissimo della Schiena",
            subtitle: "Sciogli tensioni lombari e cervicali in 6 minuti",
            category: .yoga,
            intensityLabel: "Dolce",
            estimatedCalories: 32,
            equipment: "Solo tappetino",
            targetBenefits: ["Postura", "Flessibilità", "Riduzione stress"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "y1_w", title: "Respiro radicato in piedi", phase: .riscaldamento, durationSeconds: 60, instruction: "Piedi paralleli, spalle morbide. Solleva le braccia inspirando e sciogli il collo.", breathingCue: "Inspira 4s · Espira 6s", poseKind: .breathWarmup),
                WorkoutStep(id: "y1_e1", title: "Gatto–Mucca fluido", phase: .esercizio, durationSeconds: 80, instruction: "In quadrupedia, inarca e arrotonda la schiena seguendo il ritmo del respiro.", breathingCue: "Movimento lento continuo", poseKind: .catCow),
                WorkoutStep(id: "y1_p1", title: "Pausa di ascolto", phase: .pausa, durationSeconds: 20, instruction: "Siediti sui talloni e rilassa i polsi.", breathingCue: "Respiro naturale", poseKind: .childPoseCooldown),
                WorkoutStep(id: "y1_e2", title: "Torsione dolce da seduti", phase: .esercizio, durationSeconds: 80, instruction: "Ruota il busto dolcemente prima a destra poi a sinistra mantenendo la colonna lunga.", breathingCue: "Espira nella rotazione", poseKind: .twistStretch),
                WorkoutStep(id: "y1_p2", title: "Transizione morbida", phase: .pausa, durationSeconds: 20, instruction: "Torna al centro e distendi la colonna.", breathingCue: "Lento e profondo", poseKind: .breathWarmup),
                WorkoutStep(id: "y1_e3", title: "Ponte aperto per il petto", phase: .esercizio, durationSeconds: 60, instruction: "Sdraiato supino, solleva il bacino attivando i glutei senza forzare i lombari.", breathingCue: "Mantieni il respiro calmo", poseKind: .bridgeGlute),
                WorkoutStep(id: "y1_c", title: "Posizione del bambino", phase: .defaticamento, durationSeconds: 60, instruction: "Fronte verso il tappetino, braccia lunghe avanti, lascia scendere le scapole.", breathingCue: "Lunga espirazione liberatoria", poseKind: .childPoseCooldown)
            ]
        ),
        MicroWorkoutRoutine(
            id: "pilates_core_ufficio",
            title: "Core & Stabilità tra due Call",
            subtitle: "Pilates compatto per addome profondo e postura",
            category: .pilates,
            intensityLabel: "Moderata",
            estimatedCalories: 46,
            equipment: "Nessun attrezzo",
            targetBenefits: ["Core", "Stabilità lombare", "Tono posturale"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "p1_w", title: "Centramento diaframmatico", phase: .riscaldamento, durationSeconds: 50, instruction: "Mani sulle costole laterali: attiva il trasverso ad ogni espirazione.", breathingCue: "Respiro toracico laterale", poseKind: .breathWarmup),
                WorkoutStep(id: "p1_e1", title: "Dead Bug controllato", phase: .esercizio, durationSeconds: 75, instruction: "Supino, alterna braccio e gamba opposti tenendo la zona lombare aderente.", breathingCue: "Espira mentre distendi", poseKind: .plankCore),
                WorkoutStep(id: "p1_p1", title: "Recupero ginocchia al petto", phase: .pausa, durationSeconds: 25, instruction: "Abbraccia le ginocchia dondolando leggermente.", breathingCue: "Rilassa l'addome", poseKind: .twistStretch),
                WorkoutStep(id: "p1_e2", title: "Plank sugli avambracci", phase: .esercizio, durationSeconds: 60, instruction: "Spalle lontane dalle orecchie, linea unica testa-talloni (o ginocchia a terra).", breathingCue: "Respiri corti e regolari", poseKind: .plankCore),
                WorkoutStep(id: "p1_p2", title: "Pausa attiva", phase: .pausa, durationSeconds: 20, instruction: "Appoggia le ginocchia e sciogli le spalle.", breathingCue: "Inspira profondamente", poseKind: .breathWarmup),
                WorkoutStep(id: "p1_e3", title: "Ponte glutei con tenuta", phase: .esercizio, durationSeconds: 80, instruction: "Sali lentamente vertebra dopo vertebra e mantieni 2 secondi in alto.", breathingCue: "Espira in salita", poseKind: .bridgeGlute),
                WorkoutStep(id: "p1_c", title: "Allungamento colonna e fianchi", phase: .defaticamento, durationSeconds: 70, instruction: "Torsione supina morbida per entrambi i lati.", breathingCue: "Rallenta il battito", poseKind: .twistStretch)
            ]
        ),
        MicroWorkoutRoutine(
            id: "tonificazione_dolce_totale",
            title: "Tonificazione Dolce Total Body",
            subtitle: "Ricomposizione e tono muscolare senza impatti",
            category: .tonificazioneDolce,
            intensityLabel: "Media",
            estimatedCalories: 54,
            equipment: "Corpo libero",
            targetBenefits: ["Massa magra", "Sensibilità insulinica", "Tono gambe e braccia"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "t1_w", title: "Mobilità articolare generale", phase: .riscaldamento, durationSeconds: 60, instruction: "Circonduzioni spalle, bacino e caviglie con ritmo fluido.", breathingCue: "Respiro regolare", poseKind: .breathWarmup),
                WorkoutStep(id: "t1_e1", title: "Squat controllato a tempo", phase: .esercizio, durationSeconds: 75, instruction: "Scendi in 3 secondi, risali spingendo dai talloni e mantenendo il petto aperto.", breathingCue: "Inspira scendendo · Espira salendo", poseKind: .squatFlow),
                WorkoutStep(id: "t1_p1", title: "Recupero attivo", phase: .pausa, durationSeconds: 25, instruction: "Scuoti leggermente le gambe e idratati.", breathingCue: "Due respiri profondi", poseKind: .breathWarmup),
                WorkoutStep(id: "t1_e2", title: "Piegamenti inclinati o a terra", phase: .esercizio, durationSeconds: 65, instruction: "Esegui piegamenti fluidi sulle ginocchia o al muro mantenendo il core attivo.", breathingCue: "Espira in spinta", poseKind: .plankCore),
                WorkoutStep(id: "t1_p2", title: "Pausa sciogli-braccia", phase: .pausa, durationSeconds: 25, instruction: "Rilassa avambracci e trapezio.", breathingCue: "Lento", poseKind: .breathWarmup),
                WorkoutStep(id: "t1_e3", title: "Affondi alternati lenti", phase: .esercizio, durationSeconds: 80, instruction: "Passo indietro stabile, ginocchio anteriore allineato alla caviglia.", breathingCue: "Mantieni il baricentro stabile", poseKind: .squatFlow),
                WorkoutStep(id: "t1_c", title: "Defaticamento e stretching", phase: .defaticamento, durationSeconds: 70, instruction: "Allunga quadricipiti, petto e catena posteriore.", breathingCue: "Espirazione lunga", poseKind: .childPoseCooldown)
            ]
        ),
        MicroWorkoutRoutine(
            id: "mobilita_anche_collo",
            title: "Reset Anca & Cervicale",
            subtitle: "Ideale dopo ore davanti allo schermo",
            category: .mobilita,
            intensityLabel: "Dolce",
            estimatedCalories: 28,
            equipment: "Nessun attrezzo",
            targetBenefits: ["Mobilità anche", "Collo libero", "Circolazione"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "m1_w", title: "Apertura toracica", phase: .riscaldamento, durationSeconds: 60, instruction: "Rotazioni lente delle braccia e inclinazioni laterali del collo.", breathingCue: "Mai forzare la cervicale", poseKind: .breathWarmup),
                WorkoutStep(id: "m1_e1", title: "Mobilità 90/90 per le anche", phase: .esercizio, durationSeconds: 80, instruction: "Seduto, ruota le ginocchia da destra a sinistra aprendo le articolazioni.", breathingCue: "Fluido e controllato", poseKind: .twistStretch),
                WorkoutStep(id: "m1_p1", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Allunga la schiena verso l'alto.", breathingCue: "Respiro calmo", poseKind: .breathWarmup),
                WorkoutStep(id: "m1_e2", title: "Affondo basso con apertura", phase: .esercizio, durationSeconds: 80, instruction: "Un piede avanti, spingi dolcemente il bacino avanti e solleva il braccio opposto.", breathingCue: "30s per lato", poseKind: .catCow),
                WorkoutStep(id: "m1_p2", title: "Transizione", phase: .pausa, durationSeconds: 20, instruction: "Torna seduto sul tappetino.", breathingCue: "Lento", poseKind: .breathWarmup),
                WorkoutStep(id: "m1_e3", title: "Infilare l'ago (spalle)", phase: .esercizio, durationSeconds: 60, instruction: "Dalla quadrupedia fai scorrere un braccio sotto il busto per sciogliere la scapola.", breathingCue: "30s per lato", poseKind: .catCow),
                WorkoutStep(id: "m1_c", title: "Respiro finale di chiusura", phase: .defaticamento, durationSeconds: 60, instruction: "Rilassa spalle e mandibola.", breathingCue: "Inspira 4s · Espira 6s", poseKind: .childPoseCooldown)
            ]
        ),
        MicroWorkoutRoutine(
            id: "cardio_dolce_metabolico",
            title: "Cardio Dolce Attiva-Energia",
            subtitle: "Riattiva circolazione e metabolismo senza salti",
            category: .cardioDolce,
            intensityLabel: "Media",
            estimatedCalories: 62,
            equipment: "Spazio 2x2 m",
            targetBenefits: ["Salute cardiovascolare", "Metabolismo zuccheri", "Energia"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "c1_w", title: "Marcia morbida sul posto", phase: .riscaldamento, durationSeconds: 60, instruction: "Marcia leggera coordinando braccia e respiro.", breathingCue: "Ritmo costante", poseKind: .marchCardio),
                WorkoutStep(id: "c1_e1", title: "Step-touch con spinte braccia", phase: .esercizio, durationSeconds: 80, instruction: "Passo laterale ritmato aprendo e chiudendo le braccia all'altezza delle spalle.", breathingCue: "Respiro fluido", poseKind: .marchCardio),
                WorkoutStep(id: "c1_p1", title: "Recupero attivo", phase: .pausa, durationSeconds: 20, instruction: "Cammina lento sul posto.", breathingCue: "Rallenta il respiro", poseKind: .breathWarmup),
                WorkoutStep(id: "c1_e2", title: "Ginocchia alte controllate + Squat", phase: .esercizio, durationSeconds: 80, instruction: "Alterna 4 ginocchia alte a 2 mezzi squat lenti.", breathingCue: "Nessun salto, zero impatti", poseKind: .squatFlow),
                WorkoutStep(id: "c1_p2", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Sciogli spalle e polpacci.", breathingCue: "Inspira dal naso", poseKind: .breathWarmup),
                WorkoutStep(id: "c1_e3", title: "Pugni leggeri in rotazione", phase: .esercizio, durationSeconds: 70, instruction: "Ruota leggermente il busto tirando pugni leggeri davanti a te.", breathingCue: "Ritmo energico ma controllato", poseKind: .marchCardio),
                WorkoutStep(id: "c1_c", title: "Defaticamento cardiaco", phase: .defaticamento, durationSeconds: 70, instruction: "Rallenta la marcia, porta le mani al cuore e allunga i polpacci.", breathingCue: "Espira lentamente dalla bocca", poseKind: .breathWarmup)
            ]
        ),
        MicroWorkoutRoutine(
            id: "pilates_glutei_postura",
            title: "Pilates Gambe & Catena Posteriore",
            subtitle: "Sostiene bacino, schiena e circolazione venosa",
            category: .pilates,
            intensityLabel: "Dolce-Media",
            estimatedCalories: 42,
            equipment: "Tappetino",
            targetBenefits: ["Glutei e femorali", "Drenaggio", "Stabilità bacino"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "pg_w", title: "Basculamento del bacino", phase: .riscaldamento, durationSeconds: 60, instruction: "Supino con ginocchia piegate, mobilizza il bacino dolcemente.", breathingCue: "Lento", poseKind: .bridgeGlute),
                WorkoutStep(id: "pg_e1", title: "Clamshell laterale", phase: .esercizio, durationSeconds: 80, instruction: "Sul fianco, apri e chiudi il ginocchio superiore tenendo i talloni uniti (40s per lato).", breathingCue: "Controllo del bacino", poseKind: .bridgeGlute),
                WorkoutStep(id: "pg_p1", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Cambia posizione con calma.", breathingCue: "Respiro libero", poseKind: .breathWarmup),
                WorkoutStep(id: "pg_e2", title: "Slanci posteriori in quadrupedia", phase: .esercizio, durationSeconds: 80, instruction: "Estendi una gamba indietro senza inarcare la zona lombare (40s per lato).", breathingCue: "Espira estendendo", poseKind: .catCow),
                WorkoutStep(id: "pg_p2", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Siediti un istante sui talloni.", breathingCue: "Calma", poseKind: .childPoseCooldown),
                WorkoutStep(id: "pg_e3", title: "Ponte con marcia lenta", phase: .esercizio, durationSeconds: 60, instruction: "Solleva il bacino e stacca alternativamente i talloni da terra.", breathingCue: "Bacino fermo e stabile", poseKind: .bridgeGlute),
                WorkoutStep(id: "pg_c", title: "Stretching piriforme e ischiocrurali", phase: .defaticamento, durationSeconds: 60, instruction: "Accavalla una caviglia sul ginocchio opposto e avvicina al petto.", breathingCue: "Rilassa profondamente", poseKind: .twistStretch)
            ]
        ),
        MicroWorkoutRoutine(
            id: "yoga_serale_sonno",
            title: "Yoga della Sera & Rilascio REM",
            subtitle: "Prepara il sistema nervoso a un sonno profondo",
            category: .yoga,
            intensityLabel: "Molto dolce",
            estimatedCalories: 24,
            equipment: "Tappetino o letto",
            targetBenefits: ["Qualità del sonno", "Calma mentale", "Rilascio muscolare"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "ys_w", title: "Respiro 4–7–8 guidato", phase: .riscaldamento, durationSeconds: 60, instruction: "Seduto comodo, rallenta gradualmente l'espirazione.", breathingCue: "Inspira 4s · Espira 6–8s", poseKind: .breathWarmup),
                WorkoutStep(id: "ys_e1", title: "Pinza morbida da seduti", phase: .esercizio, durationSeconds: 80, instruction: "Ginocchia leggermente flesse, lascia cadere il busto in avanti senza tirare.", breathingCue: "Abbandona il peso della testa", poseKind: .twistStretch),
                WorkoutStep(id: "ys_p1", title: "Transizione supina", phase: .pausa, durationSeconds: 20, instruction: "Sdraiati lentamente sulla schiena.", breathingCue: "Calma", poseKind: .breathWarmup),
                WorkoutStep(id: "ys_e2", title: "Farfalla supina aperta", phase: .esercizio, durationSeconds: 80, instruction: "Piante dei piedi unite, ginocchia aperte verso l'esterno, una mano sul cuore.", breathingCue: "Respiro addominale", poseKind: .bridgeGlute),
                WorkoutStep(id: "ys_p2", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Richiudi le ginocchia dolcemente.", breathingCue: "Lento", poseKind: .breathWarmup),
                WorkoutStep(id: "ys_e3", title: "Gambe sollevate (Viparita)", phase: .esercizio, durationSeconds: 70, instruction: "Solleva le gambe verso l'alto o in appoggio al muro per scaricare la stanchezza.", breathingCue: "Svuota i pensieri", poseKind: .twistStretch),
                WorkoutStep(id: "ys_c", title: "Savasana di chiusura", phase: .defaticamento, durationSeconds: 60, instruction: "Corpo abbandonato al suolo, palmi rivolti verso l'alto.", breathingCue: "Lascia andare tutto", poseKind: .childPoseCooldown)
            ]
        ),
        MicroWorkoutRoutine(
            id: "forza_posturale_express",
            title: "Forza Funzionale Express",
            subtitle: "7 minuti per schiena forte, braccia e metabolismo",
            category: .tonificazioneDolce,
            intensityLabel: "Media",
            estimatedCalories: 58,
            equipment: "Corpo libero",
            targetBenefits: ["Ricomposizione", "Forza schiena", "Postura"],
            videoURLString: nil,
            steps: [
                WorkoutStep(id: "fe_w", title: "Attivazione scapole e squat leggeri", phase: .riscaldamento, durationSeconds: 60, instruction: "Alterna aperture braccia a Y-T e mezze accosciate.", breathingCue: "Fluido", poseKind: .breathWarmup),
                WorkoutStep(id: "fe_e1", title: "Bird-Dog in equilibrio", phase: .esercizio, durationSeconds: 80, instruction: "In quadrupedia estendi braccio e gamba opposti mantenendo 2 secondi.", breathingCue: "Controllo del tronco", poseKind: .catCow),
                WorkoutStep(id: "fe_p1", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Sciogli polsi e caviglie.", breathingCue: "Respiro pieno", poseKind: .breathWarmup),
                WorkoutStep(id: "fe_e2", title: "Squat + spinta braccia sopra la testa", phase: .esercizio, durationSeconds: 80, instruction: "Scendi in squat e risali distendendo le braccia verso il soffitto.", breathingCue: "Ritmo costante", poseKind: .squatFlow),
                WorkoutStep(id: "fe_p2", title: "Pausa", phase: .pausa, durationSeconds: 20, instruction: "Recupera il fiato.", breathingCue: "Inspira dal naso", poseKind: .breathWarmup),
                WorkoutStep(id: "fe_e3", title: "Plank con tocco spalle lento", phase: .esercizio, durationSeconds: 80, instruction: "In plank (o su ginocchia), tocca alternativamente la spalla opposta senza oscillare.", breathingCue: "Addome fermo", poseKind: .plankCore),
                WorkoutStep(id: "fe_c", title: "Allungamento totale", phase: .defaticamento, durationSeconds: 80, instruction: "Child pose profonda e stretching pettorali.", breathingCue: "Espirazione lenta", poseKind: .childPoseCooldown)
            ]
        )
    ]

    static func routine(id: String) -> MicroWorkoutRoutine? {
        allRoutines.first { $0.id == id }
    }
}
