import Foundation

struct BreathingPattern: Sendable, Equatable {
    let inhaleSeconds: Double
    let holdInSeconds: Double
    let exhaleSeconds: Double
    let holdOutSeconds: Double

    var cycleDuration: Double {
        inhaleSeconds + holdInSeconds + exhaleSeconds + holdOutSeconds
    }
}

struct NarrationCue: Sendable, Equatable {
    let atSecond: Int
    let text: String
}

struct GuidedMeditation: Identifiable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let durationMinutes: Int
    let themeLabel: String
    let defaultSoundscape: SoundscapeType
    let breathingPattern: BreathingPattern
    let cues: [NarrationCue]
}

enum MeditationCatalog {
    static let all: [GuidedMeditation] = [
        GuidedMeditation(
            id: "respiro_alba",
            title: "Respiro dell'Alba",
            subtitle: "Centramento mattutino in 5 minuti per iniziare con lucidità",
            durationMinutes: 5,
            themeLabel: "Chiarezza mentale",
            defaultSoundscape: .ventoFoglie,
            breathingPattern: BreathingPattern(inhaleSeconds: 4, holdInSeconds: 2, exhaleSeconds: 6, holdOutSeconds: 0),
            cues: [
                NarrationCue(atSecond: 2, text: "Benvenuto in questo spazio di quiete. Appoggia comodamente i piedi e rilassa le spalle."),
                NarrationCue(atSecond: 25, text: "Inspira lentamente dal naso contando fino a quattro. Senti l'aria tiepida espandere il petto."),
                NarrationCue(atSecond: 75, text: "Espira con morbidezza per sei secondi, lasciando scivolare via la fretta."),
                NarrationCue(atSecond: 160, text: "Se arriva un pensiero sulla giornata, osservalo come una foglia trasportata dal vento, poi torna al respiro."),
                NarrationCue(atSecond: 260, text: "Porta con te questa calma gentile nei primi gesti della giornata.")
            ]
        ),
        GuidedMeditation(
            id: "quiete_autunnale",
            title: "Quiete sotto le Foglie",
            subtitle: "Lasciare andare la pressione mentale con espirazioni lunghe",
            durationMinutes: 7,
            themeLabel: "Rilascio dello stress",
            defaultSoundscape: .pioggiaCalda,
            breathingPattern: BreathingPattern(inhaleSeconds: 4, holdInSeconds: 4, exhaleSeconds: 6, holdOutSeconds: 2),
            cues: [
                NarrationCue(atSecond: 2, text: "Chiudi dolcemente gli occhi. Non c'è nulla da risolvere in questi sette minuti."),
                NarrationCue(atSecond: 30, text: "Distendi la fronte, ammorbidisci la mandibola, lascia pesare le mani sulle gambe."),
                NarrationCue(atSecond: 120, text: "Ogni espirazione è un invito a posare ciò che non ti serve adesso."),
                NarrationCue(atSecond: 260, text: "Senti il ritmo calmo del cuore che rallenta insieme al suono della pioggia."),
                NarrationCue(atSecond: 390, text: "Quando sei pronto, muovi lentamente le dita e riapri gli occhi con dolcezza.")
            ]
        ),
        GuidedMeditation(
            id: "sonno_profondo_rem",
            title: "Discesa verso il Sonno",
            subtitle: "Scansione corporea lenta per favorire addormentamento e fase REM",
            durationMinutes: 8,
            themeLabel: "Preparazione al sonno",
            defaultSoundscape: .armonia432,
            breathingPattern: BreathingPattern(inhaleSeconds: 4, holdInSeconds: 2, exhaleSeconds: 7, holdOutSeconds: 1),
            cues: [
                NarrationCue(atSecond: 2, text: "Sdraiati comodamente. Lascia che il materasso sostenga completamente il peso del corpo."),
                NarrationCue(atSecond: 40, text: "Porta l'attenzione ai piedi e alle caviglie, sentendoli tiepidi e pesanti."),
                NarrationCue(atSecond: 140, text: "Il respiro diventa più sottile. Senti l'addome salire e scendere senza sforzo."),
                NarrationCue(atSecond: 290, text: "Rilassa le palpebre e lo spazio dietro gli occhi. La notte è sicura."),
                NarrationCue(atSecond: 440, text: "Abbandonati al riposo con fiducia e serenità.")
            ]
        ),
        GuidedMeditation(
            id: "pausa_tre_minuti",
            title: "Ancora in 3 Minuti",
            subtitle: "Micro-reset emotivo tra lavoro, impegni e notifiche",
            durationMinutes: 3,
            themeLabel: "Focus immediato",
            defaultSoundscape: .silenzio,
            breathingPattern: BreathingPattern(inhaleSeconds: 4, holdInSeconds: 4, exhaleSeconds: 4, holdOutSeconds: 4),
            cues: [
                NarrationCue(atSecond: 2, text: "Fermati per tre minuti. Stacca lo sguardo dallo schermo e nota il contatto del corpo con la sedia."),
                NarrationCue(atSecond: 45, text: "Segui la respirazione quadrata: quattro secondi inspiri, quattro trattieni, quattro espiri, quattro riposi."),
                NarrationCue(atSecond: 145, text: "Fai un ultimo respiro profondo e riparti con passo più leggero.")
            ]
        ),
        GuidedMeditation(
            id: "gratitudine_sera",
            title: "Gratitudine & Bilancio Gentile",
            subtitle: "Riconoscere tre piccoli semi buoni della giornata",
            durationMinutes: 6,
            themeLabel: "Benessere emotivo",
            defaultSoundscape: .armonia432,
            breathingPattern: BreathingPattern(inhaleSeconds: 4, holdInSeconds: 1, exhaleSeconds: 5, holdOutSeconds: 0),
            cues: [
                NarrationCue(atSecond: 2, text: "Appoggia una mano sul petto e ringrazia il tuo corpo per averti accompagnato oggi."),
                NarrationCue(atSecond: 60, text: "Richiama alla mente un momento semplice che oggi ti ha portato calore o sollievo."),
                NarrationCue(atSecond: 190, text: "Accogli anche ciò che è stato faticoso, senza giudizio, come parte della crescita."),
                NarrationCue(atSecond: 330, text: "Porta questa sensazione di morbidezza con te nella serata.")
            ]
        )
    ]

    static func meditation(id: String) -> GuidedMeditation? {
        all.first { $0.id == id }
    }
}
