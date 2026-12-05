#!/bin/bash
# Alba — Rinnovo automatico certificato Personal Team (7 giorni) via Wi-Fi / USB
# Mantiene invariati Bundle ID e Team ID per aggiornare l'app in-place
# SENZA perdere i dati locali SwiftData sull'iPhone.
#
# Configurazione locale richiesta (NON tracciata in git): ~/.alba_device_config
# Variabili supportate:
#   ALBA_DEVICE_UDID        (obbligatorio) UDID hardware dell'iPhone
#   ALBA_COREDEVICE_ID      (opzionale) CoreDevice UUID da `xcrun devicectl list devices`
#   ALBA_DEVELOPMENT_TEAM   (opzionale) Team ID Apple (default: dal progetto Xcode)
#   ALBA_BUNDLE_ID          (opzionale) Bundle ID (default: com.perruzz.alba)
#   ALBA_PROJECT_DIR        (opzionale) Percorso cartella progetto Alba
#   ALBA_MIN_RENEW_DAYS     (opzionale) Giorni minimi tra rinnovi (default: 5)

set -euo pipefail

export PATH="/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin:${PATH:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${ALBA_CONFIG_FILE:-$HOME/.alba_device_config}"
STATE_FILE="${ALBA_STATE_FILE:-$HOME/.alba_autorenew_state}"
LOG_FILE="${ALBA_LOG_FILE:-$HOME/Library/Logs/alba-autorenew.log}"
DERIVED_DATA="${ALBA_DERIVED_DATA:-$HOME/Library/Caches/AlbaAutoRenew/DerivedData}"
LOCK_DIR="/tmp/alba-autorenew.lock"

FORCE=0
CHECK_ONLY=0
VERBOSE=0

usage() {
  cat <<EOF
Uso: $(basename "$0") [--force] [--check] [--verbose] [--help]

Opzioni:
  --force     Forza il rinnovo immediato ignorando la soglia dei 5 giorni.
  --check     Verifica configurazione, giorni trascorsi e raggiungibilità iPhone senza compilare.
  --verbose   Stampa i messaggi anche su stdout (oltre al log).
  --help      Mostra questo messaggio.

File locali:
  Config: $CONFIG_FILE
  Stato:  $STATE_FILE
  Log:    $LOG_FILE
EOF
}

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    --check) CHECK_ONLY=1; VERBOSE=1 ;;
    --verbose) VERBOSE=1 ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "Opzione sconosciuta: $arg" >&2
      usage >&2
      exit 2
      ;;
  esac
done

mkdir -p "$(dirname "$LOG_FILE")"

log() {
  local level="$1"
  shift
  local line
  line="$(date '+%Y-%m-%d %H:%M:%S') [$level] $*"
  printf '%s\n' "$line" >> "$LOG_FILE"
  if [[ "$VERBOSE" -eq 1 || "$FORCE" -eq 1 ]]; then
    printf '%s\n' "$line"
  fi
}

notify_macos() {
  local title="$1"
  local message="$2"
  local safe_title="${title//\"/\\\"}"
  local safe_msg="${message//\"/\\\"}"
  osascript -e "display notification \"${safe_msg}\" with title \"${safe_title}\"" >/dev/null 2>&1 || true
}

# Carica configurazione locale (se presente)
if [[ -f "$CONFIG_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
fi

ALBA_DEVICE_UDID="${ALBA_DEVICE_UDID:-}"
ALBA_COREDEVICE_ID="${ALBA_COREDEVICE_ID:-}"
ALBA_DEVELOPMENT_TEAM="${ALBA_DEVELOPMENT_TEAM:-}"
ALBA_BUNDLE_ID="${ALBA_BUNDLE_ID:-com.perruzz.alba}"
ALBA_PROJECT_DIR="${ALBA_PROJECT_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
ALBA_FALLBACK_PROJECT_DIR="${ALBA_FALLBACK_PROJECT_DIR:-$HOME/Library/Application Support/Alba/Alba}"
ALBA_MIN_RENEW_DAYS="${ALBA_MIN_RENEW_DAYS:-5}"

if [[ -z "$ALBA_DEVICE_UDID" ]]; then
  log "ERROR" "ALBA_DEVICE_UDID non configurato. Crea $CONFIG_FILE con ALBA_DEVICE_UDID=\"<UDID>\"."
  exit 1
fi

# Controllo soglia giorni prima di acquisire lock, toccare il progetto o interrogare devicectl
NOW_EPOCH="$(date +%s)"
LAST_RENEW_EPOCH=0
if [[ -f "$STATE_FILE" ]]; then
  LAST_RENEW_EPOCH="$(grep -Eo '^[0-9]+' "$STATE_FILE" | head -n 1 || echo 0)"
  LAST_RENEW_EPOCH="${LAST_RENEW_EPOCH:-0}"
fi

MIN_SECONDS=$((ALBA_MIN_RENEW_DAYS * 86400))
ELAPSED_SECONDS=$((NOW_EPOCH - LAST_RENEW_EPOCH))
ELAPSED_DAYS_TEXT="$(python3 -c "print(f'{max(0, $ELAPSED_SECONDS)/86400:.2f}')")"

if [[ "$CHECK_ONLY" -eq 0 && "$FORCE" -eq 0 && "$LAST_RENEW_EPOCH" -gt 0 && "$ELAPSED_SECONDS" -lt "$MIN_SECONDS" ]]; then
  # Uscita silenziosa: certificato ancora ampiamente valido (< 5 giorni)
  if [[ "$VERBOSE" -eq 1 ]]; then
    echo "Nessun rinnovo necessario: trascorsi ${ELAPSED_DAYS_TEXT} giorni (soglia: ${ALBA_MIN_RENEW_DAYS} giorni)."
  fi
  exit 0
fi

# Risolvi directory progetto (se macOS launchd non ha permesso TCC su ~/Desktop, usa lo specchio sincronizzato)
ACTIVE_PROJECT_DIR=""
if [[ -r "$ALBA_PROJECT_DIR/Alba.xcodeproj/project.pbxproj" ]]; then
  ACTIVE_PROJECT_DIR="$ALBA_PROJECT_DIR"
elif [[ -n "$ALBA_FALLBACK_PROJECT_DIR" && -r "$ALBA_FALLBACK_PROJECT_DIR/Alba.xcodeproj/project.pbxproj" ]]; then
  ACTIVE_PROJECT_DIR="$ALBA_FALLBACK_PROJECT_DIR"
else
  log "ERROR" "Progetto non accessibile né in $ALBA_PROJECT_DIR né in $ALBA_FALLBACK_PROJECT_DIR. Esegui ./scripts/manage_autorenew.sh install oppure sposta il progetto fuori da Desktop."
  exit 1
fi

# Lock atomico con pulizia automatica (rimuove lock stantio > 45 min)
TMP_FILES=()
cleanup() {
  for f in "${TMP_FILES[@]:-}"; do
    [[ -n "$f" && -f "$f" ]] && rm -f "$f"
  done
  rmdir "$LOCK_DIR" 2>/dev/null || true
}

if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  if [[ -d "$LOCK_DIR" ]]; then
    LOCK_MTIME="$(stat -f %m "$LOCK_DIR" 2>/dev/null || echo "$NOW_EPOCH")"
    if (( NOW_EPOCH - LOCK_MTIME > 2700 )); then
      rm -rf "$LOCK_DIR"
      mkdir "$LOCK_DIR"
    else
      log "INFO" "Un altro processo di rinnovo è già in esecuzione; uscita."
      exit 0
    fi
  fi
fi
trap cleanup EXIT

# Verifica raggiungibilità dispositivo (Wi-Fi o USB) via devicectl JSON
TMP_JSON="$(mktemp /tmp/alba_devicectl.XXXXXX.json)"
TMP_FILES+=("$TMP_JSON")

if ! xcrun devicectl list devices --timeout 10 --json-output "$TMP_JSON" >/dev/null 2>&1; then
  # Fallback senza --timeout qualora la versione di devicectl non lo accetti
  xcrun devicectl list devices --json-output "$TMP_JSON" >/dev/null 2>&1 || true
fi

PROBE_INFO="$(python3 - "$TMP_JSON" "$ALBA_DEVICE_UDID" "$ALBA_COREDEVICE_ID" <<'PY'
import json, sys
path, target_udid, target_core = sys.argv[1], sys.argv[2].strip(), sys.argv[3].strip()
try:
    with open(path, "r", encoding="utf-8") as fh:
        data = json.load(fh)
except Exception:
    print("MISSING|none|none|none")
    sys.exit(0)

for dev in data.get("result", {}).get("devices", []):
    hw = dev.get("hardwareProperties", {})
    if hw.get("reality") != "physical":
        continue
    udid = hw.get("udid", "")
    ident = dev.get("identifier", "")
    if (target_udid and udid == target_udid) or (target_core and ident == target_core):
        conn = dev.get("connectionProperties", {})
        pairing = conn.get("pairingState", "unknown")
        transport = conn.get("transportType", "unknown")
        tunnel = conn.get("tunnelState", "unknown")
        print(f"FOUND|{udid or ident}|{pairing}|{transport}|{tunnel}")
        sys.exit(0)

print("MISSING|none|none|none|none")
PY
)"

IFS='|' read -r FOUND_STATUS MATCHED_ID PAIRING_STATE TRANSPORT_TYPE TUNNEL_STATE <<< "$PROBE_INFO"

if [[ "$FOUND_STATUS" != "FOUND" ]]; then
  log "INFO" "Dispositivo non presente nell'elenco devicectl (probabilmente fuori rete Wi-Fi). Riprovo al prossimo controllo."
  [[ "$CHECK_ONLY" -eq 1 ]] && exit 1
  exit 0
fi

if [[ "$PAIRING_STATE" != "paired" ]]; then
  log "WARN" "Dispositivo rilevato ma non abbinato (pairingState=$PAIRING_STATE)."
  [[ "$CHECK_ONLY" -eq 1 ]] && exit 1
  exit 0
fi

# Conferma live reachability (timeout 12s via python per evitare blocchi in background)
LIVE_OK=0
if python3 - "$MATCHED_ID" <<'PY'
import subprocess, sys
target = sys.argv[1]
try:
    res = subprocess.run(
        ["xcrun", "devicectl", "device", "info", "apps", "--device", target],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        timeout=12,
    )
    sys.exit(0 if res.returncode == 0 else 1)
except subprocess.TimeoutExpired:
    sys.exit(1)
PY
then
  LIVE_OK=1
fi

if [[ "$CHECK_ONLY" -eq 1 ]]; then
  if [[ "$LAST_RENEW_EPOCH" -gt 0 ]]; then
    LAST_HUMAN="$(date -r "$LAST_RENEW_EPOCH" '+%Y-%m-%d %H:%M:%S')"
  else
    LAST_HUMAN="mai registrato"
  fi
  echo "Stato configurazione Alba Auto-Renew:"
  echo "  • Progetto attivo:    $ACTIVE_PROJECT_DIR/Alba.xcodeproj"
  echo "  • Bundle ID:          $ALBA_BUNDLE_ID"
  echo "  • Ultimo rinnovo:     $LAST_HUMAN (${ELAPSED_DAYS_TEXT} giorni fa; soglia ${ALBA_MIN_RENEW_DAYS}g)"
  echo "  • Pairing / Trasporto: $PAIRING_STATE / $TRANSPORT_TYPE (tunnel: $TUNNEL_STATE)"
  echo "  • Raggiungibile live: $([[ "$LIVE_OK" -eq 1 ]] && echo 'SI' || echo 'NO')"
  exit $(( LIVE_OK == 1 ? 0 : 1 ))
fi

if [[ "$LIVE_OK" -ne 1 ]]; then
  log "INFO" "iPhone non raggiungibile via Wi-Fi/USB al momento (trasporto=$TRANSPORT_TYPE, tunnel=$TUNNEL_STATE). Riprovo più tardi."
  exit 0
fi

log "INFO" "Avvio rinnovo certificato Alba (trasporto=$TRANSPORT_TYPE, trascorsi=${ELAPSED_DAYS_TEXT}g, force=$FORCE)..."

BUILD_LOG="$(mktemp /tmp/alba_xcodebuild.XXXXXX.log)"
TMP_FILES+=("$BUILD_LOG")

BUILD_ARGS=(
  -project "$ACTIVE_PROJECT_DIR/Alba.xcodeproj"
  -scheme Alba
  -configuration Debug
  -sdk iphoneos
  -destination "id=$ALBA_DEVICE_UDID"
  -derivedDataPath "$DERIVED_DATA"
  "CODE_SIGN_STYLE=Automatic"
  "PRODUCT_BUNDLE_IDENTIFIER=$ALBA_BUNDLE_ID"
  -allowProvisioningUpdates
  build
)

if [[ -n "$ALBA_DEVELOPMENT_TEAM" ]]; then
  BUILD_ARGS+=("DEVELOPMENT_TEAM=$ALBA_DEVELOPMENT_TEAM")
fi

if ! xcodebuild "${BUILD_ARGS[@]}" >"$BUILD_LOG" 2>&1; then
  log "ERROR" "Compilazione / rinnovo provisioning fallito. Ultime righe:"
  tail -n 20 "$BUILD_LOG" | while IFS= read -r l; do
    printf '  %s\n' "$l" >> "$LOG_FILE"
  done
  notify_macos "Alba · Rinnovo non riuscito" "Errore durante xcodebuild. Controlla ~/Library/Logs/alba-autorenew.log."
  exit 1
fi

APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphoneos/Alba.app"
if [[ ! -d "$APP_PATH" ]]; then
  log "ERROR" "Bundle Alba.app non trovato in $APP_PATH."
  exit 1
fi

INSTALL_LOG="$(mktemp /tmp/alba_install.XXXXXX.log)"
TMP_FILES+=("$INSTALL_LOG")

if ! xcrun devicectl device install app --device "$MATCHED_ID" "$APP_PATH" >"$INSTALL_LOG" 2>&1; then
  log "ERROR" "Installazione su iPhone fallita:"
  tail -n 15 "$INSTALL_LOG" | while IFS= read -r l; do
    printf '  %s\n' "$l" >> "$LOG_FILE"
  done
  notify_macos "Alba · Installazione rimandata" "Impossibile installare l'aggiornamento su iPhone. Verrà ritentato."
  exit 1
fi

# Aggiorna stato solo dopo installazione riuscita
{
  date +%s
  printf '# Ultimo rinnovo riuscito: %s (trasporto: %s)\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$TRANSPORT_TYPE"
} > "$STATE_FILE"

log "OK" "Rinnovo completato e Alba reinstallata in-place (dati SwiftData preservati, trasporto=$TRANSPORT_TYPE)."
notify_macos "Alba · Certificato rinnovato" "Firma aggiornata su iPhone per altri 7 giorni (dati preservati)."
