import Foundation

struct SkincareStep: Identifiable, Sendable, Equatable {
    let id: String
    let order: Int
    let title: String
    let recommendedSeconds: Int
    let instruction: String
    let productExamples: [String]
}

struct SkincarePlan: Sendable, Equatable {
    let morningSteps: [SkincareStep]
    let eveningSteps: [SkincareStep]
    let environmentNote: String
}

enum SkincareEngine {
    static func generatePlan(
        skinType: SkinType,
        environment: WorkEnvironment,
        conditions: [SkinCondition]
    ) -> SkincarePlan {
        let activeConditions = Set(conditions.filter { $0 != .nessuna })
        let hasSensitivity = skinType == .sensibile || activeConditions.contains(.rosacea) || activeConditions.contains(.dermatiteAtopica)
        let hasAcne = activeConditions.contains(.acne)
        let hasSpots = activeConditions.contains(.macchieDiscromie)

        // 1. Detergente mattina
        let morningCleanserProducts: [String]
        let morningCleanserNote: String
        if hasSensitivity || skinType == .secca {
            morningCleanserProducts = [
                "La Roche-Posay Toleriane Latte Detergente",
                "CeraVe Crema Detergente Idratante",
                "Avène Tolérance Lozione Detergente"
            ]
            morningCleanserNote = "Massaggia con acqua tiepida (mai calda) per 30 secondi e tampona con asciugamano morbido."
        } else if skinType == .grassa || hasAcne {
            morningCleanserProducts = [
                "CeraVe Gel Detergente Schiumogeno",
                "Bioderma Sébium Gel Moussant",
                "La Roche-Posay Effaclar Gel Purificante Delicato"
            ]
            morningCleanserNote = "Emulsiona tra le mani per 40 secondi insistendo sulla zona T senza sfregare."
        } else {
            morningCleanserProducts = [
                "CeraVe Detergente Idratante Crema-Schiuma",
                "Bioderma Sensibio Gel Moussant",
                "Rilastil Aqua Detergente Viso"
            ]
            morningCleanserNote = "Detersione delicata riequilibrante per preparare la pelle ai trattamenti."
        }

        // 2. Siero giorno mirato
        let morningSerumTitle: String
        let morningSerumNote: String
        let morningSerumProducts: [String]
        if hasSensitivity {
            morningSerumTitle = "Siero lenitivo barriera"
            morningSerumNote = "Applica 3–4 gocce su pelle leggermente umida per calmare rossori e rinforzare il film idrolipidico."
            morningSerumProducts = [
                "Avène Hydrance Boost Siero Concentrato",
                "La Roche-Posay Toleriane Ultra Dermallergo Siero",
                "The Ordinary Niacinamide 5% / Amino Acids + B5"
            ]
        } else if environment == .ufficioLuceBlu || hasSpots {
            morningSerumTitle = "Siero antiossidante (Vitamina C / Niacinamide)"
            morningSerumNote = "Protegge dallo stress ossidativo di luce blu e raggi UV, uniformando l'incarnato."
            morningSerumProducts = [
                "La Roche-Posay Pure Vitamin C10",
                "Vichy Liftactiv Supreme Vitamina C",
                "Eucerin Anti-Pigment Dual Serum"
            ]
        } else if hasAcne || skinType == .grassa {
            morningSerumTitle = "Siero sebo-riequilibrante"
            morningSerumNote = "Regola la lucidità senza disidratare."
            morningSerumProducts = [
                "The Ordinary Niacinamide 10% + Zinc 1%",
                "Paula's Choice 10% Azelaic Acid Booster",
                "Bioderma Sébium Serum"
            ]
        } else {
            morningSerumTitle = "Siero idratante all'Acido Ialuronico"
            morningSerumNote = "Rimpolpa e trattiene l'idratazione per tutto il giorno."
            morningSerumProducts = [
                "Vichy Minéral 89 Booster",
                "The Ordinary Hyaluronic Acid 2% + B5",
                "La Roche-Posay Hyalu B5"
            ]
        }

        // 3. Crema giorno
        let morningCreamProducts: [String]
        if skinType == .secca || activeConditions.contains(.dermatiteAtopica) {
            morningCreamProducts = [
                "CeraVe Crema Idratante Viso Ceramidi",
                "Avène XeraCalm A.D Balsamo/Crema",
                "La Roche-Posay Lipikar Baume Light"
            ]
        } else if skinType == .grassa || hasAcne {
            morningCreamProducts = [
                "Bioderma Sébium Sensitive / Hydra",
                "CeraVe Lozione Idratante Viso PM (leggera)",
                "Neutrogena Hydro Boost Gel d'Acqua"
            ]
        } else {
            morningCreamProducts = [
                "Rilastil Aqua Intense 72h Gel-Crema",
                "Bioderma Hydrabio Gel-Crème",
                "Avène Hydrance Aqua-Gel"
            ]
        }

        // 4. Protezione solare SPF
        let spfTitle = environment == .esternoSole ? "Protezione Solare SPF 50+ (riapplicabile)" : "Protezione Solare Quotidiana SPF 50"
        let spfProducts: [String]
        if hasSensitivity {
            spfProducts = [
                "La Roche-Posay Anthelios UVMune 400 Fluido Invisibile",
                "Avène Intense Protect SPF 50+",
                "Eucerin Sensitive Protect Sun Fluid SPF 50+"
            ]
        } else if skinType == .grassa || hasAcne {
            spfProducts = [
                "Eucerin Oil Control Sun Gel-Creme SPF 50+",
                "ISDIN Fusion Water Magic SPF 50",
                "La Roche-Posay Anthelios Oil Correct SPF 50+"
            ]
        } else {
            spfProducts = [
                "ISDIN Fusion Water Magic SPF 50",
                "Eucerin Hydro Protect Fluido SPF 50+",
                "Rilastil Sun System Water Touch SPF 50+"
            ]
        }

        let morningSteps = [
            SkincareStep(id: "am_1_clean", order: 1, title: "Detersione delicata", recommendedSeconds: 45, instruction: morningCleanserNote, productExamples: morningCleanserProducts),
            SkincareStep(id: "am_2_serum", order: 2, title: morningSerumTitle, recommendedSeconds: 30, instruction: morningSerumNote, productExamples: morningSerumProducts),
            SkincareStep(id: "am_3_moist", order: 3, title: "Idratazione di sostegno", recommendedSeconds: 30, instruction: "Stendi un velo uniforme su viso e collo con movimenti dal centro verso l'esterno.", productExamples: morningCreamProducts),
            SkincareStep(id: "am_4_spf", order: 4, title: spfTitle, recommendedSeconds: 35, instruction: "Applica due dita di prodotto su viso, orecchie e collo come ultimo step prima del make-up.", productExamples: spfProducts)
        ]

        // SERA
        let pmFirstCleanseProducts = [
            "Bioderma Sensibio H2O Acqua Micellare",
            "Avène Olio Detergente Micellare",
            "Rilastil Daily Care Olio Latte Struccante"
        ]

        let pmTreatmentTitle: String
        let pmTreatmentInstruction: String
        let pmTreatmentProducts: [String]
        if hasSensitivity {
            pmTreatmentTitle = "Attivo calmante & acido azelaico leggero"
            pmTreatmentInstruction = "Lenisce il microcircolo e riduce i rossori notturni senza esfoliare aggressivamente."
            pmTreatmentProducts = [
                "The Ordinary Azelaic Acid Suspension 10%",
                "Bioderma Sensibio Defensive Serum",
                "Avène Antirougeurs Fort"
            ]
        } else if hasAcne || skinType == .grassa {
            pmTreatmentTitle = "Esfoliante / purificante mirato (2–3 sere/sett)"
            pmTreatmentInstruction = "Applica uno strato sottile evitando il contorno occhi per liberare i pori."
            pmTreatmentProducts = [
                "Paula's Choice 2% BHA Liquid Exfoliant",
                "La Roche-Posay Effaclar Siero Ultra Concentrato",
                "CeraVe Gel Controllo Imperfezioni"
            ]
        } else {
            pmTreatmentTitle = "Siero rinnovatore serale"
            pmTreatmentInstruction = "Sostiene il turnover cellulare notturno su pelle asciutta."
            pmTreatmentProducts = [
                "CeraVe Siero Retinolo Anti-Segni (graduale)",
                "The Ordinary Granactive Retinoid 2% Emulsion",
                "La Roche-Posay Hyalu B5 Siero"
            ]
        }

        let pmNightCreamProducts: [String]
        if hasSensitivity || skinType == .secca {
            pmNightCreamProducts = [
                "La Roche-Posay Cicaplast Baume B5+",
                "Avène Cicalfate+ Crema Ristrutturante",
                "CeraVe Crema Idratante Viso"
            ]
        } else {
            pmNightCreamProducts = [
                "CeraVe Lozione Idratante Viso PM",
                "Bioderma Sensibio Defensive Rich",
                "Eucerin Aquaphor / UreaRepair Viso"
            ]
        }

        let eveningSteps = [
            SkincareStep(id: "pm_1_remove", order: 1, title: "Rimozione SPF & impurità", recommendedSeconds: 45, instruction: "Sciogli delicatamente filtri solari e polveri sottili accumulati durante il giorno.", productExamples: pmFirstCleanseProducts),
            SkincareStep(id: "pm_2_clean", order: 2, title: "Seconda detersione riequilibrante", recommendedSeconds: 45, instruction: "Rimuovi i residui con il detergente adatto al tuo tipo di pelle.", productExamples: morningCleanserProducts),
            SkincareStep(id: "pm_3_treat", order: 3, title: pmTreatmentTitle, recommendedSeconds: 30, instruction: pmTreatmentInstruction, productExamples: pmTreatmentProducts),
            SkincareStep(id: "pm_4_barrier", order: 4, title: "Crema barriera & recupero notturno", recommendedSeconds: 35, instruction: "Sigilla l'idratazione e proteggi la barriera cutanea durante il sonno.", productExamples: pmNightCreamProducts)
        ]

        let envNote: String
        switch environment {
        case .ufficioLuceBlu:
            envNote = "Ambiente indoor / schermi: priorità a antiossidanti al mattino e idratazione continua."
        case .esternoSole:
            envNote = "Esposizione esterna: SPF 50+ indispensabile ogni mattina e riapplicazione a metà giornata."
        case .ambienteSeccoClimatizzato:
            envNote = "Aria climatizzata: ceramidi e acido ialuronico per evitare disidratazione trans-epidermica."
        case .ambienteUmido:
            envNote = "Clima umido: texture gel-fluide leggere e detersione serale accurata."
        }

        return SkincarePlan(
            morningSteps: morningSteps,
            eveningSteps: eveningSteps,
            environmentNote: envNote
        )
    }
}
