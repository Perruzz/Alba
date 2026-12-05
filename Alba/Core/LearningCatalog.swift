import Foundation

struct SeedArticle {
    let slug: String
    let title: String
    let subtitle: String
    let category: ArticleCategory
    let readingMinutes: Int
    let sourceName: String
    let paragraphs: [String]
    let keyTakeaway: String
}

enum LearningCatalog {
    static let seedArticles: [SeedArticle] = [
        SeedArticle(
            slug: "ritmo-circadiano-luce-mattino",
            title: "Perché i primi 20 minuti di luce cambiano l'intera giornata",
            subtitle: "Cronobiologia pratica: come la luce naturale orchestra cortisolo, umore e fase REM",
            category: .scienza,
            readingMinutes: 4,
            sourceName: "Osservatorio Cronobiologia · Alba",
            paragraphs: [
                "Negli ultimi anni la neuroscienza del ritmo circadiano ha mostrato che i nostri organi interni seguono orologi periferici sincronizzati da un regolatore centrale situato nell'ipotalamo. Il segnale più potente per tararlo non è la sveglia né il caffè, ma la luce naturale del mattino.",
                "Esporsi anche solo 10–15 minuti all'aperto entro un'ora dal risveglio — persino con cielo nuvoloso — attiva specifici fotorecettori retinici che inviano un impulso di veglia chiara e avviano un conto alla rovescia di circa 14–16 ore per il rilascio fisiologico della melatonina serale.",
                "Tradotto nella quotidianità: uscire a prendere il giornale, fare una breve passeggiata o bere la prima acqua sul balcone migliora tanto l'energia diurna quanto la profondità del sonno REM notturno."
            ],
            keyTakeaway: "Dieci minuti di luce naturale al mattino migliorano la vigilanza diurna e preparano il sonno della notte successiva."
        ),
        SeedArticle(
            slug: "arte-kintsugi-imperfezione",
            title: "L'estetica della riparazione: dal Kintsugi alla cura di sé",
            subtitle: "Cosa ci insegna l'arte giapponese dell'oro sulle fratture del tempo",
            category: .arte,
            readingMinutes: 3,
            sourceName: "Quaderni d'Arte · Alba",
            paragraphs: [
                "Nel Giappone del XV secolo nacque il Kintsugi: la pratica di riparare ceramiche spezzate con lacca naturale spolverata d'oro. Invece di nascondere la crepa sotto una vernice identica all'originale, l'artigiano la illumina rendendola parte nobile della storia dell'oggetto.",
                "Questa visione rovescia il culto contemporaneo della perfezione intatta e immutabile. Una giornata storta, un periodo di stanchezza o un obiettivo mancato non cancellano il valore del percorso costruito fino a ieri.",
                "Anche nel benessere personale, la continuità non significa rigidità: riprendere con dolcezza dopo una pausa vale molto più di una disciplina punitiva."
            ],
            keyTakeaway: "La cura autentica accoglie le pause e trasforma la fragilità in consapevolezza."
        ),
        SeedArticle(
            slug: "citta-15-minuti-attualita-urbana",
            title: "Città più lente e camminabili: la nuova geografia del benessere",
            subtitle: "Come l'urbanistica contemporanea sta ripensando tempi, verde pubblico e qualità dell'aria",
            category: .attualita,
            readingMinutes: 4,
            sourceName: "Attualità & Società · Alba",
            paragraphs: [
                "Da Parigi a Milano, fino a molte medie città europee, la pianificazione urbana sta tornando a misurare la qualità dei quartieri non in chilometri di asfalto ma in minuti a piedi verso parchi, biblioteche, botteghe e spazi di socialità.",
                "Studi di salute pubblica mostrano che vivere vicino ad aree alberate riduce significativamente lo stress percepito, incentiva il movimento spontaneo oltre i 7.000 passi quotidiani e mitiga le isole di calore estive.",
                "Scegliere percorsi alberati anche per gli spostamenti ordinari è una forma silenziosa ma potentissima di medicina preventiva."
            ],
            keyTakeaway: "Camminare in strade verdi trasforma il tragitto quotidiano in un momento di rigenerazione mentale."
        ),
        SeedArticle(
            slug: "calvino-leggerezza-lezioni-americane",
            title: "Italo Calvino e la Leggerezza come precisione, non superficialità",
            subtitle: "Rileggere la prima delle Lezioni Americane in un'epoca di rumore digitale",
            category: .letteratura,
            readingMinutes: 5,
            sourceName: "Biblioteca Minima · Alba",
            paragraphs: [
                "Quando Italo Calvino scelse la Leggerezza come prima virtù da consegnare al nuovo millennio, precisò subito che non si trattava di vaghezza o fuga dalla realtà, bensì di sottrazione di peso superfluo.",
                "Perseo riesce a vincere Medusa non fissando la pesantezza pietrificante del mondo, ma sostenendosi sui venti e guardandola riflessa nello scudo. La leggerezza nasce dallo sguardo indiretto, dalla misura e dalla chiarezza delle parole.",
                "Nel nostro quotidiano saturo di notifiche, applicare la leggerezza di Calvino significa togliere ciò che appesantisce l'attenzione per custodire poche scelte essenziali e ben curate."
            ],
            keyTakeaway: "La vera leggerezza è sottrazione intelligente del superfluo, mai disimpegno."
        ),
        SeedArticle(
            slug: "microbiota-asse-intestino-cervello",
            title: "L'asse intestino–cervello e il valore della varietà vegetale",
            subtitle: "Perché 30 diversi alimenti vegetali a settimana nutrono energia e umore",
            category: .scienza,
            readingMinutes: 4,
            sourceName: "Scienza della Nutrizione · Alba",
            paragraphs: [
                "Più che inseguire un singolo superfood miracoloso, le ricerche sul microbioma indicano che la ricchezza della flora intestinale cresce con la varietà: alternare spezie, semi, legumi, erbe aromatiche, cereali integrali e ortaggi di colori diversi.",
                "I batteri benefici fermentano le fibre prebiotiche producendo acidi grassi a catena corta come il butirrato, coinvolti nella protezione della barriera intestinale e nella modulazione dell'infiammazione sistemica.",
                "Un trucco semplice: aggiungi ogni giorno un pizzico di semi diversi o una verdura nuova al piatto abituale."
            ],
            keyTakeaway: "La varietà settimanale di fibre, spezie ed erbe aromatiche conta più di qualunque ingrediente isolato."
        ),
        SeedArticle(
            slug: "foliage-chimica-autunno",
            title: "La chimica silenziosa dell'autunno: perché le foglie cambiano colore",
            subtitle: "Clorofilla, carotenoidi e antociani dietro i toni ocra e terracotta dei boschi",
            category: .culturaGenerale,
            readingMinutes: 3,
            sourceName: "Natura & Curiosità · Alba",
            paragraphs: [
                "I colori caldi dell'autunno non compaiono all'improvviso: i pigmenti gialli e aranciati (carotenoidi) sono presenti nelle foglie per tutta l'estate, nascosti dal verde intenso della clorofilla.",
                "Quando le giornate si accorciano, l'albero ritira con estrema economia i nutrienti dalle foglie verso tronco e radici prima del riposo invernale. Scomparendo la clorofilla, emergono le sfumature dorate e ambrate; in alcune specie si sintetizzano poi gli antociani rosso-terracotta come scudo dal sole freddo.",
                "È una lezione botanica di risparmio energetico e preparazione paziente: lasciare cadere ciò che ha compiuto il suo ciclo per proteggere le radici."
            ],
            keyTakeaway: "Anche il riposo ha una sua intelligenza biologica: ritirare energia al centro per rifiorire a tempo debito."
        ),
        SeedArticle(
            slug: "morandi-natura-morta-silenzio",
            title: "Giorgio Morandi e la poesia delle cose quotidiane",
            subtitle: "Guardare bottiglie, luce polverosa e vasi bolognesi per educare lo sguardo alla calma",
            category: .arte,
            readingMinutes: 4,
            sourceName: "Quaderni d'Arte · Alba",
            paragraphs: [
                "Nel suo studio di via Fondazza a Bologna, Giorgio Morandi dipinse per decenni gli stessi oggetti semplici — bottiglie opache, brocche, ciotole — cambiando leggermente distanza, ombra e temperatura del beige e dell'ocra.",
                "Non cercava l'effetto spettacolare, ma la variazione sottile di luce che rende vivo un istante qualunque. Osservare un suo quadro rallenta istantaneamente il battito visivo.",
                "La stessa attenzione alle sfumature trasforma un pasto semplice o una passeggiata serale in un momento di presenza autentica."
            ],
            keyTakeaway: "La profondità non chiede novità continue, ma uno sguardo più attento su ciò che abbiamo vicino."
        ),
        SeedArticle(
            slug: "transizione-energetica-europea",
            title: "Reti intelligenti e accumulo: cosa sta cambiando nell'energia pulita",
            subtitle: "Uno sguardo chiaro sulle tecnologie che rendono più stabili solare ed eolico",
            category: .attualita,
            readingMinutes: 4,
            sourceName: "Attualità & Società · Alba",
            paragraphs: [
                "Il nodo principale delle fonti rinnovabili oggi non è più soltanto produrre elettricità pulita nelle ore di sole o vento, ma conservarla e distribuirla con flessibilità quando la domanda sale la sera.",
                "Batterie su scala di rete, pompaggi idroelettrici e comunità energetiche locali stanno ridisegnando il rapporto tra produzione e consumo, rendendo i territori più resilienti.",
                "Comprendere questi meccanismi aiuta a leggere il dibattito pubblico su clima e bollette con maggiore concretezza."
            ],
            keyTakeaway: "Accumulo e reti flessibili sono il ponte tecnologico tra energia rinnovabile e stabilità quotidiana."
        ),
        SeedArticle(
            slug: "seneca-brevita-della-vita",
            title: "Seneca e l'arte di non sprecare il tempo presente",
            subtitle: "Pagine sempre attuali dal De Brevitate Vitae",
            category: .letteratura,
            readingMinutes: 4,
            sourceName: "Biblioteca Minima · Alba",
            paragraphs: [
                "Duemila anni fa Seneca osservava che non abbiamo poco tempo, ma ne dissipiamo molto in occupazioni che non abbiamo scelto davvero. Difendere le proprie ore, scriveva, richiede la stessa cura con cui custodiamo i beni materiali.",
                "Tenere un breve diario la sera, anche di cinque righe, è un esercizio stoico moderno: restituisce contorno alla giornata invece di lasciarla scivolare nell'indistinto."
            ],
            keyTakeaway: "La qualità del tempo dipende da quanto scegliamo consapevolmente dove posare la nostra attenzione."
        ),
        SeedArticle(
            slug: "dieta-mediterranea-patrimonio",
            title: "La Dieta Mediterranea come stile di vita conviviale",
            subtitle: "Oltre i numeri dei nutrienti: stagionalità, olio d'oliva e ritmo dei pasti",
            category: .culturaGenerale,
            readingMinutes: 3,
            sourceName: "Cultura del Vivere · Alba",
            paragraphs: [
                "Riconosciuta dall'UNESCO come patrimonio culturale immateriale, la Dieta Mediterranea non è una tabella rigida ma un sistema di abitudini: verdura di stagione, legumi, cereali integrali, olio extra vergine a crudo, pesce azzurro e soprattutto pasti consumati senza fretta.",
                "Mangiare seduti, masticando con calma e senza schermi, migliora i segnali fisiologici di sazietà e riduce il disagio digestivo molto più di tante restrizioni."
            ],
            keyTakeaway: "Come mangiamo conta quasi quanto cosa mettiamo nel piatto."
        )
    ]
}
