import AVFoundation
import Accelerate
import Combine
import Foundation

/// Duplex audio for measurement: pink-noise generator out (both channels,
/// so R can loop back as reference on a 2x2 interface), mic+reference in.
///
/// NOTE: prototype scaffold for the iOS port. The DSP maths mirrors the
/// tested Python version; transfer function / delay finder / SPL are
/// ported next and re-verified with the same synthetic signals.
final class AudioEngine: ObservableObject {
    @Published var micLevelDb: Float = -120
    @Published var refLevelDb: Float = -120
    @Published var isRunning = false
    @Published var muted = true          // generator always starts muted
    @Published var levelDbfs: Float = -20

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    // Paul Kellet pink-noise filter state
    private var pinkState = [Float](repeating: 0, count: 7)
    private var gain: Float = 0

    func requestPermissionAndStart() {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                if granted { self?.start() }
            }
        }
    }

    private func start() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement,
                                    options: [.allowBluetoothA2DP])
            try session.setPreferredSampleRate(48_000)
            try session.setActive(true)
        } catch {
            return
        }

        let format = engine.outputNode.inputFormat(forBus: 0)
        let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList in
            guard let self else { return noErr }
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let target: Float = self.muted ? 0 : pow(10, self.levelDbfs / 20)
            for frame in 0..<Int(frameCount) {
                // ~50 ms anti-click ramp toward the target gain
                self.gain += (target - self.gain) * 0.001
                let sample = self.nextPinkSample() * self.gain
                for buffer in buffers {
                    let ptr = buffer.mData!.assumingMemoryBound(to: Float.self)
                    ptr[frame] = max(-0.966, min(0.966, sample))  // -0.3 dBFS ceiling
                }
            }
            return noErr
        }
        sourceNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)

        let input = engine.inputNode
        let inputFormat = input.inputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) {
            [weak self] buffer, _ in
            guard let self, let channels = buffer.floatChannelData else { return }
            let frames = Int(buffer.frameLength)
            let mic = Self.levelDb(channels[0], frames: frames)
            let ref = inputFormat.channelCount > 1
                ? Self.levelDb(channels[1], frames: frames) : Float(-120)
            DispatchQueue.main.async {
                self.micLevelDb = mic
                self.refLevelDb = ref
            }
        }

        do {
            try engine.start()
            isRunning = true
        } catch {
            isRunning = false
        }
    }

    func stop() {
        muted = true
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        isRunning = false
    }

    private func nextPinkSample() -> Float {
        let white = Float.random(in: -1...1)
        var b = pinkState
        b[0] = 0.99886 * b[0] + white * 0.0555179
        b[1] = 0.99332 * b[1] + white * 0.0750759
        b[2] = 0.96900 * b[2] + white * 0.1538520
        b[3] = 0.86650 * b[3] + white * 0.3104856
        b[4] = 0.55000 * b[4] + white * 0.5329522
        b[5] = -0.7616 * b[5] - white * 0.0168980
        let out = b[0] + b[1] + b[2] + b[3] + b[4] + b[5] + b[6] + white * 0.5362
        b[6] = white * 0.115926
        pinkState = b
        return out * 0.11
    }

    private static func levelDb(_ samples: UnsafePointer<Float>, frames: Int) -> Float {
        guard frames > 0 else { return -120 }
        var peak: Float = 0
        vDSP_maxmgv(samples, 1, &peak, vDSP_Length(frames))
        guard peak > 0 else { return -120 }
        return max(-120, 20 * log10(peak))
    }
}
