#!/bin/bash
# Utility per gestire il LaunchAgent macOS di rinnovo automatico Alba.
# Installa il runner (e, se il progetto risiede in ~/Desktop o ~/Documents,
# uno specchio locale di build) in ~/Library/Application Support/Alba/
# per compatibilità con le restrizioni privacy TCC di macOS launchd.

set -euo pipefail

LABEL="com.perruzz.alba.autorenew"
PLIST_PATH="$HOME/Library/LaunchAgents/${LABEL}.plist"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE_SCRIPT="$SCRIPT_DIR/renew_alba_wifi.sh"
SUPPORT_DIR="$HOME/Library/Application Support/Alba"
INSTALLED_SCRIPT="$SUPPORT_DIR/renew_alba_wifi.sh"
MIRROR_DIR="$SUPPORT_DIR/Alba"
LOG_FILE="$HOME/Library/Logs/alba-autorenew.log"
LAUNCHD_LOG="$HOME/Library/Logs/alba-autorenew.launchd.log"
UID_DOMAIN="gui/$(id -u)"

usage() {
  cat <<EOF
Uso: $(basename "$0") <comando>

Comandi:
  install     Installa il runner, sincronizza la copia locale di build e carica il LaunchAgent.
  sync        Aggiorna la copia locale in ~/Library/Application Support/Alba dopo modifiche al codice.
  uninstall   Scarica e rimuove il LaunchAgent macOS (mantiene i log e ~/.alba_device_config).
  status      Mostra lo stato del LaunchAgent e del dispositivo configurato.
  force       Esegue subito il rinnovo manuale (--force).
  check       Verifica configurazione e raggiungibilità iPhone.
  logs        Mostra le ultime 40 righe del log di rinnovo.
EOF
}

sync_support_files() {
  mkdir -p "$SUPPORT_DIR" "$HOME/Library/Logs"
  cp -f "$SOURCE_SCRIPT" "$INSTALLED_SCRIPT"
  chmod +x "$SOURCE_SCRIPT" "$INSTALLED_SCRIPT"

  # Se il progetto è in una cartella protetta da TCC (Desktop/Documents), sincronizza uno specchio
  # in Application Support così launchd può eseguire xcodebuild in background.
  if [[ "$PROJECT_ROOT" == "$HOME/Desktop"* || "$PROJECT_ROOT" == "$HOME/Documents"* ]]; then
    mkdir -p "$MIRROR_DIR"
    rsync -a --delete \
      --exclude '.git' \
      --exclude 'docs/screenshots' \
      --exclude 'DerivedData' \
      --exclude 'xcuserdata' \
      --exclude '.DS_Store' \
      "$PROJECT_ROOT/" "$MIRROR_DIR/"
    echo "✓ Copia di build sincronizzata in: $MIRROR_DIR"
  fi
}

install_agent() {
  mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
  sync_support_files

  cat > "$PLIST_PATH" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>${INSTALLED_SCRIPT}</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key>
    <string>/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
  <key>StartInterval</key>
  <integer>7200</integer>
  <key>ThrottleInterval</key>
  <integer>120</integer>
  <key>RunAtLoad</key>
  <false/>
  <key>LimitLoadToSessionType</key>
  <string>Aqua</string>
  <key>WatchPaths</key>
  <array>
    <string>/Library/Preferences/SystemConfiguration/com.apple.airport.preferences.plist</string>
    <string>/Library/Preferences/SystemConfiguration/preferences.plist</string>
    <string>/private/var/run/resolv.conf</string>
  </array>
  <key>StandardOutPath</key>
  <string>${LAUNCHD_LOG}</string>
  <key>StandardErrorPath</key>
  <string>${LAUNCHD_LOG}</string>
</dict>
</plist>
PLIST

  launchctl bootout "${UID_DOMAIN}/${LABEL}" 2>/dev/null || true
  launchctl bootstrap "${UID_DOMAIN}" "$PLIST_PATH"
  echo "✓ LaunchAgent caricato: $PLIST_PATH"
  launchctl list | grep "$LABEL" || true
}

uninstall_agent() {
  launchctl bootout "${UID_DOMAIN}/${LABEL}" 2>/dev/null || true
  if [[ -f "$PLIST_PATH" ]]; then
    rm -f "$PLIST_PATH"
    echo "✓ LaunchAgent disattivato e rimosso: $PLIST_PATH"
  else
    echo "LaunchAgent già assente."
  fi
}

case "${1:-}" in
  install)   install_agent ;;
  sync)      sync_support_files ;;
  uninstall) uninstall_agent ;;
  status)
    echo "--- launchctl ---"
    launchctl list | grep "$LABEL" || echo "Non caricato"
    echo "--- device check ---"
    "$SOURCE_SCRIPT" --check || true
    ;;
  force)     "$SOURCE_SCRIPT" --force ;;
  check)     "$SOURCE_SCRIPT" --check ;;
  logs)
    [[ -f "$LOG_FILE" ]] && tail -n 40 "$LOG_FILE" || echo "Nessun log ancora presente in $LOG_FILE."
    ;;
  *)
    usage
    exit 1
    ;;
esac
