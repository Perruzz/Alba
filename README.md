# Alba — Benessere Olistico & Salute Personale

**Alba** è un'applicazione iOS nativa (iPhone, iOS 17.0+) sviluppata in **Swift** e **SwiftUI** con persistenza locale cifrata via **SwiftData**. Nasce per offrire un rifugio digitale caldo, immersivo ed emotivo in cui prendersi cura di salute clinica, movimento, alimentazione, riposo, mente, pelle, cultura e immagine personale in un unico spazio coerente.

---

## Anteprima dell'App

<table>
  <tr>
    <td align="center" width="20%">
      <img src="docs/screenshots/home-tree.png" alt="Home e Albero del Benessere" width="180" /><br />
      <sub><b>Home &amp; Albero</b><br />Stadio Fioritura e sintesi</sub>
    </td>
    <td align="center" width="20%">
      <img src="docs/screenshots/labs.png" alt="Esami Ematochimici e Vitali" width="180" /><br />
      <sub><b>Esami &amp; Vitali</b><br />9 aree cliniche e OCR</sub>
    </td>
    <td align="center" width="20%">
      <img src="docs/screenshots/nutrition.png" alt="Passi e Diario Alimentare" width="180" /><br />
      <sub><b>Passi &amp; Dieta</b><br />Trend, kcal e macro</sub>
    </td>
    <td align="center" width="20%">
      <img src="docs/screenshots/skincare-or-mindfulness.png" alt="Skincare Routine Guidata" width="180" /><br />
      <sub><b>Skincare Guidata</b><br />Step AM/PM e prodotti</sub>
    </td>
    <td align="center" width="20%">
      <img src="docs/screenshots/weekly-report.png" alt="Protocollo Settimanale PDF" width="180" /><br />
      <sub><b>Protocollo PDF</b><br />Report della domenica</sub>
    </td>
  </tr>
</table>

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

### Installazione su iPhone fisico & Rinnovo Automatico Wi-Fi (Personal Team 7 giorni)

Il progetto è configurato con firma automatica (`CODE_SIGN_STYLE = Automatic`). Se usi un altro Apple ID / Team ID, rigenera il progetto con:
```bash
python3 scripts/generate_xcodeproj.py --team <TUO_TEAM_ID> --bundle-id <TUO_BUNDLE_ID>
```

Per compilare e installare via cavo da terminale (mantenendo invariati `Bundle ID` e `Team ID` per preservare sempre i dati SwiftData):
```bash
xcodebuild \
  -project Alba.xcodeproj \
  -scheme Alba \
  -configuration Debug \
  -sdk iphoneos \
  -destination 'id=<UDID_IPHONE>' \
  -allowProvisioningUpdates \
  build

xcrun devicectl device install app --device <UDID_IPHONE> <PERCORSO_ALBA_APP>
```

#### Rinnovo automatico ogni 5 giorni via Wi-Fi (macOS `LaunchAgent`)
I certificati gratuiti (*Personal Team*) scadono dopo 7 giorni. La repository include [`scripts/renew_alba_wifi.sh`](scripts/renew_alba_wifi.sh) e [`scripts/manage_autorenew.sh`](scripts/manage_autorenew.sh) per rinnovare la firma e reinstallare l'app **in-place** (senza cancellare i dati SwiftData) quando Mac e iPhone sono sulla stessa rete Wi-Fi (o collegati via cavo):

1. Crea il file locale **`~/.alba_device_config`** (non tracciato da git; usa `chmod 600 ~/.alba_device_config`):
   ```bash
   ALBA_DEVICE_UDID="<UDID_DEL_TUO_IPHONE>"       # da `xcrun devicectl list devices`
   ALBA_DEVELOPMENT_TEAM="<TUO_TEAM_ID>"
   ALBA_BUNDLE_ID="com.perruzz.alba"
   ALBA_PROJECT_DIR="$HOME/Desktop/Alba"
   ALBA_MIN_RENEW_DAYS=5
   ```
2. Installa e attiva il `LaunchAgent` (`~/Library/LaunchAgents/com.perruzz.alba.autorenew.plist`, attivo ogni 2 ore e ai cambi di rete Wi-Fi):
   ```bash
   ./scripts/manage_autorenew.sh install
   ```
   *(Se il progetto si trova in `~/Desktop` o `~/Documents`, `manage_autorenew.sh install` installa il runner e uno specchio locale di build in `~/Library/Application Support/Alba/` così `launchd` opera in background senza blocchi TCC di macOS. Dopo eventuali modifiche al codice esegui `./scripts/manage_autorenew.sh sync`.)*
3. **Comandi utili:**
   - Verifica stato `LaunchAgent` e raggiungibilità iPhone: `./scripts/manage_autorenew.sh status` (oppure `./scripts/renew_alba_wifi.sh --check`)
   - Rinnovo manuale immediato: `./scripts/renew_alba_wifi.sh --force`
   - Consulta i log: `./scripts/manage_autorenew.sh logs` (file `~/Library/Logs/alba-autorenew.log`)
   - Disattiva e rimuovi il `LaunchAgent`: `./scripts/manage_autorenew.sh uninstall`

### Configurazione opzionale HealthKit & AI Remota
- **HealthKit su dispositivo reale:** `Alba.entitlements` abilita `HealthKit` e `NSFileProtectionComplete`. Se una configurazione di account non dovesse supportare un entitlement specifico, tutte le funzioni (passi, distanza, sonno/REM) dispongono di inserimento manuale completo.
- **API Key AI (Opzionale):** l'app funziona **100% offline** con `LocalMockAIService`. Nelle *Impostazioni* è possibile selezionare Google Gemini o OpenAI inserendo la propria API Key, che viene custodita esclusivamente nel **Keychain** iOS (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`).
- **Modalità Demo & Screenshot (`DEBUG`):** attivabile in Onboarding o nelle *Impostazioni*; in build `DEBUG` è inoltre disponibile il launch argument `-screenshot-demo <home-tree|labs|nutrition|skincare|mindfulness|sleep|weekly-report>` per aprire direttamente una schermata con dati demo in memoria.

---

## Privacy, Sicurezza & Disclaimer Medico

- **Privacy-First:** tutti i dati personali, clinici e multimediali restano esclusivamente sul dispositivo dell'utente con protezione file di sistema (`FileProtectionType.complete`) sia per il database SwiftData sia per PDF e fotografie archiviate. Nessuna telemetria o tracciamento di terze parti.
- **Protezione Biometrica:** blocco opzionale con **Face ID / Touch ID** e oscuramento automatico dell'anteprima nel task switcher iOS.
- **Disclaimer Medico:** Alba ha finalità esclusivamente informative, educative e di supporto al benessere personale; non fornisce diagnosi mediche né sostituisce il parere di un medico o specialista.
