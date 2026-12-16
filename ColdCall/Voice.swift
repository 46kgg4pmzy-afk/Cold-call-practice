import AVFoundation
import Speech

/// Microphone in (on-device speech recognition) and prospect voice out (built-in iOS voices). Both free.
@MainActor
final class VoiceIO: NSObject, ObservableObject {
    @Published var partial = ""
    @Published var listening = false
    @Published var speaking = false

    private let synth = AVSpeechSynthesizer()
    private let neural = NeuralPlayer()
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "nl-NL"))
    private var speakDone: CheckedContinuation<Void, Never>?

    private(set) var listenStart = Date()
    private(set) var firstWordAt: Date?
    private(set) var lastChangeAt: Date?
    private(set) var midPauses = 0

    override init() {
        super.init()
        synth.delegate = self
    }

    static func requestPermissions() async -> Bool {
        let speech = await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0 == .authorized) }
        }
        let mic = await AVAudioApplication.requestRecordPermission()
        return speech && mic
    }

    func configureSession() {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth, .duckOthers])
        try? s.setActive(true, options: .notifyOthersOnDeactivation)
    }

    func deactivate() {
        stopListening()
        synth.stopSpeaking(at: .immediate)
        neural.shutdown()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: Voice out

    private var voiceCache: [String: AVSpeechSynthesisVoice] = [:]

    private func voice(for p: Persona) -> AVSpeechSynthesisVoice? {
        if let v = voiceCache[p.id] { return v }
        var all = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix("nl") }
        if all.isEmpty, let v = AVSpeechSynthesisVoice(language: "nl-NL") { all = [v] }
        let want: AVSpeechSynthesisVoiceGender = p.voiceHint == "male" ? .male : .female
        let ranked = all.sorted { a, b in
            func score(_ v: AVSpeechSynthesisVoice) -> Int {
                var s = 0
                if v.gender == want { s += 100 }
                if v.language == "nl-NL" { s += 10 }
                switch v.quality { case .premium: s += 30; case .enhanced: s += 20; default: break }
                if v.voiceTraits.contains(.isNoveltyVoice) { s -= 200 }
                return s
            }
            return score(a) > score(b)
        }
        // Spread personas of the same gender over different voices.
        let sameGender = ranked.filter { $0.gender == want && !$0.voiceTraits.contains(.isNoveltyVoice) }
        let idx = abs(p.id.hashValue) % max(1, min(3, sameGender.count))
        let v = sameGender.isEmpty ? ranked.first : sameGender[min(idx, sameGender.count - 1)]
        voiceCache[p.id] = v
        return v
    }

    func speak(_ text: String, as p: Persona) async {
        stopListening()
        if Prefs.neuralVoice {
            let style = NeuralVoices.style(for: p)
            if let model = NeuralVoices.shared.resolvedModel(style) {
                speaking = true
                let line = NeuralVoices.spoken(text)
                let speed = style.speed * Float(1 + (Prefs.speechRate - 0.5) * 2)
                let out = await Task.detached(priority: .userInitiated) {
                    NeuralVoices.shared.synthesize(line, model: model, speed: speed)
                }.value
                if let out {
                    await neural.play(samples: out.samples, rate: out.rate, pitchCents: style.pitchCents)
                    speaking = false
                    return
                }
            }
        }
        let u = AVSpeechUtterance(string: text)
        u.voice = voice(for: p)
        u.pitchMultiplier = Float(p.pitch)
        u.rate = Float(AVSpeechUtteranceMinimumSpeechRate + (AVSpeechUtteranceMaximumSpeechRate - AVSpeechUtteranceMinimumSpeechRate) * Float(Prefs.speechRate))
        u.preUtteranceDelay = 0.15
        speaking = true
        await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
            speakDone?.resume()
            speakDone = c
            synth.speak(u)
        }
        speaking = false
    }

    func stopSpeaking() {
        neural.stop()
        synth.stopSpeaking(at: .immediate)
    }

    fileprivate func finishedSpeaking() {
        speakDone?.resume()
        speakDone = nil
    }

    // MARK: Voice in

    func startListening() {
        stopListening()
        partial = ""
        firstWordAt = nil
        lastChangeAt = nil
        midPauses = 0
        listenStart = Date()
        guard let recognizer, recognizer.isAvailable else { return }
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
        req.addsPunctuation = true
        req.taskHint = .dictation
        request = req

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0 else { return }
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak req] buf, _ in
            req?.append(buf)
        }
        engine.prepare()
        do { try engine.start() } catch { return }
        listening = true

        task = recognizer.recognitionTask(with: req) { [weak self] result, _ in
            guard let result else { return }
            let text = result.bestTranscription.formattedString
            Task { @MainActor [weak self] in
                guard let self, self.listening else { return }
                if text != self.partial {
                    let now = Date()
                    if let last = self.lastChangeAt, now.timeIntervalSince(last) > 1.2 { self.midPauses += 1 }
                    if self.firstWordAt == nil && !text.isEmpty { self.firstWordAt = now }
                    self.lastChangeAt = now
                    self.partial = text
                }
            }
        }
    }

    @discardableResult
    func stopListening() -> String {
        if engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        listening = false
        return partial
    }
}

extension VoiceIO: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) {
        Task { @MainActor in self.finishedSpeaking() }
    }
    nonisolated func speechSynthesizer(_ s: AVSpeechSynthesizer, didCancel u: AVSpeechUtterance) {
        Task { @MainActor in self.finishedSpeaking() }
    }
}
