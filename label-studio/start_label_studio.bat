@echo off
REM HeartREAstart - Label Studio Starter (Windows)
REM
REM Startet Label Studio immer mit demselben Datenordner und Port,
REM damit Projekt, Tasks und gelabelte Bilder erhalten bleiben.
REM
REM Aufruf:  Doppelklick auf diese Datei
REM Danach im Browser:  http://localhost:8080

set DATA_DIR=%USERPROFILE%\heartrestart-labelstudio-data
set PORT=8080

REM Datenordner anlegen, falls noch nicht vorhanden
if not exist "%DATA_DIR%" mkdir "%DATA_DIR%"

echo Starte Label Studio...
echo   Daten: %DATA_DIR%
echo   URL:   http://localhost:%PORT%
echo   Beenden: Strg+C

label-studio start --port %PORT% --data-dir "%DATA_DIR%"
pause
