import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - What the caller said, in measurable pieces

struct Signals {
    var words = 0
    var hype: [String] = []
    var hedges: [String] = []
    var fillers: [String] = []
    var question = false
    var introduced = false
    var reason = false
    var relevant = false
    var acknowledged = false
    var nextStep = false
    var goodbye = false
    var gavePrice = false

    static let hypeWords = ["game changer", "game-changer", "revolutionary", "skyrocket", "guarantee", "guaranteed", "next level", "limited time", "amazing opportunity", "best in the business", "best in the industry", "100%", "hundred percent", "cutting edge", "cutting-edge", "world class", "world-class", "exclusive offer", "act now", "no brainer", "no-brainer", "explode", "10x", "dominate", "crush your competition", "special deal", "today only", "once in a lifetime"]
    static let hedgeWords = ["i think", "i guess", "maybe", "just wanted", "sorry to bother", "sorry for bothering", "if that's okay", "if that's ok", "i was wondering", "hopefully", "probably", "does that make sense", "kind of", "sort of", "i'm not sure", "if you have time", "i don't know"]
    static let fillerWords = ["um", "umm", "uh", "uhh", "erm", "you know", "i mean", "basically", "literally", "like like", "so yeah", "anyways"]
    static let ackWords = ["makes sense", "totally", "fair", "i understand", "i hear you", "that's fair", "good point", "i get that", "i get it", "of course", "no worries", "absolutely understand", "you're right", "that's smart", "respect that"]
    static let stepWords = ["meeting", "minutes", "monday", "tuesday", "wednesday", "thursday", "friday", "tomorrow", "next week", "call you back", "swing by", "stop by", "come by", "show you", "send you a", "quick call", "set up a", "calendar", "time this week", "available", "free on", "15 minute", "fifteen minute", "10 minute", "ten minute", "mock up", "mockup", "examples"]
    static let byeWords = ["bye", "have a good", "have a great", "take care", "thanks for your time", "thank you for your time", "talk soon"]

    static func analyze(_ raw: String, relevantWords: [String]) -> Signals {
        let cleaned = String(raw.lowercased().map { ($0.isLetter || $0.isNumber || "'%-$ ".contains($0)) ? $0 : " " })
        let t = " " + cleaned + " "
        var s = Signals()
        s.words = raw.split(whereSeparator: { $0 == " " || $0 == "\n" }).count
        func hits(_ list: [String]) -> [String] {
            var out: [String] = []
            for w in list {
                var range = t.startIndex..<t.endIndex
                while let r = t.range(of: " " + w + " ", options: [], range: range) {
                    out.append(w)
                    range = t.index(before: r.upperBound)..<t.endIndex
                    if range.isEmpty { break }
                }
            }
            return out
        }
        s.hype = hits(hypeWords)
        s.hedges = hits(hedgeWords)
        s.fillers = hits(fillerWords)
        let qStarts = ["how ", "what ", "when ", "who ", "do you", "does ", "are you", "is it", "would you", "could you", "have you", "can i ask", "where "]
        s.question = raw.contains("?") || qStarts.contains { t.contains(" " + $0) }
        s.introduced = t.contains(" my name") || t.contains(" this is ") || t.contains(" i'm ") || t.contains(" i am ")
        s.reason = t.contains("website") || t.contains("web site") || t.contains("calling because") || t.contains("reason i") || t.contains("reaching out") || t.contains("web design")
        s.relevant = relevantWords.contains { t.contains($0) }
        s.acknowledged = ackWords.contains { t.contains($0) }
        s.nextStep = stepWords.contains { t.contains($0) }
        s.goodbye = byeWords.contains { t.contains($0) }
        s.gavePrice = raw.contains("$") || t.range(of: #"\d{3,}"#, options: .regularExpression) != nil || t.contains("hundred") || t.contains("thousand") || t.contains("starts at") || t.contains("depends on")
        return s
    }
}

// MARK: - Prospect brain

struct Beat {
    var line: String
    var intent: String          // what the line is meant to do, for the on-device model
    var interest: Int
    var endCall: Bool
    var outcome: Outcome?
}

final class ProspectBrain {
    let persona: Persona
    let difficulty: Difficulty
    private(set) var interest: Int
    private var queue: [Objection]
    private var pending: Objection?
    private(set) var handled = 0
    private(set) var raised = 0
    private(set) var proposedStep = false
    var pendingKey: String? { pending?.key }
    private var weakStreak = 0
    private var turn = 0
    private var used = Set<String>()
    private var nudges = 0

    init(persona: Persona, difficulty: Difficulty) {
        self.persona = persona
        self.difficulty = difficulty
        self.interest = difficulty.startInterest
        var q = persona.objections
        let first = q.first { $0.key == "who" }
        q.removeAll { $0.key == "who" }
        q.shuffle()
        let keep = difficulty == .warm ? 2 : (difficulty == .realistic ? 3 : 4)
        queue = Array(q.prefix(keep))
        if let first { queue.insert(first, at: 0) }
    }

    private var neededHandled: Int { difficulty == .warm ? 1 : (difficulty == .realistic ? 2 : 3) }
    private var neededInterest: Int { difficulty == .warm ? 45 : (difficulty == .realistic ? 58 : 68) }

    private func pick(_ lines: [String]) -> String {
        let fresh = lines.filter { !used.contains($0) }
        let l = (fresh.isEmpty ? lines : fresh).randomElement() ?? "Okay."
        used.insert(l)
        return l
    }

    func nudge() -> Beat {
        nudges += 1
        if nudges >= 3 {
            return Beat(line: "Okay, I'm gonna go. Bye.", intent: "Hang up because the caller went silent.", interest: interest, endCall: true, outcome: .hungUp)
        }
        interest -= 6
        let l = nudges == 1 ? pick(["Hello?", "You still there?", "Hello? Can you hear me?"]) : pick(["Hello? I've got stuff to do here.", "…Hello?"])
        return Beat(line: l, intent: "The caller went quiet. Check if they are still there, a bit impatient.", interest: interest, endCall: false, outcome: nil)
    }

    func respond(to text: String, cutOff: Bool) -> Beat {
        turn += 1
        nudges = 0
        let s = Signals.analyze(text, relevantWords: persona.relevant)
        let negScale: Double = difficulty == .warm ? 0.5 : (difficulty == .tough ? 1.5 : 1.0)
        var pos = 0.0, neg = 0.0
        if s.relevant { pos += 8 }
        if s.question { pos += 6 }
        if s.acknowledged { pos += 5 }
        if s.words > 0 && s.words <= 35 { pos += 4 }
        neg += Double(min(2, s.hype.count)) * 10
        neg += Double(min(3, s.hedges.count)) * 4
        if cutOff || s.words > (difficulty.cutInWords ?? 110) { neg += 10 }
        if turn == 1 && !(s.introduced || s.reason) { neg += 6 }
        let delta = pos - neg * negScale
        interest = max(0, min(100, interest + Int(delta.rounded())))
        let weak = delta < 0
        weakStreak = weak ? weakStreak + 1 : 0

        // They're wrapping up.
        if s.goodbye && !s.nextStep {
            return Beat(line: pick(["Alright. Bye.", "Okay, take care.", "Yep. Bye now."]), intent: "Say a short goodbye.", interest: interest, endCall: true, outcome: nil)
        }

        // Hang up.
        let limit = difficulty == .tough ? 2 : (difficulty == .realistic ? 3 : 5)
        if interest <= 5 || weakStreak >= limit {
            let l = s.hype.isEmpty ? pick(["Yeah, I'm not interested. Take care.", "Look, I gotta go. Not for me.", "I'm gonna pass. Bye."]) :
                pick(["Sounds like a sales pitch. Not interested, bye.", "Yeah, I get these calls every day. No thanks."])
            return Beat(line: l, intent: "Politely but firmly end the call and hang up. Not interested.", interest: interest, endCall: true, outcome: .hungUp)
        }

        // Cut in on a long answer.
        if cutOff {
            let l = pick(["Hold on, hold on. What exactly are you selling?", "Sorry, I'm gonna stop you. What's the point here?", "Okay, slow down. What do you actually want from me?"])
            return Beat(line: l, intent: "Interrupt: the caller is rambling. Ask them to get to the point.", interest: interest, endCall: false, outcome: nil)
        }

        // Did they handle the objection on the table?
        if let p = pending {
            let answered = !weak && (s.acknowledged || s.question || s.relevant || (p.key == "price" && s.gavePrice) || (p.key == "who" && (s.introduced || s.reason)))
            if answered { handled += 1; pending = nil }
        }

        // They asked for a next step.
        if s.nextStep {
            proposedStep = true
            if interest >= neededInterest && handled >= neededHandled {
                return Beat(line: persona.agreeLine, intent: "Agree to the next step they proposed, with a specific day and time, and a small condition.", interest: max(interest, 75), endCall: true, outcome: .meeting)
            }
            if interest >= neededInterest - 15 {
                let l = pick(["I don't know. Just send me something first.", "Let me think about it. Send me an email.", "Maybe. Call me back next week, I'm busy."])
                return Beat(line: l, intent: "Stall instead of agreeing. Not convinced yet, push them to just send info.", interest: interest, endCall: false, outcome: .sendInfo)
            }
        }

        // Keep the pending objection alive if they dodged it.
        if let p = pending, weak {
            return Beat(line: pick(p.lines), intent: "Repeat your concern, a bit more annoyed, because they didn't address it.", interest: interest, endCall: false, outcome: nil)
        }

        var prefix = ""
        if !weak && handled > 0 && Int.random(in: 0..<3) == 0 { prefix = pick(persona.warmLines) + " " }

        if pending == nil, !queue.isEmpty {
            let o = queue.removeFirst()
            pending = o
            raised += 1
            return Beat(line: prefix + pick(o.lines), intent: (prefix.isEmpty ? "" : "Warm up slightly, then ") + "raise this objection in your own words: \(o.key).", interest: interest, endCall: false, outcome: nil)
        }

        // Objections done: let them lead to a close.
        if interest >= neededInterest {
            let l = pick(["Okay. So what are you proposing?", "Alright, so what's the next step here?", "So what would that look like for me?"])
            return Beat(line: prefix + l, intent: "You're interested now. Ask what the next step would be.", interest: interest, endCall: false, outcome: nil)
        }
        let l = pick(["How long does something like that take?", "And what would I actually get?", "Okay, and why should I care?", "Mm-hm. And?", "So what's different about you?"])
        return Beat(line: prefix + l, intent: "Still lukewarm. Ask a skeptical follow-up question.", interest: interest, endCall: false, outcome: nil)
    }
}

// MARK: - Apple on-device model (iPhone 15 Pro and newer, iOS 26). Free and offline.

enum AppleAI {
    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if case .available = SystemLanguageModel.default.availability { return true }
        }
        #endif
        return false
    }

    static var statusText: String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available: return "On. The prospect uses Apple's on-device AI."
            case .unavailable(let r):
                switch r {
                case .deviceNotEligible: return "This iPhone doesn't support Apple Intelligence, so the prospect uses scripted replies."
                case .appleIntelligenceNotEnabled: return "Turn on Apple Intelligence in Settings for more natural replies."
                case .modelNotReady: return "Apple Intelligence is still downloading. Using scripted replies for now."
                @unknown default: return "Using scripted replies."
                }
            @unknown default: return "Using scripted replies."
            }
        }
        #endif
        return "Needs iOS 26 on an iPhone 15 Pro or newer. Using scripted replies."
    }

    static func generate(instructions: String, prompt: String) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard isAvailable else { return nil }
            do {
                let session = LanguageModelSession(instructions: instructions)
                let r = try await session.respond(to: prompt)
                return r.content
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }

    /// Rewrites the scripted beat so it answers what the caller actually said.
    static func naturalLine(persona: Persona, difficulty: Difficulty, transcript: [Turn], beat: Beat) async -> String? {
        let recent = transcript.suffix(8).map { ($0.speaker == .prospect ? "YOU" : "CALLER") + ": " + $0.text }.joined(separator: "\n")
        let instr = """
        You are \(persona.name) at \(persona.business), answering a phone call from a stranger. \(persona.bio)
        Talk like a real person on the phone: 1 or 2 short sentences, contractions, plain words. Never mention AI, never narrate, no quotes, no stage directions, no name labels.
        """
        let prompt = """
        Call so far:
        \(recent)

        Your next line must do this: \(beat.intent)
        Example of the idea: \(beat.line)
        Reply to what the CALLER just said, in your own words. Output only the words you say out loud.
        """
        guard var out = await generate(instructions: instr, prompt: prompt) else { return nil }
        out = out.trimmingCharacters(in: .whitespacesAndNewlines)
        for p in ["YOU:", "You:", persona.name + ":", persona.name.split(separator: " ").first.map { String($0) + ":" } ?? ""] where !p.isEmpty && out.hasPrefix(p) {
            out = String(out.dropFirst(p.count)).trimmingCharacters(in: .whitespaces)
        }
        out = out.trimmingCharacters(in: CharacterSet(charactersIn: "\"“”"))
        if out.isEmpty || out.count > 280 { return nil }
        return out
    }
}
