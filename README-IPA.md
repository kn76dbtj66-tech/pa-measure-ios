# PA Measure iOS — dall'app desktop all'IPA

## La verità in breve

Un IPA **non si può generare da questo computer** (Linux) e non si può
"convertire" l'app Python/PySide6: iOS richiede

1. **Xcode su macOS** (o un servizio CI con macOS, es. GitHub Actions /
   Codemagic) per compilare;
2. **firma Apple**: un IPA installabile deve essere firmato con un
   certificato legato al tuo Apple ID / account sviluppatore;
3. una **riscrittura nativa** in Swift/SwiftUI (questo scaffolding).

Un IPA non firmato, anche se lo producessimo, **non si installerebbe**
su un iPhone normale.

## Le tre strade reali

### A. TestFlight (consigliata se vuoi usarla davvero)
- Account Apple Developer: **99 $/anno**.
- Build su Mac o CI macOS, upload su App Store Connect, installi via
  TestFlight sul tuo iPhone. Aggiornamenti semplici, niente trucchi.

### B. Sideload con Apple ID gratuito (AltStore / SideStore / Xcode)
- Gratis, ma l'app **scade ogni 7 giorni** e va rifirmata.
- Serve un computer (Mac o Windows con AltServer) sulla stessa rete.
- Limite di 3 app sideloadate contemporaneamente con account gratuito.

### C. Solo simulatore / sviluppo
- Xcode su Mac, esegui in simulatore: utile per l'interfaccia, ma
  **niente scheda audio USB vera**, quindi niente misure reali.

## Hardware su iPhone/iPad

- La Behringer 2x2 deve essere **USB class-compliant** (molte UMC lo
  sono) e collegata via adattatore USB-C/Lightning con alimentazione
  sufficiente: spesso serve un hub alimentato, perché la scheda +
  phantom +48V consumano più di quanto l'iPhone eroga.
- iOS gestisce un solo dispositivo audio alla volta: mic e reference
  devono arrivare dalla stessa scheda (come su Windows: bene così).
- Il routing resta: Ingresso 1 = mic, Ingresso 2 = reference loopback,
  Uscita L = impianto, Uscita R = loopback.

## Cosa contiene questo scaffolding

- `PAMeasure/` — app SwiftUI con interfaccia Liquid Glass nativa
  (`.glassEffect` su iOS 26, materiale traslucido come fallback),
  motore audio AVAudioEngine con generatore pink noise e livelli
  mic/reference, analizzatore FFT con Accelerate (vDSP).
- `project.yml` — specifica XcodeGen per generare il progetto Xcode.
- `.github/workflows/ios-build.yml` — build di verifica su runner
  macOS **senza firma**: dimostra che compila, produce un `.app`,
  non un IPA installabile. Per l'IPA firmato servono i tuoi
  certificati come secrets e un account sviluppatore.

## Porting: cosa manca rispetto alla versione Windows

Lo scaffolding copre generatore, livelli e base FFT. Da portare, in
ordine: transfer function/coerenza complete, delay finder, SPL/Leq,
tracce/progetti, suggerimenti EQ. La matematica è la stessa della
versione Python già testata: va tradotta in Swift/vDSP e riverificata
con gli stessi segnali sintetici (delay noto, polarità, coerenza).

## Prossimo passo

Dimmi quale strada vuoi (A, B o C) e se hai un Mac o solo Windows +
iPhone: in base a quello imposto firma, CI e prima build installabile.
