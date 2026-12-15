import Foundation

struct Fix: Identifiable {
    let id = UUID()
    let said: String
    let why: String
    var tryInstead: String
}

struct Report {
    var verdict = ""
    var scores: [(String, Int)] = []
    var average: Double = 0
    var wins: [String] = []
    var fixes: [Fix] = []
    var fillers: [String: Int] = [:]
    var hedges: [String: Int] = [:]
    var hype: [String: Int] = [:]
    var avgWords = 0
    var longest = 0
    var questions = 0
    var avgStartDelay: Double = 0
    var midPauses = 0
    var stuckOrQuiet = 0
    var opener = ""
    var drill = ""
    var outcome: Outcome = .none
}

enum Coach {
    static func openers(for p: Persona, me: String) -> String {
        let first = p.name.split(separator: " ").first.map(String.init) ?? p.name
        let name = me.isEmpty ? "[your name]" : me
        switch p.id {
        case "mike": return "Hey \(first), it's \(name). I'll be quick since you're probably on a job. I help plumbers get more of the emergency calls that come from Google. Are you the one who handles that side of things?"
        case "linda": return "Hi Linda, it's \(name). I work with dental offices on getting new patients to book online instead of calling the front desk. Quick question, how do most new patients book with you right now?"
        case "tony": return "Hey Tony, it's \(name), not an order, sorry. I help pizza places take orders online directly so they're not paying DoorDash fees on every one. Got thirty seconds, or is it the rush?"
        case "dana": return "Hi Dana, it's \(name). I'll be straight with you, this is a cold call. I build websites for landscapers that show off before and after photos and bring in quote requests. Can I ask how most of your new clients find you?"
        case "priya": return "Hi Priya, it's \(name)! I love your Instagram. I help boutiques sell online when the shop's closed, without living in their DMs. How are you handling online orders right now?"
        default: return "Hi \(first), it's \(name). I'll be quick. I build websites for local businesses like \(p.business). Can I ask how most new customers find you right now?"
        }
    }

    /// One calm line to get unstuck, chosen from what the prospect last said.
    static func stuckLine(lastProspect: String, pendingKey: String?) -> (line: String, tip: String) {
        let t = lastProspect.lowercased()
        let key = pendingKey ?? ""
        if key == "who" || t.contains("who is") || t.contains("who's calling") || t.contains("what company") {
            return ("It's \(Prefs.myName.isEmpty ? "[your name]" : Prefs.myName). I build websites for local businesses, and I'm calling because I had a quick question about how customers find you.", "Name, what you do, why you're calling. One breath, then stop.")
        }
        if key == "price" || t.contains("cost") || t.contains("how much") || t.contains("bucks") || t.contains("budget") {
            return ("Most of my sites land between fifteen hundred and three thousand, depending on what you need. Can I ask what you'd want it to do for you first?", "Give a real range, then turn it back into a question.")
        }
        if key == "email" || t.contains("send") || t.contains("email") || t.contains("text me") {
            return ("Happy to. So I send you something that's actually useful, what's the one thing you'd want a website to do for you?", "Agree, then ask one question so the email isn't the end of the call.")
        }
        if key == "busy" || t.contains("busy") || t.contains("job") || t.contains("rush") || t.contains("quick") {
            return ("Totally get it. Is there a better time later today, or should I take thirty seconds now?", "Respect their time and give them the choice.")
        }
        if key == "noneed" || key == "haveone" || t.contains("don't need") || t.contains("already") || t.contains("happy with") || t.contains("works") {
            return ("That makes sense, and it sounds like it's working. Out of curiosity, what happens when someone finds you on Google at night?", "Agree with them first. Then ask about one specific gap.")
        }
        if key == "burned" || key == "different" || key == "proof" || t.contains("different") || t.contains("trust") || t.contains("show me") {
            return ("Fair question. I'd rather show you than tell you. Can I send you two sites I built and do ten minutes this week to walk through them?", "Don't argue. Offer proof and a small next step.")
        }
        if key == "maybe" || t.contains("think about") || t.contains("maybe") || t.contains("after the holidays") {
            return ("Of course. To make it easy, could we pencil in fifteen minutes next week, and you can cancel if it's not a fit?", "Turn a vague maybe into a specific, low-pressure time.")
        }
        if key == "gatekeeper" || t.contains("doctor") || t.contains("decide") {
            return ("Got it. What's usually the best way to get ten minutes with him, and is there anything you'd want me to cover?", "Make the gatekeeper your helper, not your obstacle.")
        }
        return ("Sorry, let me back up. The short version: I help businesses like yours get more calls from their website. Is that something you've thought about?", "It's fine to restart. Say the short version and ask a question.")
    }

    static func review(turns: [Turn], persona: Persona, difficulty: Difficulty, brain: ProspectBrain, outcome: Outcome, stuck: Int, nudges: Int) -> Report {
        var r = Report()
        r.outcome = outcome
        let mine = turns.filter { $0.speaker == .me }
        guard !mine.isEmpty else {
            r.verdict = "You didn't get a word in this time."
            r.drill = "Say your opener out loud three times before you call again: your name, what you do, one question."
            r.opener = openers(for: persona, me: Prefs.myName)
            return r
        }
        var sig: [(Turn, Signals)] = []
        for t in mine { sig.append((t, Signals.analyze(t.text, relevantWords: persona.relevant))) }
        func tally(_ a: [String]) -> [String: Int] { a.reduce(into: [:]) { $0[$1, default: 0] += 1 } }
        r.fillers = tally(sig.flatMap { $0.1.fillers })
        r.hedges = tally(sig.flatMap { $0.1.hedges })
        r.hype = tally(sig.flatMap { $0.1.hype })
        let words = sig.map { $0.1.words }
        r.avgWords = words.reduce(0, +) / max(1, words.count)
        r.longest = words.max() ?? 0
        r.questions = sig.filter { $0.1.question }.count
        let delays = mine.compactMap { $0.startDelay }.filter { $0 >= 0 && $0 < 60 }
        r.avgStartDelay = delays.isEmpty ? 0 : (delays.reduce(0, +) / Double(delays.count) * 10).rounded() / 10
        r.midPauses = mine.reduce(0) { $0 + $1.midPauses }
        r.stuckOrQuiet = stuck + nudges
        let cutOffs = mine.filter { $0.cutOff }.count
        let hedgeN = r.hedges.values.reduce(0, +), hypeN = r.hype.values.reduce(0, +), fillN = r.fillers.values.reduce(0, +)

        func clamp(_ v: Double) -> Int { max(1, min(10, Int(v.rounded()))) }
        let all = mine.map { $0.text.lowercased() }.joined(separator: " ")
        func count(_ w: String) -> Int { all.components(separatedBy: w).count - 1 }
        let youCount = count(" you ") + count(" your ")
        let meCount = count(" i ") + count(" we ") + count(" my ") + count(" our ")

        let confidence = 10 - Double(hedgeN) * 1.2 - Double(r.midPauses) * 0.7 - Double(stuck) - Double(nudges) * 1.5 - (r.avgStartDelay > 3 ? 1.5 : 0)
        let natural = 10 - Double(hypeN) * 2 - (r.avgWords > 45 ? 2 : 0) - (r.longest > 80 ? 1.5 : 0) - Double(fillN) * 0.5
        let notSalesy = 10 - Double(hypeN) * 2.5 - (r.questions == 0 ? 3 : 0) - (meCount > youCount ? 2 : 0)
        let clear = (r.avgWords <= 30 ? 9.0 : r.avgWords <= 45 ? 7 : r.avgWords <= 60 ? 5 : 3) - Double(cutOffs) * 1.5
        let objections = brain.raised == 0 ? 6.0 : 2 + 8 * Double(brain.handled) / Double(max(1, brain.raised))
        var step: Double
        switch outcome {
        case .meeting: step = 10
        case .callback, .sendInfo: step = 5
        case .none, .rejected: step = 3
        case .hungUp: step = 1
        }
        if brain.proposedStep && outcome != .meeting { step += 2 }
        r.scores = [("Confidence", clamp(confidence)), ("Sounds natural", clamp(natural)), ("Not salesy", clamp(notSalesy)), ("Clear and short", clamp(clear)), ("Handled objections", clamp(objections)), ("Got a next step", clamp(step))]
        r.average = (Double(r.scores.reduce(0) { $0 + $1.1 }) / Double(r.scores.count) * 10).rounded() / 10

        // Verdict
        switch outcome {
        case .meeting: r.verdict = r.average >= 7 ? "You booked it, and you sounded like a pro doing it." : "You booked the meeting. Now let's make it sound easier."
        case .hungUp: r.verdict = hypeN > 0 ? "They hung up. It started sounding like a sales pitch." : (r.avgWords > 45 ? "They hung up. Your answers ran too long for a busy owner." : "They hung up before you earned their attention.")
        case .sendInfo, .callback: r.verdict = "Close. You got a soft maybe, not a real next step."
        default: r.verdict = "No next step this time. Here's what will get you one."
        }

        // Wins
        let first = sig.first!.1
        if first.introduced && first.reason { r.wins.append("Your opener said who you are and why you're calling.") }
        if r.questions >= 2 { r.wins.append("You asked \(r.questions) questions, which keeps it a conversation instead of a pitch.") }
        if hypeN == 0 { r.wins.append("No hype words. You sounded like a person, not an ad.") }
        if r.avgWords <= 35 { r.wins.append("You kept your answers short (\(r.avgWords) words on average).") }
        if brain.handled > 0 { r.wins.append("You got past \(brain.handled) objection\(brain.handled == 1 ? "" : "s").") }
        if brain.proposedStep { r.wins.append("You asked for a specific next step.") }
        if sig.contains(where: { $0.1.relevant }) { r.wins.append("You talked about something that matters to \(persona.business).") }
        r.wins = Array(r.wins.prefix(3))

        // Fixes: the worst lines first
        var fixes: [(Int, Fix)] = []
        for (i, (t, s)) in sig.enumerated() {
            let said = t.text
            if !s.hype.isEmpty {
                fixes.append((10, Fix(said: said, why: "\"\(s.hype[0])\" is a sales word. Owners tune out the moment they hear it.", tryInstead: "Say the plain result instead: what changes for them, like more calls or fewer DoorDash fees.")))
            } else if i == 0 && !(s.introduced && s.reason) {
                fixes.append((9, Fix(said: said, why: "Your opener didn't say who you are and why you're calling, so they had to ask.", tryInstead: openers(for: persona, me: Prefs.myName))))
            } else if t.cutOff || s.words > 60 {
                fixes.append((8, Fix(said: said, why: "\(s.words) words in one go. On the phone, anything over about 40 sounds like a speech.", tryInstead: "Make your one point in a sentence, then ask a question and stop talking.")))
            } else if s.hedges.contains(where: { ["sorry to bother", "sorry for bothering", "just wanted", "i was wondering", "if you have time"].contains($0) }) {
                fixes.append((7, Fix(said: said, why: "Apologizing for calling makes you sound like you don't belong there.", tryInstead: "Drop the apology. \"I'll be quick\" respects their time and sounds confident.")))
            } else if s.hedges.count >= 2 {
                fixes.append((6, Fix(said: said, why: "Hedges like \"\(s.hedges.joined(separator: "\", \""))\" make you sound unsure of your own offer.", tryInstead: "Say it as a fact. Instead of \"I think maybe I could help,\" try \"I help businesses like yours with exactly that.\"")))
            } else if t.midPauses >= 2 {
                fixes.append((5, Fix(said: said, why: "You paused mid-sentence \(t.midPauses) times here, which is where it sounds like you got stuck.", tryInstead: "When you lose the thread, stop and ask a question: \"Can I ask how you handle that now?\"")))
            }
        }
        r.fixes = fixes.sorted { $0.0 > $1.0 }.prefix(4).map { $0.1 }

        r.opener = openers(for: persona, me: Prefs.myName)
        let worst = r.scores.min { $0.1 < $1.1 }?.0 ?? ""
        switch worst {
        case "Confidence": r.drill = "Say your opener out loud five times, ending each sentence with your voice going down, not up. Then do one call on Warm."
        case "Sounds natural", "Not salesy": r.drill = "Explain what you do to an imaginary friend in two sentences, no business words. That's your pitch."
        case "Clear and short": r.drill = "Next call, every answer is one sentence plus one question. Nothing more."
        case "Handled objections": r.drill = "Open the Learn tab, pick two objections from this call, and say the responses out loud three times each."
        default: r.drill = "Before your next call, decide the exact next step you'll ask for: a day, a time, and how long. Then ask for it."
        }
        return r
    }

    /// Uses the on-device model to rewrite the worst lines in a natural voice.
    static func improveFixes(_ r: inout Report, persona: Persona) async {
        guard AppleAI.isAvailable else { return }
        for i in r.fixes.indices {
            let f = r.fixes[i]
            let instr = "You coach a freelance web designer on cold calls. Rewrite lines so they sound calm, confident, short and human, never salesy. Output only the new line, under 35 words, no quotes."
            let prompt = "They were calling \(persona.name) at \(persona.business). They said: \(f.said)\nProblem: \(f.why)\nWrite what they should say instead."
            if let out = await AppleAI.generate(instructions: instr, prompt: prompt)?.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "\"“”")), !out.isEmpty, out.count < 300 {
                r.fixes[i].tryInstead = out
            }
        }
    }
}
