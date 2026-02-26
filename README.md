# Tabata Pulse

Starter Flutter **offline-first** per una app Tabata scalabile (Android, iOS, Web), senza autenticazione e senza backend.

## Cosa include questa versione

- Architettura separata per feature (`tabata`, `settings`) e livelli (`domain`, `data`, `presentation`).
- Timer Tabata MVP con logica separata in un `TabataController` riusabile.
- Personalizzazione timer (work/rest/rounds/cycles) salvata in locale.
- Persistenza interna:
  - mobile: SQLite (`sqflite`)
  - web fallback: `SharedPreferences` (per compatibilità piattaforma)
- Export CSV della personalizzazione utente.
- Predisposizione multilingua (EN/IT via `gen-l10n`; default in inglese).
- Tema base e logo placeholder stile fitness-tech.
- Pipeline CI di base con GitHub Actions.

## Struttura progetto

```text
lib/
  app/
    app.dart
  core/
    constants/
    l10n/
    theme/
  features/
    settings/
      data/
      domain/
    tabata/
      domain/
      presentation/
l10n/
.github/workflows/
```

## Setup locale

1. Installa Flutter SDK.
2. Esegui:
   ```bash
   flutter doctor
   flutter pub get
   flutter gen-l10n
   flutter run
   ```

## MVP già pronto

1. **Timer Tabata**: start/pause/reset + gestione fasi work/rest.
2. **Personalizzazione**: modifica e salvataggio parametri.
3. **Export CSV**: esporta configurazione utente per backup/share.

## Roadmap consigliata (step successivi)

- Aggiungere cronologia sessioni in SQLite.
- Aggiungere suoni/vibrazione per cambio fase.
- Aggiungere template workout multipli e import/export.
- Aggiungere test unitari controller + repository.
- Aggiungere schermata onboarding e preferenze UI.

## CI/CD

Workflow incluso: `.github/workflows/flutter_ci.yml`.

Nel container corrente Flutter non è installato, ma la pipeline è pronta per GitHub Actions.


## Run rapido da terminale

Puoi avviare in web-server con uno script pronto:

```bash
./scripts/run_local_web.sh
```

Di default usa porta `8080`.
Per cambiare porta:

```bash
PORT=8090 ./scripts/run_local_web.sh
```
