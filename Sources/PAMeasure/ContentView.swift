import SwiftUI

/// Liquid Glass interface: native glass on iOS 26, translucent
/// material fallback on earlier systems.
struct ContentView: View {
    @StateObject private var audio = AudioEngine()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.06, blue: 0.15),
                         Color(red: 0.04, green: 0.18, blue: 0.23),
                         Color(red: 0.10, green: 0.06, blue: 0.25)],
                startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text("PA Measure")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("Misurazione e taratura impianti PA")
                    .foregroundStyle(.white.opacity(0.75))

                glassCard {
                    VStack(spacing: 12) {
                        levelRow("Microfono", audio.micLevelDb)
                        levelRow("Reference", audio.refLevelDb)
                    }
                }

                glassCard {
                    VStack(spacing: 14) {
                        HStack {
                            Text("Pink noise").foregroundStyle(.white)
                            Spacer()
                            Text("\(Int(audio.levelDbfs)) dBFS")
                                .foregroundStyle(.white.opacity(0.75))
                        }
                        Slider(value: $audio.levelDbfs, in: -60...(-1))
                        Button(audio.muted ? "Togli mute" : "Mute") {
                            audio.muted.toggle()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                Button(audio.isRunning ? "Ferma motore" : "Avvia motore") {
                    if audio.isRunning { audio.stop() }
                    else { audio.requestPermissionAndStart() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Text("Ingresso 1 = microfono · Ingresso 2 = reference loopback")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(22)
        }
    }

    private func levelRow(_ title: String, _ db: Float) -> some View {
        HStack {
            Text(title).foregroundStyle(.white)
            ProgressView(value: Double(max(-60, min(0, db)) + 60), total: 60)
            Text(db <= -119 ? "—" : String(format: "%.1f", db))
                .foregroundStyle(.white.opacity(0.8))
                .monospacedDigit()
        }
    }

    @ViewBuilder
    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        let card = content()
            .padding(18)
            .frame(maxWidth: .infinity)
        if #available(iOS 26.0, *) {
            card.glassEffect(.regular, in: .rect(cornerRadius: 24))
        } else {
            card.background(.ultraThinMaterial,
                            in: RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24)
                    .stroke(.white.opacity(0.35), lineWidth: 1))
        }
    }
}
