# PA Measure iOS

Misurazione e taratura impianti audio PA su iPhone/iPad.
Interfaccia Liquid Glass, generatore pink noise, livelli microfono/reference.

## Build IPA (xtool su GitHub Actions)

Ogni push avvia la workflow **Build IPA (xtool, unsigned)** su runner
macOS: installa xtool, estrae l'SDK iOS dall'Xcode del runner, compila
con `xtool dev build --ipa` e pubblica `PA-Measure.ipa` (non firmato)
come artifact e come asset della release `ipa-latest`.

L'IPA va firmato in sideload con il proprio Apple ID
(Sideloadly / AltStore / SideStore).

Dettagli e limiti: vedi `README-IPA.md`.

Build trigger: 2026-12-16 (retry after macOS runner capacity error).
Repository made public 2026-12-16 for free macOS runners.
