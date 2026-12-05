import Foundation

struct StyleSuggestion: Identifiable, Sendable {
    let id: String
    let title: String
    let mood: OutfitMood
    let context: OutfitContext
    let season: Season
    let paletteHexes: [String]
    let pieces: [String]
    let brandExamples: [String]
    let psychologicalNote: String
}

enum StyleCatalog {
    static let allSuggestions: [StyleSuggestion] = [
        StyleSuggestion(
            id: "accogliente_ufficio_autunno",
            title: "Maglia in lana merino & pantalone morbido",
            mood: .accogliente,
            context: .ufficio,
            season: .autunno,
            paletteHexes: ["#F6F1E9", "#A68A73", "#8FA98F"],
            pieces: [
                "Dolcevita o girocollo morbido color avena",
                "Pantalone palazzo o chino morbido tortora/nocciola",
                "Trench leggero verde salvia o cammello",
                "Sneaker pulite in pelle crema o mocassino morbido"
            ],
            brandExamples: ["Uniqlo Merino", "COS", "Massimo Dutti", "Veja Campo"],
            psychologicalNote: "Tessuti naturali e linee fluide riducono la frizione sensoriale nelle giornate dense di impegni, comunicando calma e autorevolezza."
        ),
        StyleSuggestion(
            id: "sicuro_ufficio_inverno",
            title: "Blazer destrutturato cacao & camicia avorio",
            mood: .sicuro,
            context: .ufficio,
            season: .inverno,
            paletteHexes: ["#3E322B", "#FAF7F2", "#C88A70"],
            pieces: [
                "Blazer morbido in lana spazzolata cacao",
                "Camicia popeline avorio o maglia fine a coste",
                "Pantalone sartoriale dritto antracite o espresso",
                "Stivaletto Chelsea o stringata pulita"
            ],
            brandExamples: ["Arket", "Boggi Milano", "Max Mara Weekend", "Massimo Dutti"],
            psychologicalNote: "Una spalla definita ma comoda sostiene la postura e rafforza la sensazione di presenza e centratura."
        ),
        StyleSuggestion(
            id: "essenziale_smart_tutto",
            title: "Set in cotone organico & cardigan caldo",
            mood: .essenziale,
            context: .smartWorking,
            season: .autunno,
            paletteHexes: ["#EDE4D3", "#8FA98F", "#6F5E53"],
            pieces: [
                "T-shirt pesante in cotone organico crema",
                "Cardigan aperto sabbia o salvia",
                "Pantalone morbido in maglia o lino pesante",
                "Calze spesse in lana merino"
            ],
            brandExamples: ["Muji", "Oysho Soft", "Uniqlo U", "COS"],
            psychologicalNote: "Vestirsi con cura anche lavorando da casa segnala al cervello un confine sano tra riposo e concentrazione."
        ),
        StyleSuggestion(
            id: "creativo_tempo_libero",
            title: "Sovrapposizioni calde in velluto e denim pulito",
            mood: .creativo,
            context: .tempoLibero,
            season: .autunno,
            paletteHexes: ["#C88A70", "#6B846B", "#EDE4D3"],
            pieces: [
                "Sovracamicia in velluto a coste terracotta o oliva",
                "Maglia sottile panna a girocollo",
                "Denim dritto lavaggio naturale",
                "Sneaker retro comfort"
            ],
            brandExamples: ["Sézane", "Arket", "Levi's Vintage", "New Balance 327 / 574"],
            psychologicalNote: "Accostamenti tattili (velluto, cotone, lana) stimolano il buonumore e l'espressione personale."
        ),
        StyleSuggestion(
            id: "energico_viaggio",
            title: "Layering tecnico naturale per muoversi leggeri",
            mood: .energico,
            context: .viaggio,
            season: .primavera,
            paletteHexes: ["#8FA98F", "#FAF7F2", "#3E322B"],
            pieces: [
                "Felpa pulita in cotone spazzolato salvia",
                "Gilet o giacca antivento opaca",
                "Pantalone stretch traspirante taglio dritto",
                "Sneaker ammortizzate per camminare a lungo"
            ],
            brandExamples: ["Lululemon", "Uniqlo", "Patagonia", "New Balance 990 / On"],
            psychologicalNote: "Comfort termico e libertà di movimento invogliano a camminare di più durante gli spostamenti."
        ),
        StyleSuggestion(
            id: "sicuro_sera_cultura",
            title: "Minimalismo caldo serale in seta/lana",
            mood: .sicuro,
            context: .seraCultura,
            season: .inverno,
            paletteHexes: ["#3E322B", "#C88A70", "#FAF7F2"],
            pieces: [
                "Maglia fine in cashmere o seta color burro",
                "Cappotto lungo cammello o noce",
                "Pantalone fluido o gonna midi morbida",
                "Accessorio discreto in oro spazzolato o pelle cuoio"
            ],
            brandExamples: ["Falconeri", "COS", "Massimo Dutti", "Sézane"],
            psychologicalNote: "Toni caldi e avvolgenti valorizzano il volto e accompagnano con naturalezza mostre, cene e serate culturali."
        )
    ]

    static func match(mood: OutfitMood, context: OutfitContext, season: Season) -> [StyleSuggestion] {
        allSuggestions.sorted { lhs, rhs in
            score(lhs, mood: mood, context: context, season: season) > score(rhs, mood: mood, context: context, season: season)
        }
    }

    private static func score(_ s: StyleSuggestion, mood: OutfitMood, context: OutfitContext, season: Season) -> Int {
        var total = 0
        if s.mood == mood { total += 3 }
        if s.context == context { total += 3 }
        if s.season == season { total += 2 }
        return total
    }
}
