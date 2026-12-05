# Alba — Benessere Olistico & Salute Personale

**Alba** è un'applicazione iOS nativa (iPhone, iOS 17.0+) sviluppata in **Swift** e **SwiftUI** con persistenza locale cifrata via **SwiftData**. Nasce per offrire un rifugio digitale caldo, immersivo ed emotivo in cui prendersi cura di salute clinica, movimento, alimentazione, riposo, mente, pelle, cultura e immagine personale in un unico spazio coerente.

---

## Identità Visiva, Animazioni & Gamification

### Palette Autunnale Pastello (`Theme.swift`)
Progettata con supporto completo a **Light Mode** (default caldo) e **Dark Mode** (autunnale notturno):
- **Sfondi & Superfici:** Beige crema (`#F6F1E9`), Sabbia chiara (`#EDE4D3`), Carta pergamena (`#FAF7F2`).
- **Accenti Natura:** Verde salvia pastello (`#8FA98F`), Verde muschio tenue (`#6B846B`).
- **Accenti Calore & Testi:** Marrone nocciola morbido (`#A68A73`), Terracotta polverosa (`#C88A70`), Cacao caldo (`#3E322B`).
- **Stati Semantici Armonizzati:** Verde oliva per valori ottimali, Ocra dorata per attenzione, Terracotta intenso per valori fuori norma.

### Esperienza Sensoriale
- Animazioni fisiche SwiftUI (`.spring(response:dampingFraction:)`) e transizioni `matchedGeometryEffect`.
- Feedback aptico contestuale (`UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`, `CoreHaptics`) per completamento routine, crescita dell'albero, salvataggio referti e navigazione.
- Tipografia editoriale: **Serif** (`.serif`) per titoli, citazioni e report, **Rounded** (`.rounded`) per metriche e timer, **Sans-serif** per la lettura quotidiana.
- Tab Bar flottante personalizzata con effetto vetro satinato caldo e Hub modulari.

### L'Albero del Benessere
Al centro della Home e di una vista immersiva dedicata, un albero interattivo animato in SwiftUI (`TimelineView` + `Canvas` + curve di Bézier):
- **7 Stadi di crescita:** Seme → Germoglio → Piantina → Giovane Albero → Chioma Rigogliosa → Fioritura → Albero con Frutti.
- **Meccanica non punitiva:** ogni gesto nelle stanze dell'app genera linfa; se un giorno ci si ferma, l'albero non muore ma entra in un dolce **riposo autunnale**.

---

## Moduli Funzionali (A–K)

- **A · Profilo & Parametri Antropometrici:** sesso biologico (Uomo/Donna), età, altezza, peso, circonferenze (vita, fianchi, braccia, cosce), massa grassa/magra %, target ideali personalizzabili, grafici Swift Charts e calcolo automatico di BMI, BMR (Mifflin-St Jeor), TDEE e WHR.
- **B · Esami Ematochimici & Parametri Vitali:** archivio referti con inserimento manuale, importazione **PDF** e **scansione foto (`Vision` OCR)** + parser automatico; storico grafico per **Pressione arteriosa**, **$SpO_2$** e **Frequenza cardiaca**; classificazione obbligatoria in **9 aree cliniche** (*Salute cardiovascolare, Metabolismo e zuccheri, Tiroide, Equilibrio ormonale, Energia e nutrienti, Salute del fegato, Sangue ed ematologia, Sistema immunitario, Reni e funzione renale*) con range differenziati Uomo/Donna e suggerimenti pratici con esempi reali di alimenti e prodotti.
- **C · Attività Quotidiana & Diario Alimentare Smart:** passi e distanza (`HealthKit` + inserimento manuale), foto piatti con riconoscimento AI (offline locale o API configurabile) o catalogo italiano, anelli/barre animate per **Kcal, Carboidrati, Proteine, Grassi, Fibre e porzioni di Verdure**, feedback immediato vs fabbisogno e alternative concrete con marche reali.
- **D · Attività Fisica & Micro-Workout (6–8 minuti):** motore di raccomandazione basato sui parametri antropometrici, libreria di sessioni brevi (**Yoga, Pilates, Mobilità, Tonificazione dolce, Cardio dolce**) senza attrezzi complessi, player interattivo strutturato in **Riscaldamento → Esercizi e Pause → Defaticamento** con guida animata, voce coach opzionale e supporto video.
- **E · Meditazione & Benessere Psicologico:** meditazioni guidate con animazione respiro sincronizzata, soundscape procedurali offline (`AVAudioEngine`) e sintesi vocale (`AVSpeechSynthesizer`); Diario Emotivo con selettore mood e riflessione empatica orientativa basata sullo storico recente.
- **F · Skincare Routine Personalizzata:** profilazione tipo pelle, ambiente di lavoro e sensibilità dermatologiche; generazione guidata passo-passo **Mattina / Sera** con timer, note applicative ed esempi reali di brand cosmetici.
- **G · Sonno & Fase REM:** sincronizzazione `HealthKit` o inserimento manuale con focus dedicato alla **fase REM**, sleep score, grafico fasi impilate a 7 giorni e correlazione tra ore dormite e umore.
- **H · Calendario Medico:** agenda mensile per visite specialistiche, esami e terapie con note di preparazione, allegati cifrati e notifiche locali (`UNUserNotificationCenter`).
- **I · Apprendimento & Cultura:** pillole editoriali di lettura (3–5 min) su Attualità, Scienza, Arte, Letteratura e Cultura generale salvabili nei preferiti, più supporto a **feed RSS** personalizzabili.
- **J · Immagine Personale & Outfit:** diario look con foto, mood, contesto, stagione e spunti di stile con palette cromatiche e brand reali.
- **K · Protocollo Settimanale PDF (Domenica Mattina):** aggregazione cross-modulo con notifica settimanale dedicata ogni domenica mattina, generazione immediata, esportazione in **PDF A4 impaginato** (`UIGraphicsPDFRenderer` / `PDFKit`), archivio storico e condivisione tramite `ShareLink`.

---

## Architettura & Struttura del Progetto

Architettura **MVVM + Clean Architecture** organizzata per responsabilità:

```text
Alba/
├── Alba/
│   ├── App/              # Entry point, SwiftData ModelContainer protetto, Router
│   ├── DesignSystem/     # Theme.swift, Componenti UI, TabBar flottante, Albero Canvas
│   ├── Models/           # Modelli @Model SwiftData & Enum di dominio
│   ├── Core/             # Motori puri (Calcoli, Lab 9 aree, OCR Parser, Skincare, Report)
│   ├── Services/         # HealthKit, Vision OCR, Biometria, Notifiche, Audio, PDF, AI, DemoSeeder
│   ├── Features/         # Schermate A–K, Onboarding, Home, Hub e Impostazioni
│   ├── Assets.xcassets/  # AppIcon, AccentColor, LaunchBackground
│   ├── Info.plist
│   └── Alba.entitlements
├── AlbaTests/            # Unit test XCTest su calcoli, esami, albero, workout, skincare e PDF
└── scripts/              # Generatore deterministico .xcodeproj e AppIcon
```

---

## Apertura in Xcode, Build & Test

1. Clona il repository e posizionati nella cartella del progetto:
   ```bash
   git clone https://github.com/Perruzz/Alba.git
   cd Alba
   ```
2. Apri `Alba.xcodeproj` in Xcode 16+:
   ```bash
   open Alba.xcodeproj
   ```
   *(Se aggiungi o rimuovi file Swift, puoi rigenerare il `.xcodeproj` eseguendo `python3 scripts/generate_xcodeproj.py`.)*
3. Seleziona uno schema iPhone Simulator (iOS 17.0+) ed esegui **Run (`⌘R`)** o **Test (`⌘U`)** oppure da terminale:
   ```bash
   xcodebuild test \
     -project Alba.xcodeproj \
     -scheme Alba \
     -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
     CODE_SIGN_IDENTITY="-"
   ```

### Configurazione opzionale HealthKit & AI Remota
- **HealthKit su dispositivo reale:** in Xcode → Target `Alba` → *Signing & Capabilities*, seleziona il tuo **Apple Developer Team** per abilitare il provisioning con `Alba.entitlements`. Senza HealthKit l'app rimane pienamente utilizzabile tramite inserimento manuale.
- **API Key AI (Opzionale):** l'app funziona **100% offline** con `LocalMockAIService`. Nelle *Impostazioni* è possibile selezionare Google Gemini o OpenAI inserendo la propria API Key, che viene custodita esclusivamente nel **Keychain** iOS (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`).
- **Modalità Demo:** attivabile in Onboarding o nelle *Impostazioni* per popolare immediatamente esami completi sulle 9 aree, grafici, sonno REM, diario e un PDF settimanale di esempio.

---

## Privacy, Sicurezza & Disclaimer Medico

- **Privacy-First:** tutti i dati personali, clinici e multimediali restano esclusivamente sul dispositivo dell'utente con protezione file di sistema (`FileProtectionType.complete`) sia per il database SwiftData sia per PDF e fotografie archiviate. Nessuna telemetria o tracciamento di terze parti.
- **Protezione Biometrica:** blocco opzionale con **Face ID / Touch ID** e oscuramento automatico dell'anteprima nel task switcher iOS.
- **Disclaimer Medico:** Alba ha finalità esclusivamente informative, educative e di supporto al benessere personale; non fornisce diagnosi mediche né sostituisce il parere di un medico o specialista.
