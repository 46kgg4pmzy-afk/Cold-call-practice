import Foundation
import SwiftUI

enum CallState { case ringing, prospectTalking, yourTurn, thinking, ended }

@MainActor
final class CallModel: ObservableObject {
    let persona: Persona
    let difficulty: Difficulty
    let brain: ProspectBrain
    let voice = VoiceIO()

    @Published var turns: [Turn] = []
    @Published var state: CallState = .ringing
    @Published var interest: Int
    @Published var hint: (line: String, tip: String)?
    @Published var elapsed = 0
    @Published var report: Report?
    @Published var typing = ""
    @Published var micAllowed = true

    private(set) var outcome: Outcome = .none
    private var stuck = 0
    private var nudges = 0
    private var started = Date()
    private var loop: Timer?
    private var answered = false
    var onFinish: ((Report) -> Void)?

    init(persona: Persona, difficulty: Difficulty) {
        self.persona = persona
        self.difficulty = difficulty
        self.brain = ProspectBrain(persona: persona, difficulty: difficulty)
        self.interest = difficulty.startInterest
    }

    func start() async {
        NeuralVoices.shared.warmUp([persona])
        micAllowed = await VoiceIO.requestPermissions()
        voice.configureSession()
        started = Date()
        loop = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        turns.append(Turn(speaker: .system, text: "Gaat over…"))
        try? await Task.sleep(nanoseconds: UInt64.random(in: 1_200_000_000...2_400_000_000))
        guard state != .ended else { return }
        await prospect(say: persona.greeting, end: false)
    }

    private func prospect(say line: String, end: Bool) async {
        state = .prospectTalking
        turns.append(Turn(speaker: .prospect, text: line))
        await voice.speak(line, as: persona)
        guard state != .ended else { return }
        if end {
            turns.append(Turn(speaker: .system, text: outcome == .meeting ? "Afspraak gemaakt. Ze hebben opgehangen." : "Ze hebben opgehangen."))
            try? await Task.sleep(nanoseconds: 900_000_000)
            finish()
            return
        }
        state = .yourTurn
        hint = nil
        if micAllowed { voice.startListening() }
    }

    private func tick() {
        guard state != .ended else { return }
        elapsed = Int(Date().timeIntervalSince(started))
        guard state == .yourTurn, micAllowed, voice.listening else { return }
        let now = Date()
        if voice.firstWordAt == nil {
            if let n = difficulty.nudgeAfter, now.timeIntervalSince(voice.listenStart) > n, hint == nil {
                voice.stopListening()
                nudges += 1
                let b = brain.nudge()
                if b.endCall { outcome = .hungUp }
                Task { await prospect(say: b.line, end: b.endCall) }
            }
            return
        }
        let words = voice.partial.split(separator: " ").count
        if let limit = difficulty.cutInWords, words > limit {
            submit(cutOff: true)
            return
        }
        if let last = voice.lastChangeAt, now.timeIntervalSince(last) > 1.9 {
            submit(cutOff: false)
        }
    }

    /// Finish your turn now (button) or when you stop talking.
    func submit(cutOff: Bool = false) {
        guard state == .yourTurn else { return }
        var text: String
        var delay: Double? = nil
        var pauses = 0
        if micAllowed && voice.listening {
            delay = voice.firstWordAt.map { $0.timeIntervalSince(voice.listenStart) }
            pauses = voice.midPauses
            text = voice.stopListening()
        } else {
            text = typing
            typing = ""
        }
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            if micAllowed { voice.startListening() }
            return
        }
        turns.append(Turn(speaker: .me, text: text, startDelay: delay, midPauses: pauses, cutOff: cutOff))
        state = .thinking
        hint = nil
        Task {
            let beat = brain.respond(to: text, cutOff: cutOff)
            interest = beat.interest
            if let o = beat.outcome { outcome = o }
            var line = beat.line
            if Prefs.useAppleAI && beat.outcome != .meeting,
               let better = await AppleAI.naturalLine(persona: persona, difficulty: difficulty, transcript: turns, beat: beat) {
                line = better
            }
            guard state != .ended else { return }
            await prospect(say: line, end: beat.endCall)
        }
    }

    func imStuck() {
        guard state == .yourTurn else { return }
        stuck += 1
        let last = turns.last { $0.speaker == .prospect }?.text ?? ""
        hint = Coach.stuckLine(lastProspect: last, pendingKey: brain.pendingKey)
        // Give them a fresh start on the mic so the pause isn't counted.
        if micAllowed && voice.partial.isEmpty { voice.startListening() }
    }

    func hangUp() {
        finish()
    }

    private func finish() {
        guard state != .ended else { return }
        state = .ended
        loop?.invalidate()
        voice.deactivate()
        let base = Coach.review(turns: turns, persona: persona, difficulty: difficulty, brain: brain, outcome: outcome, stuck: stuck, nudges: nudges)
        report = base
        onFinish?(base)
        let p = persona
        Task {
            var better = base
            await Coach.improveFixes(&better, persona: p)
            report = better
        }
    }
}
