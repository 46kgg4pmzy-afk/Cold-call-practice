import AVFoundation
import Foundation
#if canImport(SherpaOnnx)
import SherpaOnnx
#endif

/// Natural Dutch voices (Piper neural models) that run on the phone. Free and offline.
final class NeuralVoices {
    static let shared = NeuralVoices()

    struct Style {
        let model: String     // folder name under Voices/
        let fallback: String  // used if `model` isn't bundled
        let speed: Float
        let pitchCents: Float
    }

    static func style(for p: Persona) -> Style {
        switch p.id {
        case "youssef": return Style(model: "vits-piper-nl_NL-miro-high", fallback: "vits-piper-nl_NL-miro-high", speed: 1.08, pitchCents: 40)
        case "mark": return Style(model: "vits-piper-nl_NL-alex-medium", fallback: "vits-piper-nl_NL-miro-high", speed: 1.02, pitchCents: -60)
        case "henk": return Style(model: "vits-piper-nl_NL-alex-medium", fallback: "vits-piper-nl_NL-miro-high", speed: 0.95, pitchCents: -140)
        case "linh": return Style(model: "vits-piper-nl_NL-dii-high", fallback: "vits-piper-nl_NL-dii-high", speed: 1.05, pitchCents: 50)
        case "sanne": return Style(model: "vits-piper-nl_NL-dii-high", fallback: "vits-piper-nl_NL-dii-high", speed: 1.1, pitchCents: 110)
        default: return p.voiceHint == "male"
            ? Style(model: "vits-piper-nl_NL-miro-high", fallback: "vits-piper-nl_NL-miro-high", speed: 1.0, pitchCents: 0)
            : Style(model: "vits-piper-nl_NL-dii-high", fallback: "vits-piper-nl_NL-dii-high", speed: 1.0, pitchCents: 0)
        }
    }

    private var root: URL? { Bundle.main.resourceURL?.appendingPathComponent("Voices") }
    private let lock = NSLock()
    #if canImport(SherpaOnnx)
    private var engines: [String: SherpaOnnxOfflineTtsWrapper] = [:]
    #endif

    var isBundled: Bool {
        guard let root else { return false }
        return FileManager.default.fileExists(atPath: root.appendingPathComponent("vits-piper-nl_NL-miro-high").path)
            || FileManager.default.fileExists(atPath: root.appendingPathComponent("vits-piper-nl_NL-dii-high").path)
    }

    private func modelDir(_ name: String) -> URL? {
        guard let d = root?.appendingPathComponent(name), FileManager.default.fileExists(atPath: d.path) else { return nil }
        return d
    }

    func resolvedModel(_ s: Style) -> String? {
        if modelDir(s.model) != nil { return s.model }
        if modelDir(s.fallback) != nil { return s.fallback }
        return nil
    }

    /// Load the engines in the background so the first line isn't slow.
    func warmUp(_ personas: [Persona]) {
        DispatchQueue.global(qos: .utility).async {
            for name in Set(personas.compactMap { self.resolvedModel(Self.style(for: $0)) }) {
                _ = self.synthesize("Hallo.", model: name, speed: 1)
            }
        }
    }

    /// Returns mono float samples and their sample rate, or nil if no neural voice is available.
    func synthesize(_ text: String, model: String, speed: Float) -> (samples: [Float], rate: Double)? {
        #if canImport(SherpaOnnx)
        lock.lock(); defer { lock.unlock() }
        if engines[model] == nil {
            guard let dir = modelDir(model) else { return nil }
            let files = (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? []
            guard let onnx = files.first(where: { $0.hasSuffix(".onnx") }) else { return nil }
            var espeak = dir.appendingPathComponent("espeak-ng-data")
            if !FileManager.default.fileExists(atPath: espeak.path), let shared = root?.appendingPathComponent("espeak-ng-data") {
                espeak = shared
            }
            let vits = sherpaOnnxOfflineTtsVitsModelConfig(
                model: dir.appendingPathComponent(onnx).path,
                lexicon: "",
                tokens: dir.appendingPathComponent("tokens.txt").path,
                dataDir: espeak.path,
                noiseScale: 0.6,
                noiseScaleW: 0.8,
                lengthScale: 1.0
            )
            let modelConfig = sherpaOnnxOfflineTtsModelConfig(vits: vits, numThreads: 2, debug: 0)
            var config = sherpaOnnxOfflineTtsConfig(model: modelConfig, maxNumSentences: 1)
            let w = SherpaOnnxOfflineTtsWrapper(config: &config)
            guard w.tts != nil else { return nil }
            engines[model] = w
        }
        guard let w = engines[model] else { return nil }
        let audio = w.generate(text: text, sid: 0, speed: speed)
        let samples = audio.samples
        guard !samples.isEmpty else { return nil }
        return (samples, Double(audio.sampleRate))
        #else
        return nil
        #endif
    }

    /// Small touches that make a line sound spoken instead of read.
    static func spoken(_ text: String) -> String {
        var t = text.replacingOccurrences(of: "…", with: ", ")
            .replacingOccurrences(of: " - ", with: ", ")
            .replacingOccurrences(of: " — ", with: ", ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let last = t.last, !".?!".contains(last) { t += "." }
        let lower = t.lowercased()
        let starters = ["eh", "nou", "ja", "oké", "hm", "oh", "hallo", "hoi", "goedemiddag", "barbershop", "de vries", "gentlemen", "nagelstudio", "nails", "met "]
        if t.count > 25, !starters.contains(where: { lower.hasPrefix($0) }), Int.random(in: 0..<4) == 0 {
            t = ["Eh, ", "Nou, ", "Ja, ", "Hm, "].randomElement()! + t.prefix(1).lowercased() + t.dropFirst()
        }
        return t
    }
}

/// Plays generated samples with a little pitch shaping per prospect.
final class NeuralPlayer {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let pitch = AVAudioUnitTimePitch()
    private var format: AVAudioFormat?

    init() {
        engine.attach(player)
        engine.attach(pitch)
    }

    func play(samples: [Float], rate: Double, pitchCents: Float) async {
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1),
              let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(samples.count)) else { return }
        buf.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { src in
            buf.floatChannelData![0].update(from: src.baseAddress!, count: samples.count)
        }
        if format?.sampleRate != fmt.sampleRate {
            engine.stop()
            engine.disconnectNodeOutput(player)
            engine.disconnectNodeOutput(pitch)
            engine.connect(player, to: pitch, format: fmt)
            engine.connect(pitch, to: engine.mainMixerNode, format: fmt)
            format = fmt
        }
        pitch.pitch = pitchCents
        if !engine.isRunning {
            engine.prepare()
            do { try engine.start() } catch { return }
        }
        await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
            player.scheduleBuffer(buf, at: nil, options: [], completionCallbackType: .dataPlayedBack) { _ in
                c.resume()
            }
            player.play()
        }
    }

    func stop() {
        player.stop()
    }

    func shutdown() {
        player.stop()
        engine.stop()
    }
}
