#!/usr/bin/env bash
set -euo pipefail

# Avvio locale web (senza dipendere da IDE)
flutter pub get
flutter gen-l10n
flutter run -d web-server --web-hostname 0.0.0.0 --web-port "${PORT:-8080}" --release
