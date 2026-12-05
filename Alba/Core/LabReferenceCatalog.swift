import Foundation

struct LabRange: Sendable, Equatable {
    let min: Double
    let max: Double
}

struct LabMarkerDefinition: Identifiable, Sendable {
    var id: String { key }
    let key: String
    let displayName: String
    let category: LabCategory
    let unit: String
    let maleRange: LabRange
    let femaleRange: LabRange
    let ocrAliases: [String]
    let summary: String
    let lowAdvice: String
    let highAdvice: String
    let exampleProducts: [String]

    func range(for sex: BiologicalSex) -> LabRange {
        sex == .uomo ? maleRange : femaleRange
    }
}

enum LabReferenceCatalog {
    static let allMarkers: [LabMarkerDefinition] = [
        // 1. Salute cardiovascolare
        LabMarkerDefinition(
            key: "colesterolo_totale",
            displayName: "Colesterolo totale",
            category: .cardiovascolare,
            unit: "mg/dL",
            maleRange: LabRange(min: 120, max: 200),
            femaleRange: LabRange(min: 120, max: 200),
            ocrAliases: ["colesterolo totale", "total cholesterol", "colesterolo tot"],
            summary: "Indica la quota complessiva di colesterolo circolante (LDL + HDL + VLDL).",
            lowAdvice: "Valori molto bassi meritano valutazione se associati a diete troppo restrittive; inserisci grassi buoni da frutta secca e olio EVO.",
            highAdvice: "Privilegia fibre solubili (beta-glucani dell'avena), steroli vegetali, pesce azzurro e riduci grassi saturi.",
            exampleProducts: [
                "Olio Extra Vergine d'Oliva Monini Bios",
                "Fiocchi d'avena integrali Alce Nero o Quaker",
                "Latte fermentato con steroli vegetali Danacol",
                "Noci sgusciate Ventura / Noberasco"
            ]
        ),
        LabMarkerDefinition(
            key: "colesterolo_hdl",
            displayName: "Colesterolo HDL",
            category: .cardiovascolare,
            unit: "mg/dL",
            maleRange: LabRange(min: 40, max: 90),
            femaleRange: LabRange(min: 50, max: 100),
            ocrAliases: ["colesterolo hdl", "hdl cholesterol", "hdl"],
            summary: "Lipoproteina ad alta densità con funzione protettiva sulle arterie.",
            lowAdvice: "Aumenta il movimento aerobico dolce (30 min al giorno), grassi monoinsaturi e Omega-3.",
            highAdvice: "Un HDL alto è in genere protettivo; mantieni attività regolare ed equilibrio alimentare.",
            exampleProducts: [
                "Salmone selvaggio al naturale Rio Mare Natura",
                "Avocado Hass e Olio EVO Monini / De Cecco",
                "Mandorle pelate o naturali Ventura"
            ]
        ),
        LabMarkerDefinition(
            key: "colesterolo_ldl",
            displayName: "Colesterolo LDL",
            category: .cardiovascolare,
            unit: "mg/dL",
            maleRange: LabRange(min: 40, max: 115),
            femaleRange: LabRange(min: 40, max: 115),
            ocrAliases: ["colesterolo ldl", "ldl cholesterol", "ldl"],
            summary: "Principale trasportatore di colesterolo verso i tessuti; va mantenuto entro soglia.",
            lowAdvice: "Valore favorevole; mantieni varietà nutrizionale.",
            highAdvice: "Aggiungi 25–35 g di fibre al giorno, legumi, avena, tè verde e sostituisci i burri con olio EVO a crudo.",
            exampleProducts: [
                "Pasta di lenticchie rosse Barilla Legumi",
                "Tè verde biologico Pukka Supreme Matcha Green",
                "Orzo e avena in chicchi Alce Nero",
                "Integratore Omega 3 EPA/DHA Swisse"
            ]
        ),
        LabMarkerDefinition(
            key: "trigliceridi",
            displayName: "Trigliceridi",
            category: .cardiovascolare,
            unit: "mg/dL",
            maleRange: LabRange(min: 40, max: 150),
            femaleRange: LabRange(min: 40, max: 150),
            ocrAliases: ["trigliceridi", "triglycerides"],
            summary: "Riserva lipidica legata anche al metabolismo di zuccheri semplici e alcol.",
            lowAdvice: "Assicura un apporto calorico adeguato e grassi insaturi di qualità.",
            highAdvice: "Riduci zuccheri aggiunti, bevande zuccherate e farine raffinate; integra pesce azzurro e camminate post-pasto.",
            exampleProducts: [
                "Sgombro al naturale Angelo Parodi / Rio Mare",
                "Semi di chia biologici Probios",
                "Pane integrale di segale Pema"
            ]
        ),
        LabMarkerDefinition(
            key: "omocisteina",
            displayName: "Omocisteina",
            category: .cardiovascolare,
            unit: "µmol/L",
            maleRange: LabRange(min: 5, max: 13),
            femaleRange: LabRange(min: 4.5, max: 11),
            ocrAliases: ["omocisteina", "homocysteine"],
            summary: "Amminoacido legato al metabolismo dei folati e delle vitamine B6/B12.",
            lowAdvice: "Valore nella parte bassa: in genere non clinicamente rilevante se l'apporto proteico è corretto.",
            highAdvice: "Arricchisci la tavola con verdure a foglia verde scuro, legumi e verifica folati e B12.",
            exampleProducts: [
                "Spinacino fresco e cicoria biologica Almaverde Bio",
                "Complesso Vitaminico B Solgar B-Complex",
                "Ceci cotti al vapore Valfrutta"
            ]
        ),

        // 2. Metabolismo e zuccheri
        LabMarkerDefinition(
            key: "glicemia",
            displayName: "Glicemia a digiuno",
            category: .metabolismoZuccheri,
            unit: "mg/dL",
            maleRange: LabRange(min: 70, max: 99),
            femaleRange: LabRange(min: 70, max: 99),
            ocrAliases: ["glicemia", "glucosio", "glucose"],
            summary: "Concentrazione di glucosio nel sangue al mattino a digiuno.",
            lowAdvice: "Evita digiuni prolungati non seguiti; abbina carboidrati complessi a proteine e grassi buoni.",
            highAdvice: "Inizia i pasti con verdura cruda, preferisci cereali integrali in chicco e fai 10 minuti di camminata dopo i pasti.",
            exampleProducts: [
                "Yogurt greco 0% o 2% Fage Total con noci Ventura",
                "Riso Venere o Basmati integrale Scotti",
                "Pane di segale integrale Pema",
                "Cioccolato fondente 85% Lindt Excellence"
            ]
        ),
        LabMarkerDefinition(
            key: "hba1c",
            displayName: "Emoglobina glicata (HbA1c)",
            category: .metabolismoZuccheri,
            unit: "%",
            maleRange: LabRange(min: 4.2, max: 5.6),
            femaleRange: LabRange(min: 4.2, max: 5.6),
            ocrAliases: ["emoglobina glicata", "hba1c", "glicata"],
            summary: "Media glicemica degli ultimi 2–3 mesi.",
            lowAdvice: "Verifica con il medico se presente anemia o episodi ipoglicemici.",
            highAdvice: "Bilancia il carico glicemico dei pasti con fibre, legumi e micro-workout costanti.",
            exampleProducts: [
                "Farina d'orzo o avena Alce Nero",
                "Cannella di Ceylon biologica Sonnentor",
                "Mix di semi e legumi Pedon"
            ]
        ),
        LabMarkerDefinition(
            key: "insulina",
            displayName: "Insulina basale",
            category: .metabolismoZuccheri,
            unit: "µU/mL",
            maleRange: LabRange(min: 2.5, max: 14),
            femaleRange: LabRange(min: 2.5, max: 13),
            ocrAliases: ["insulina", "insulin"],
            summary: "Ormone che regola l'ingresso del glucosio nelle cellule.",
            lowAdvice: "Mantieni pasti regolari e completi.",
            highAdvice: "Cura la sensibilità insulinica con allenamento di tonificazione dolce, sonno 7–8h e riduzione degli spuntini zuccherini.",
            exampleProducts: [
                "Kefir naturale Milk / Mila",
                "Tè verde Bancha o Sencha Twinings / Pukka",
                "Mandorle con pelle Noberasco"
            ]
        ),

        // 3. Tiroide
        LabMarkerDefinition(
            key: "tsh",
            displayName: "TSH riflesso",
            category: .tiroide,
            unit: "mUI/L",
            maleRange: LabRange(min: 0.4, max: 4.0),
            femaleRange: LabRange(min: 0.4, max: 4.0),
            ocrAliases: ["tsh", "tireotropina"],
            summary: "Ormone ipofisario che coordina l'attività della tiroide.",
            lowAdvice: "Un TSH basso può indicare iperattività tiroidea o eccesso di terapia: confrontati con il tuo endocrinologo.",
            highAdvice: "Un TSH sopra soglia richiede valutazione medica (FT3/FT4/anticorpi); cura sonno, selenio e apporto iodico moderato.",
            exampleProducts: [
                "Noci del Brasile biologiche (ricche di selenio) Rapunzel",
                "Sale marino iodato fine Gemma di Mare",
                "Pesce bianco al vapore e uova biologiche Le Naturelle"
            ]
        ),
        LabMarkerDefinition(
            key: "ft3",
            displayName: "FT3 (Triiodotironina libera)",
            category: .tiroide,
            unit: "pg/mL",
            maleRange: LabRange(min: 2.2, max: 4.2),
            femaleRange: LabRange(min: 2.0, max: 4.0),
            ocrAliases: ["ft3", "triiodotironina libera", "t3 libera"],
            summary: "Forma attiva dell'ormone tiroideo che regola metabolismo ed energia.",
            lowAdvice: "Evita tagli calorici eccessivi; assicura selenio, zinco e carboidrati complessi adeguati.",
            highAdvice: "Confrontati con il medico e modera stimolanti come caffeina in eccesso.",
            exampleProducts: [
                "Semi di zucca decorticati Ventura",
                "Fiocchi d'avena e grano saraceno Probios",
                "Tisana rilassante melissa e camomilla Bonomelli"
            ]
        ),
        LabMarkerDefinition(
            key: "ft4",
            displayName: "FT4 (Tiroxina libera)",
            category: .tiroide,
            unit: "ng/dL",
            maleRange: LabRange(min: 0.8, max: 1.7),
            femaleRange: LabRange(min: 0.8, max: 1.7),
            ocrAliases: ["ft4", "tiroxina libera", "t4 libera"],
            summary: "Quota libera di tiroxina circolante prodotta dalla tiroide.",
            lowAdvice: "Monitora con il medico insieme al TSH; cura apporto proteico e micronutrienti.",
            highAdvice: "Rivaluta con il medico l'eventuale dosaggio e riduci fattori di stress acuto.",
            exampleProducts: [
                "Merluzzo nordico e alghe wakame in modica quantità",
                "Uova biologiche da allevamento a terra Le Naturelle"
            ]
        ),

        // 4. Equilibrio ormonale
        LabMarkerDefinition(
            key: "cortisolo",
            displayName: "Cortisolo mattutino",
            category: .equilibrioOrmonale,
            unit: "µg/dL",
            maleRange: LabRange(min: 6.0, max: 19.5),
            femaleRange: LabRange(min: 5.5, max: 19.0),
            ocrAliases: ["cortisolo", "cortisol"],
            summary: "Ormone del ritmo circadiano e della risposta allo stress.",
            lowAdvice: "Cura la regolarità del risveglio con luce naturale entro 20 minuti e colazione proteica.",
            highAdvice: "Inserisci 6–10 minuti di respirazione lenta serale, riduci caffeina dopo le 14 e proteggi il sonno profondo.",
            exampleProducts: [
                "Infuso camomilla e passiflora Pukka Night Time",
                "Magnesio Supremo Natural Point",
                "Cioccolato fondente 85% Lindt"
            ]
        ),
        LabMarkerDefinition(
            key: "testosterone_estradiolo",
            displayName: "Testosterone / Estradiolo",
            category: .equilibrioOrmonale,
            unit: "ng/mL (U) · pg/mL (D)",
            maleRange: LabRange(min: 3.0, max: 8.5),
            femaleRange: LabRange(min: 30.0, max: 350.0),
            ocrAliases: ["testosterone", "estradiolo", "17-beta estradiolo", "estradiol"],
            summary: "Principale riferimento gonadico differenziato (Testosterone nell'uomo, Estradiolo nella donna).",
            lowAdvice: "Supporta il tono ormonale con sonno ristoratore, grassi buoni, zinco e allenamento di resistenza dolce.",
            highAdvice: "Valuta fase del ciclo/orario prelievo e confrontati con lo specialista; cura la salute epatica e le fibre.",
            exampleProducts: [
                "Semi di zucca e anacardi Ventura",
                "Olio EVO biologico Monini Bios",
                "Crucifere (broccoli, cavolfiori) Almaverde Bio"
            ]
        ),
        LabMarkerDefinition(
            key: "prolattina",
            displayName: "Prolattina",
            category: .equilibrioOrmonale,
            unit: "ng/mL",
            maleRange: LabRange(min: 3.0, max: 15.0),
            femaleRange: LabRange(min: 4.5, max: 23.0),
            ocrAliases: ["prolattina", "prolactin"],
            summary: "Ormone ipofisario sensibile a sonno, stress e ritmo circadiano.",
            lowAdvice: "Generalmente privo di rilievo clinico isolato.",
            highAdvice: "Ripeti il prelievo a riposo dopo almeno 2 ore dal risveglio e riduci lo stress acuto.",
            exampleProducts: [
                "Infuso rilassante valeriana/tiglio Pompadour",
                "Ceci e semi di girasole (fonte B6) Alce Nero"
            ]
        ),
        LabMarkerDefinition(
            key: "dhea_s",
            displayName: "DHEA-S",
            category: .equilibrioOrmonale,
            unit: "µg/dL",
            maleRange: LabRange(min: 120, max: 420),
            femaleRange: LabRange(min: 65, max: 340),
            ocrAliases: ["dhea-s", "dheas", "deidroepiandrosterone"],
            summary: "Precursore ormonale surrenalico legato a vitalità e risposta allo stress.",
            lowAdvice: "Riposo adeguato, gestione del carico mentale e attività fisica moderata favoriscono il recupero.",
            highAdvice: "Parlane con il medico per inquadramento endocrino; mantieni glicemia stabile.",
            exampleProducts: [
                "Avocado e frutta secca mista Noberasco",
                "Yogurt greco Fage Total con mirtilli freschi"
            ]
        ),

        // 5. Energia e nutrienti
        LabMarkerDefinition(
            key: "vitamina_d",
            displayName: "Vitamina D (25-OH)",
            category: .energiaNutrienti,
            unit: "ng/mL",
            maleRange: LabRange(min: 30, max: 80),
            femaleRange: LabRange(min: 30, max: 80),
            ocrAliases: ["vitamina d", "25-oh", "colecalciferolo", "25(oh)d"],
            summary: "Pro-ormone essenziale per ossa, tono muscolare, umore e sistema immunitario.",
            lowAdvice: "Esposizione solare sicura 15 min al giorno su braccia/viso, pesce grasso e valutazione di integrazione D3 con il medico.",
            highAdvice: "Riduci eventuale integrazione eccessiva e confrontati con il medico.",
            exampleProducts: [
                "Vitamina D3 2000 UI Solgar o IBSA FilmTec",
                "Salmone al naturale Rio Mare / Sgombro",
                "Uova biologiche Le Naturelle"
            ]
        ),
        LabMarkerDefinition(
            key: "vitamina_b12",
            displayName: "Vitamina B12",
            category: .energiaNutrienti,
            unit: "pg/mL",
            maleRange: LabRange(min: 250, max: 900),
            femaleRange: LabRange(min: 250, max: 900),
            ocrAliases: ["vitamina b12", "b12", "cobalamina"],
            summary: "Fondamentale per energia nervosa, concentrazione e formazione dei globuli rossi.",
            lowAdvice: "Se segui un'alimentazione vegetariana/vegana o hai ridotto assorbimento, valuta cianocobalamina/metilcobalamina con il medico.",
            highAdvice: "Spesso legato a integratori recenti; confrontati con il medico se non assumi supplementi.",
            exampleProducts: [
                "Latte di soia o avena fortificato B12 Alpro / Oatly",
                "Vitamina B12 sublinguale Solgar",
                "Vongole, sgombro e latticini freschi Granarolo"
            ]
        ),
        LabMarkerDefinition(
            key: "folati",
            displayName: "Folati (Acido folico)",
            category: .energiaNutrienti,
            unit: "ng/mL",
            maleRange: LabRange(min: 4.5, max: 19.0),
            femaleRange: LabRange(min: 5.0, max: 20.0),
            ocrAliases: ["folati", "acido folico", "folate"],
            summary: "Vitamina B9 indispensabile per sintesi cellulare ed equilibrio cardiovascolare.",
            lowAdvice: "Consuma quotidianamente verdure verdi crude o cotte a vapore e legumi.",
            highAdvice: "Generalmente innocuo se da dieta; modula eventuali multivitaminici.",
            exampleProducts: [
                "Insalata valeriana e spinacino Bonduelle",
                "Lenticchie biologiche Alce Nero",
                "Asparagi e broccoli freschi"
            ]
        ),
        LabMarkerDefinition(
            key: "ferritina",
            displayName: "Ferritina",
            category: .energiaNutrienti,
            unit: "ng/mL",
            maleRange: LabRange(min: 30, max: 300),
            femaleRange: LabRange(min: 20, max: 160),
            ocrAliases: ["ferritina", "ferritin"],
            summary: "Indica le riserve profonde di ferro dell'organismo.",
            lowAdvice: "Abbina alimenti ricchi di ferro a vitamina C (succo di limone o kiwi) e tieni tè/caffè lontani dai pasti.",
            highAdvice: "Può salire per infiammazione o accumulo: valutala insieme a PCR e sideremia con il medico.",
            exampleProducts: [
                "SiderAL Forte (ferro sucrosomiale, su consiglio medico)",
                "Lenticchie e ceci con limone fresco di Sicilia",
                "Kiwi Zespri SunGold (ricco di Vitamina C)"
            ]
        ),
        LabMarkerDefinition(
            key: "sideremia",
            displayName: "Sideremia (Ferro sierico)",
            category: .energiaNutrienti,
            unit: "µg/dL",
            maleRange: LabRange(min: 65, max: 170),
            femaleRange: LabRange(min: 50, max: 155),
            ocrAliases: ["sideremia", "ferro sierico", "iron"],
            summary: "Quota di ferro circolante legata alla transferrina.",
            lowAdvice: "Integra fonti biodisponibili e vitamina C ai pasti principali.",
            highAdvice: "Evita integratori non necessari e rivaluta a digiuno.",
            exampleProducts: [
                "Fiocchi d'avena con semi di zucca Ventura",
                "Bresaola della Valtellina Rigamonti (uso moderato)"
            ]
        ),
        LabMarkerDefinition(
            key: "magnesio",
            displayName: "Magnesio sierico",
            category: .energiaNutrienti,
            unit: "mg/dL",
            maleRange: LabRange(min: 1.7, max: 2.5),
            femaleRange: LabRange(min: 1.7, max: 2.5),
            ocrAliases: ["magnesio", "magnesium"],
            summary: "Minerale chiave per rilassamento muscolare, qualità del sonno e tono energetico.",
            lowAdvice: "Inserisci mandorle, cacao amaro, acqua mineralizzata e cereali integrali.",
            highAdvice: "Verifica funzione renale e sospendi integratori di magnesio se in eccesso.",
            exampleProducts: [
                "Magnesio Supremo Natural Point (sera)",
                "Mandorle e nocciole tostate Ventura",
                "Cacao amaro Perugina / Cioccolato Lindt 85%"
            ]
        ),

        // 6. Salute del fegato
        LabMarkerDefinition(
            key: "ast_got",
            displayName: "AST / GOT",
            category: .saluteFegato,
            unit: "U/L",
            maleRange: LabRange(min: 10, max: 40),
            femaleRange: LabRange(min: 9, max: 32),
            ocrAliases: ["ast", "got", "aspartato aminotransferasi"],
            summary: "Enzima epatico e muscolare (può salire anche dopo sforzi intensi).",
            lowAdvice: "Valore fisiologico.",
            highAdvice: "Evita alcol, riduci zuccheri semplici e ripeti lontano da allenamenti molto intensi.",
            exampleProducts: [
                "Infuso carciofo e tarassaco Aboca / Yogi Tea",
                "Carciofi freschi e radicchio rosso di Treviso",
                "Acqua oligominerale Lauretana"
            ]
        ),
        LabMarkerDefinition(
            key: "alt_gpt",
            displayName: "ALT / GPT",
            category: .saluteFegato,
            unit: "U/L",
            maleRange: LabRange(min: 10, max: 45),
            femaleRange: LabRange(min: 8, max: 34),
            ocrAliases: ["alt", "gpt", "alanina aminotransferasi"],
            summary: "Enzima più specifico della salute epatocellulare.",
            lowAdvice: "Valore fisiologico.",
            highAdvice: "Alleggerisci i pasti serali, evita fritture/alcolici e cura movimento aerobico leggero.",
            exampleProducts: [
                "Tisana al cardo mariano Pukka Cleanse",
                "Olio EVO Monini Bios a crudo",
                "Verdure amare (cicoria, rucola, catalogna)"
            ]
        ),
        LabMarkerDefinition(
            key: "gamma_gt",
            displayName: "Gamma-GT",
            category: .saluteFegato,
            unit: "U/L",
            maleRange: LabRange(min: 8, max: 55),
            femaleRange: LabRange(min: 6, max: 38),
            ocrAliases: ["gamma-gt", "gamma gt", "ggt"],
            summary: "Sensibile a vie biliari, alcol e stress ossidativo epatico.",
            lowAdvice: "Valore ottimale.",
            highAdvice: "Sospendi alcolici per almeno 3–4 settimane e prediligi cucina semplice a vapore o al forno.",
            exampleProducts: [
                "Broccoli e cavolo riccio al vapore",
                "Acqua con limone fresco al mattino"
            ]
        ),
        LabMarkerDefinition(
            key: "bilirubina_totale",
            displayName: "Bilirubina totale",
            category: .saluteFegato,
            unit: "mg/dL",
            maleRange: LabRange(min: 0.2, max: 1.2),
            femaleRange: LabRange(min: 0.2, max: 1.1),
            ocrAliases: ["bilirubina totale", "bilirubina", "bilirubin"],
            summary: "Pigmento derivato dal ricambio dell'emoglobina.",
            lowAdvice: "Valore nella norma.",
            highAdvice: "Una lieve elevazione isolata (es. Gilbert) può accentuarsi con digiuno e disidratazione: bevi regolarmente e non saltare i pasti.",
            exampleProducts: [
                "Acqua minerale naturale Sant'Anna / Lauretana",
                "Pasti regolari con cereali integrali Rummo"
            ]
        ),

        // 7. Sangue ed ematologia
        LabMarkerDefinition(
            key: "emoglobina",
            displayName: "Emoglobina (Hb)",
            category: .sangueEmatologia,
            unit: "g/dL",
            maleRange: LabRange(min: 13.5, max: 17.5),
            femaleRange: LabRange(min: 12.0, max: 15.8),
            ocrAliases: ["emoglobina", "hemoglobin", "hgb", "hb"],
            summary: "Proteina dei globuli rossi che trasporta ossigeno ai tessuti.",
            lowAdvice: "Approfondisci ferritina, B12 e folati con il medico; cura proteine e vitamina C nei pasti.",
            highAdvice: "Mantieni un'ottima idratazione e valuta con il medico l'ematocrito.",
            exampleProducts: [
                "Legumi misti Alce Nero con succo di limone",
                "Yogurt greco Fage e fiocchi d'avena",
                "Acqua Rocchetta / Sant'Anna"
            ]
        ),
        LabMarkerDefinition(
            key: "globuli_rossi",
            displayName: "Globuli rossi (RBC)",
            category: .sangueEmatologia,
            unit: "10^6/µL",
            maleRange: LabRange(min: 4.5, max: 5.9),
            femaleRange: LabRange(min: 4.0, max: 5.2),
            ocrAliases: ["globuli rossi", "eritrociti", "rbc"],
            summary: "Conta degli eritrociti circolanti.",
            lowAdvice: "Supporta l'ematopoiesi con ferro, folati e B12 previa indicazione medica.",
            highAdvice: "Cura l'idratazione e confrontati con il medico curante.",
            exampleProducts: [
                "Spinaci freschi, lenticchie Pedon e agrumi di stagione"
            ]
        ),
        LabMarkerDefinition(
            key: "globuli_bianchi",
            displayName: "Globuli bianchi (WBC)",
            category: .sangueEmatologia,
            unit: "10^3/µL",
            maleRange: LabRange(min: 4.0, max: 10.5),
            femaleRange: LabRange(min: 4.0, max: 10.5),
            ocrAliases: ["globuli bianchi", "leucociti", "wbc"],
            summary: "Cellule di difesa del sistema immunitario.",
            lowAdvice: "Monitora con il medico; cura riposo, apporto proteico e zinco.",
            highAdvice: "Può riflettere un'infezione recente o stress infiammatorio: confrontati con il medico.",
            exampleProducts: [
                "Kefir naturale Mila",
                "Kiwi e arance rosse ricche di vitamina C"
            ]
        ),
        LabMarkerDefinition(
            key: "piastrine",
            displayName: "Piastrine (PLT)",
            category: .sangueEmatologia,
            unit: "10^3/µL",
            maleRange: LabRange(min: 150, max: 400),
            femaleRange: LabRange(min: 150, max: 420),
            ocrAliases: ["piastrine", "platelets", "plt"],
            summary: "Elementi fondamentali per la coagulazione fisiologica.",
            lowAdvice: "Se persistentemente basse rivolgiti subito al medico per approfondimento.",
            highAdvice: "Valuta con il medico in rapporto a ferritina e indici infiammatori.",
            exampleProducts: [
                "Frutta rossa fresca (melograno, mirtilli) e verdure verdi"
            ]
        ),

        // 8. Sistema immunitario
        LabMarkerDefinition(
            key: "pcr",
            displayName: "Proteina C Reattiva (PCR)",
            category: .sistemaImmunitario,
            unit: "mg/L",
            maleRange: LabRange(min: 0.0, max: 5.0),
            femaleRange: LabRange(min: 0.0, max: 5.0),
            ocrAliases: ["pcr", "proteina c reattiva", "crp"],
            summary: "Marcatore sensibile di infiammazione acuta o cronica di basso grado.",
            lowAdvice: "Ottimo segnale di calma infiammatoria.",
            highAdvice: "Favorisci alimenti antinfiammatori (Omega-3, olio EVO, frutti di bosco, curcuma) e riposo; valuta col medico eventuali focolai.",
            exampleProducts: [
                "Olio Extra Vergine d'Oliva Monini Bios",
                "Mirtilli e lamponi freschi",
                "Curcuma e zenzero biologici Sonnentor / Pukka"
            ]
        ),
        LabMarkerDefinition(
            key: "ves",
            displayName: "VES",
            category: .sistemaImmunitario,
            unit: "mm/h",
            maleRange: LabRange(min: 1, max: 15),
            femaleRange: LabRange(min: 2, max: 20),
            ocrAliases: ["ves", "velocita di eritrosedimentazione"],
            summary: "Indice aspecifico di risposta infiammatoria.",
            lowAdvice: "Valore nella norma.",
            highAdvice: "Interpreta sempre insieme a PCR ed emocromo con il medico.",
            exampleProducts: [
                "Salmone al naturale Rio Mare",
                "Tè verde biologico Pukka"
            ]
        ),
        LabMarkerDefinition(
            key: "neutrofili_pct",
            displayName: "Neutrofili (Formula)",
            category: .sistemaImmunitario,
            unit: "%",
            maleRange: LabRange(min: 40, max: 72),
            femaleRange: LabRange(min: 40, max: 72),
            ocrAliases: ["neutrofili", "neutrophils"],
            summary: "Prima linea di risposta immunitaria innata.",
            lowAdvice: "Confrontati con il medico se inferiore ai limiti.",
            highAdvice: "Spesso legato a risposta acuta o stress fisiologico: monitora con il curante.",
            exampleProducts: [
                "Yogurt probiotico o Kefir naturale",
                "Zuppa di legumi e cereali Alce Nero"
            ]
        ),

        // 9. Reni e funzione renale
        LabMarkerDefinition(
            key: "creatinina",
            displayName: "Creatinina",
            category: .reniFunzioneRenale,
            unit: "mg/dL",
            maleRange: LabRange(min: 0.70, max: 1.25),
            femaleRange: LabRange(min: 0.55, max: 1.05),
            ocrAliases: ["creatinina", "creatinine"],
            summary: "Prodotto del metabolismo muscolare filtrato dai reni (più alta in chi ha molta massa muscolare).",
            lowAdvice: "Mantieni un adeguato apporto proteico e movimento tonificante.",
            highAdvice: "Idratati con regolarità durante tutta la giornata, modera l'eccesso di proteine e confrontati con il medico.",
            exampleProducts: [
                "Acqua oligominerale a basso residuo fisso Lauretana / Sant'Anna",
                "Finocchi, zucchine e cetrioli freschi"
            ]
        ),
        LabMarkerDefinition(
            key: "egfr",
            displayName: "eGFR (Filtrato glomerulare)",
            category: .reniFunzioneRenale,
            unit: "mL/min/1.73m²",
            maleRange: LabRange(min: 90, max: 140),
            femaleRange: LabRange(min: 90, max: 140),
            ocrAliases: ["egfr", "filtrato glomerulare", "gfr"],
            summary: "Stima la capacità di filtrazione renale in base a creatinina, età e sesso.",
            lowAdvice: "Sotto 90 o soprattutto sotto 60 è fondamentale condividere il dato con il medico curante e curare pressione arteriosa e idratazione.",
            highAdvice: "Funzione di filtrazione ottimale.",
            exampleProducts: [
                "Acqua Sant'Anna / Levissima",
                "Olio EVO e verdure di stagione a basso contenuto di sodio"
            ]
        ),
        LabMarkerDefinition(
            key: "azotemia",
            displayName: "Azotemia (Urea)",
            category: .reniFunzioneRenale,
            unit: "mg/dL",
            maleRange: LabRange(min: 15, max: 50),
            femaleRange: LabRange(min: 12, max: 45),
            ocrAliases: ["azotemia", "urea", "bun"],
            summary: "Riflette il metabolismo delle proteine e lo stato di idratazione.",
            lowAdvice: "Verifica che l'apporto proteico giornaliero sia sufficiente.",
            highAdvice: "Aumenta l'acqua distribuita nella giornata e bilancia proteine animali con proteine vegetali.",
            exampleProducts: [
                "Acqua Lauretana + tisana alla malva Bonomelli",
                "Hummus di ceci biologico"
            ]
        ),
        LabMarkerDefinition(
            key: "acido_urico",
            displayName: "Acido urico",
            category: .reniFunzioneRenale,
            unit: "mg/dL",
            maleRange: LabRange(min: 3.4, max: 7.0),
            femaleRange: LabRange(min: 2.4, max: 5.8),
            ocrAliases: ["acido urico", "uricemia", "uric acid"],
            summary: "Deriva dal metabolismo delle purine; sensibile a fruttosio, alcol e idratazione.",
            lowAdvice: "Generalmente non preoccupante se asintomatico.",
            highAdvice: "Bevi almeno 2 litri d'acqua al giorno, limita birra, fruttosio liquido, frattaglie e aggiungi ciliegie/vitamina C.",
            exampleProducts: [
                "Acqua alcalina o leggera Rocchetta / Sant'Anna",
                "Ciliegie o succo puro di amarena senza zuccheri aggiunti",
                "Yogurt bianco naturale Granarolo"
            ]
        )
    ]

    static func marker(forKey key: String) -> LabMarkerDefinition? {
        allMarkers.first { $0.key == key }
    }

    static func markers(in category: LabCategory) -> [LabMarkerDefinition] {
        allMarkers.filter { $0.category == category }
    }

    static func evaluate(markerKey: String, value: Double, sex: BiologicalSex) -> LabValueStatus {
        guard let def = marker(forKey: markerKey) else { return .optimal }
        let range = def.range(for: sex)
        let span = max(0.0001, range.max - range.min)
        let margin = span * 0.08

        if value < range.min { return .low }
        if value > range.max { return .high }
        if value <= range.min + margin && range.min > 0 { return .borderlineLow }
        if value >= range.max - margin { return .borderlineHigh }
        return .optimal
    }

    static func advice(for markerKey: String, status: LabValueStatus) -> String {
        guard let def = marker(forKey: markerKey) else { return "" }
        switch status {
        case .optimal:
            return "Valore in pieno equilibrio. Continua con le tue abitudini quotidiane."
        case .low, .borderlineLow:
            return def.lowAdvice
        case .high, .borderlineHigh:
            return def.highAdvice
        }
    }
}
