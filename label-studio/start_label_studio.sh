#!/usr/bin/env bash
# HeartREAstart - Label Studio Starter (Linux / Raspberry Pi OS)
#
# Startet Label Studio immer mit demselben Datenordner und Port,
# damit Projekt, Tasks und gelabelte Bilder erhalten bleiben.
#
# Aufruf:  ./start_label_studio.sh
# Danach im Browser:  http://localhost:8080

DATA_DIR="$HOME/heartrestart-labelstudio-data"
PORT=8080

# Datenordner anlegen, falls noch nicht vorhanden
mkdir -p "$DATA_DIR"

echo "Starte Label Studio..."
echo "  Daten: $DATA_DIR"
echo "  URL:   http://localhost:$PORT"
echo "  Beenden: Strg+C"

# --data-dir haelt alle Projekte/Tasks dauerhaft im Ordner.
# Der Browser oeffnet sich automatisch.
label-studio start \
    --port "$PORT" \
    --data-dir "$DATA_DIR"
