# Label Studio Vorlage: Anatomie-Labeling Reanimationspuppe

Vorlage zum Labeln der Kamerabilder der Reanimationspuppe, um den
**idealen Druckpunkt** (untere Sternumhälfte) per KI bzw. Geometrie
erkennen zu können.

## Was gelabelt wird

| Typ | Labels | Zweck |
|---|---|---|
| **KeyPoints** | Kopf-Mitte, Hals-Mitte, Jugulum (Halsmulde), Sternum-Mitte, Xiphoid, Brustwarze links/rechts, Schulter links/rechts, corpuls-Stempel-Mitte | Landmarken zur Berechnung der Körperachse, Mittellinie und des Druckpunkts |
| **Polygon** | Torso (Körperkontur) | Segmentierung, Robustheit gegen Puppenposition |
| **Rechteck** | corpuls-Stempel, corpuls-Arm | Objektdetektion des Stempels |
| **Choices** | Bildqualität, Beleuchtung, Stempel sichtbar | Filterung von Trainingsdaten |

## Einrichtung in Label Studio

1. Label Studio installieren:
   ```bash
   pip install label-studio
   ```
2. Label Studio mit einem der Startskripte starten:
   - Linux / Raspberry Pi OS: `./start_label_studio.sh`
   - Windows: Doppelklick auf `start_label_studio.bat`

   Die Skripte verwenden immer denselben **Datenordner** und Port —
   Projekt, Tasks und gelabelte Bilder bleiben dadurch dauerhaft
   erhalten. Im Browser öffnet sich automatisch
   `http://localhost:8080`.
3. Neues Projekt erstellen → **Settings → Labeling Interface** →
   auf **Code** umschalten.
4. Den Inhalt von `labeling_config.xml` einfügen → **Save**.
5. Bilder hochladen: **Tasks → Import** (Ordner mit den JPG-Bildern,
   z. B. die von der RealSense aufgenommenen RGB-Frames).

## Schnellstart & Tipps

- **Browser-Lesezeichen** auf `http://localhost:8080` setzen —
  Label Studio läuft als lokale Web-App, der Browser ist das Fenster
  dazu.
- **Von anderen Geräten labeln:** Label Studio auf dem Rechner
  starten, der die Kamera/Bilder hat, und im gleichen Netzwerk von
  einem Laptop aus öffnen. Dafür den Start um `--host 0.0.0.0`
  erweitern und dann `http://<IP-des-Rechners>:8080` aufrufen.
- **Autostart unter Linux:** systemd-Dienst anlegen:

  ```ini
  # /etc/systemd/system/label-studio.service
  [Unit]
  Description=Label Studio (HeartREAstart)
  After=network.target

  [Service]
  User=pi
  ExecStart=/usr/local/bin/label-studio start --port 8080 --data-dir /home/pi/heartrestart-labelstudio-data
  Restart=on-failure

  [Install]
  WantedBy=multi-user.target
  ```

  Aktivieren mit:
  ```bash
  sudo systemctl enable --now label-studio
  ```
  Danach läuft Label Studio nach jedem Boot automatisch.

- **Autostart unter Windows:** `Win + R` → `shell:startup` öffnen,
  eine Verknüpfung zu `start_label_studio.bat` hinein kopieren.
- **Backup:** Der komplette Projektstand liegt im Datenordner
  (Standard: `~/heartrestart-labelstudio-data` bzw.
  `%USERPROFILE%\heartrestart-labelstudio-data`). Diesen Ordner
  gelegentlich sichern — am einfachsten per Git-kopiertem
  Zip-Export der gelabelten Tasks.
- **Performance:** Labeling im Browser ist flott; das Hosting ist
  auf dem Pi 5 möglich, aber auf dem PC/laptop flüssiger. Am
  praktischsten: Label Studio dort starten, wo die Bilder liegen,
  und von überall im Netzwerk im Browser darauf zugreifen.

## Label-Regeln (wichtig für Konsistenz)

- **Jugulum (Halsmulde):** exakt in die Mitte der tastbaren Mulde
  zwischen den Schlüsselbeinen klicken.
- **Brustwarzen:** auf den Mittelpunkt der jeweiligen Erhebung.
- **Schultern:** auf den äußersten Punkt der Schulter (Acromion).
- **Xiphoid (Sternumende):** auf das untere Ende des Brustbeins,
  wo es in den Bauch übergeht.
- **corpuls-Stempel-Mitte:** auf die Mitte der Auflagefläche,
  wenn der Stempel im Bild sichtbar ist.
- **Soll-Druckpunkt:** wird **nicht** gelabelt — er wird später
  rein geometrisch aus den Landmarken berechnet.
- **Torso-Polygon:** mindestens 10–15 Punkte, dichter an
  kurvigen Stellen (Schultern, Halsansatz).
- **Rechteck:** so eng wie möglich um den Stempel bzw. Arm ziehen.
- **Bildqualität:** „Schlecht" markierte Bilder beim Training
  aussortieren.

## Warum genau diese Landmarken

Aus den Punkten lässt sich der ideale Druckpunkt geometrisch
ableiten, ohne dass ein Modell ihn direkt raten muss:

```text
Körperachse      = Mittellinie zwischen Schulter links/rechts
Mittellinie      = Linie Jugulum ↔ Xiphoid
Sternumhöhe      = Abstand Jugulum ↔ Xiphoid
Druckbereich     = untere Hälfte des Sternums
                   (Mittelpunkt bei ca. 50–75 % zwischen
                   Jugulum und Xiphoid, auf der Mittellinie)
Quer-Ausrichtung = Linie zwischen beiden Brustwarzen
                   (sollte senkrecht zur Körperachse stehen)
```

Der Soll-Druckpunkt wird **nicht gelabelt**, sondern später rein
geometrisch aus den erkannten Landmarken berechnet. Das Modell
lernt also nur die Anatomie (Jugulum, Xiphoid, Brustwarzen,
Schultern) — die Entscheidung, wo der ideale Druckpunkt liegt,
bleibt eine nachvollziehbare Formel statt einer Modellvorhersage.

## Export und Weiterverwendung

Export in Label Studio über **Export → JSON**. Die KeyPoints werden
als relative Koordinaten (0–1) gespeichert:

```json
{
  "original_width": 848,
  "original_height": 480,
  "image_rotation": 0,
  "value": {
    "x": 0.52,
    "y": 0.31,
    "labels": ["Jugulum (Halsmulde)"]
  }
}
```

Damit könnt ihr:

- ein KeyPoint-Modell trainieren (z. B. PyTorch / YOLO-Pose /
  MediaPipe-Style), das die Landmarken automatisch findet,
- aus den erkannten Landmarken den Druckpunkt geometrisch
  berechnen,
- ein Detektionsmodell für den corpuls-Stempel trainieren
  (Bounding Boxen),
- eine Segmentierung des Torso trainieren (Polygone).

Empfohlene Reihenfolge: **Erst 30–50 Bilder labeln, dann ein
erstes Modell testen.** So seht ihr früh, ob die Landmarken
konsistent gesetzt werden und ob die Kameraperspektive stimmt.

## Tipp: Fotos konsistent aufnehmen

- Kamera immer an derselben Position (Stütze vor dem Kopf).
- Gleiche Auflösung und Belichtung wie im späteren Betrieb.
- Puppe auch leicht verschieben/drehen, damit das Modell nicht
  Position auswendig lernt, sondern Anatomie.
- Einige Bilder mit corpuls-Stempel am korrekten Punkt und
  einige mit bewusst falscher Platzierung aufnehmen.
