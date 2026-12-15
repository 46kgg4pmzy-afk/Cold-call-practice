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

    static let hypeWords = ["gamechanger", "game changer", "revolutionair", "garantie", "gegarandeerd", "garanderen", "hoger niveau", "next level", "beperkte tijd", "unieke kans", "geweldige kans", "de beste van", "100%", "honderd procent", "cutting edge", "state of the art", "wereldklasse", "exclusief aanbod", "speciale aanbieding", "alleen vandaag", "nu of nooit", "no-brainer", "no brainer", "explosief", "omzet verdubbelen", "verdubbelen", "concurrentie verpletteren", "top notch", "fantastische deal", "skyrocket"]
    static let hedgeWords = ["ik denk", "misschien", "sorry dat ik stoor", "sorry voor het storen", "sorry dat ik bel", "ik wilde even", "ik wilde alleen", "ik vroeg me af", "als het uitkomt", "als dat oké is", "als dat goed is", "hopelijk", "waarschijnlijk", "een beetje", "ik weet niet", "ik weet het niet", "als je tijd hebt", "als u tijd heeft", "snapt u", "snap je wat ik bedoel", "of zo"]
    static let fillerWords = ["eh", "ehm", "uh", "uhm", "euh", "zeg maar", "weet je", "nou ja", "dus ja", "gewoon", "eigenlijk", "eigenlijk eigenlijk", "dinges", "enzo"]
    static let ackWords = ["snap ik", "begrijp ik", "dat begrijp ik", "terecht", "klopt", "helemaal goed", "logisch", "goed punt", "dat snap ik", "natuurlijk", "precies", "geen probleem", "dat is eerlijk", "fair", "heel begrijpelijk", "dat hoor ik vaker", "je hebt gelijk", "u heeft gelijk", "snap ik helemaal"]
    static let stepWords = ["afspraak", "minuten", "minuutjes", "kwartier", "kwartiertje", "maandag", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag", "morgen", "volgende week", "deze week", "terugbellen", "terug bellen", "langskomen", "langs komen", "even langs", "laten zien", "even bellen", "agenda", "schikt het", "uitkomt", "voorbeelden", "voorbeeld", "ontwerp", "mockup", "opzetje", "gratis ontwerp", "koffie"]
    static let byeWords = [" doei", " dag ", " daag", "fijne dag", "fijne middag", "fijne avond", "prettige dag", "bedankt voor uw tijd", "bedankt voor je tijd", "tot ziens", "tot later", "doeg"]

    static func analyze(_ raw: String, relevantWords: [String]) -> Signals {
        let cleaned = String(raw.lowercased().map { ($0.isLetter || $0.isNumber || "'%-€$ ".contains($0)) ? $0 : " " })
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
        let qStarts = ["hoe ", "wat ", "wanneer ", "wie ", "waar ", "waarom ", "welke ", "heb je", "heeft u", "hebt u", "ben je", "bent u", "is het", "zou je", "zou u", "kan ik vragen", "mag ik vragen", "doe je", "doet u", "krijg je", "krijgt u", "werk je", "werkt u", "gebruik je", "gebruikt u"]
        s.question = raw.contains("?") || qStarts.contains { t.contains(" " + $0) }
        s.introduced = t.contains(" mijn naam") || t.contains(" met ") || t.contains(" ik ben ") || t.contains(" spreekt met")
        s.reason = t.contains("website") || t.contains("webdesign") || t.contains("site") || t.contains("ik bel ") || t.contains("reden") || t.contains("waarom ik bel")
        s.relevant = relevantWords.contains { t.contains($0) }
        s.acknowledged = ackWords.contains { t.contains($0) }
        s.nextStep = stepWords.contains { t.contains($0) }
        s.goodbye = byeWords.contains { t.contains($0) }
        s.gavePrice = raw.contains("€") || t.contains("euro") || t.range(of: #"\d{3,}"#, options: .regularExpression) != nil || t.contains("honderd") || t.contains("duizend") || t.contains("vanaf") || t.contains("hangt af") || t.contains("tussen de")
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
            return Beat(line: "Oké, ik hang op. Doei.", intent: "Hang op omdat de beller stil viel.", interest: interest, endCall: true, outcome: .hungUp)
        }
        interest -= 6
        let l = nudges == 1 ? pick(["Hallo?", "Ben je er nog?", "Hallo? Hoor je me?"]) : pick(["Hallo? Ik heb wel wat anders te doen.", "…Hallo?"])
        return Beat(line: l, intent: "De beller is stil. Vraag of ze er nog zijn, een beetje ongeduldig.", interest: interest, endCall: false, outcome: nil)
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
            return Beat(line: pick(["Oké. Doei.", "Oké, fijne dag.", "Ja. Dag."]), intent: "Neem kort afscheid.", interest: interest, endCall: true, outcome: nil)
        }

        // Hang up.
        let limit = difficulty == .tough ? 2 : (difficulty == .realistic ? 3 : 5)
        if interest <= 5 || weakStreak >= limit {
            let l = s.hype.isEmpty ? pick(["Nee, ik heb geen interesse. Fijne dag.", "Kijk, ik moet gaan. Niks voor mij.", "Ik pas. Doei."]) :
                pick(["Dit klinkt als een verkooppraatje. Geen interesse, doei.", "Ja, ik krijg elke dag van dit soort telefoontjes. Nee, dank je."])
            return Beat(line: l, intent: "Beëindig het gesprek beleefd maar duidelijk en hang op. Geen interesse.", interest: interest, endCall: true, outcome: .hungUp)
        }

        // Cut in on a long answer.
        if cutOff {
            let l = pick(["Wacht even, wacht even. Wat verkoop je nou precies?", "Sorry, ik ga je even onderbreken. Waar wil je naartoe?", "Oké, rustig aan. Wat wil je nou eigenlijk van me?"])
            return Beat(line: l, intent: "Onderbreek: de beller ratelt door. Vraag ze om to the point te komen.", interest: interest, endCall: false, outcome: nil)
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
                return Beat(line: persona.agreeLine, intent: "Ga akkoord met de voorgestelde vervolgstap, met een concrete dag en tijd en een kleine voorwaarde.", interest: max(interest, 75), endCall: true, outcome: .meeting)
            }
            if interest >= neededInterest - 15 {
                let l = pick(["Weet ik niet. Stuur eerst maar wat op.", "Ik ga erover nadenken. Stuur maar een mailtje.", "Misschien. Bel volgende week maar terug, ik heb het druk."])
                return Beat(line: l, intent: "Hou het af in plaats van akkoord te gaan. Nog niet overtuigd, laat ze liever info sturen.", interest: interest, endCall: false, outcome: .sendInfo)
            }
        }

        // Keep the pending objection alive if they dodged it.
        if let p = pending, weak {
            return Beat(line: pick(p.lines), intent: "Herhaal je bezwaar, iets geïrriteerder, omdat ze er niet op ingingen.", interest: interest, endCall: false, outcome: nil)
        }

        var prefix = ""
        if !weak && handled > 0 && Int.random(in: 0..<3) == 0 { prefix = pick(persona.warmLines) + " " }

        if pending == nil, !queue.isEmpty {
            let o = queue.removeFirst()
            pending = o
            raised += 1
            return Beat(line: prefix + pick(o.lines), intent: (prefix.isEmpty ? "" : "Wordt iets positiever, en ") + "breng dit bezwaar in je eigen woorden: \(o.key).", interest: interest, endCall: false, outcome: nil)
        }

        // Objections done: let them lead to a close.
        if interest >= neededInterest {
            let l = pick(["Oké. Wat stel je dan voor?", "Goed, wat is dan de volgende stap?", "En hoe zou dat er voor mij uitzien?"])
            return Beat(line: prefix + l, intent: "Je bent nu geïnteresseerd. Vraag wat de volgende stap is.", interest: interest, endCall: false, outcome: nil)
        }
        let l = pick(["Hoe lang duurt zoiets?", "En wat krijg ik dan precies?", "Oké, en waarom zou mij dat iets kunnen schelen?", "Hm-hm. En?", "En wat is er anders aan jou?"])
        return Beat(line: prefix + l, intent: "Nog lauw. Stel een sceptische vervolgvraag.", interest: interest, endCall: false, outcome: nil)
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
            case .available: return "Aan. De klant praat met Apple Intelligence op je iPhone."
            case .unavailable(let r):
                switch r {
                case .deviceNotEligible: return "Deze iPhone ondersteunt geen Apple Intelligence, dus de klant gebruikt vaste antwoorden."
                case .appleIntelligenceNotEnabled: return "Zet Apple Intelligence aan in Instellingen voor natuurlijkere antwoorden."
                case .modelNotReady: return "Apple Intelligence wordt nog gedownload. Voorlopig vaste antwoorden."
                @unknown default: return "Vaste antwoorden."
                }
            @unknown default: return "Vaste antwoorden."
            }
        }
        #endif
        return "Vereist iOS 26 op een iPhone 15 Pro of nieuwer. Vaste antwoorden."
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
        let recent = transcript.suffix(8).map { ($0.speaker == .prospect ? "JIJ" : "BELLER") + ": " + $0.text }.joined(separator: "\n")
        let instr = """
        Je bent \(persona.name) van \(persona.business) en je neemt de telefoon op. Een onbekende belt je. \(persona.bio)
        Praat in het Nederlands zoals een echt persoon aan de telefoon: 1 of 2 korte zinnen, spreektaal, gewone woorden. Noem nooit AI, beschrijf nooit wat je doet, geen aanhalingstekens, geen regieaanwijzingen, geen naam ervoor.
        """
        let prompt = """
        Gesprek tot nu toe:
        \(recent)

        Je volgende zin moet dit doen: \(beat.intent)
        Voorbeeld van het idee: \(beat.line)
        Reageer op wat de BELLER net zei, in je eigen woorden, in het Nederlands. Geef alleen de woorden die je hardop zegt.
        """
        guard var out = await generate(instructions: instr, prompt: prompt) else { return nil }
        out = out.trimmingCharacters(in: .whitespacesAndNewlines)
        for p in ["JIJ:", "Jij:", persona.name + ":", persona.name.split(separator: " ").first.map { String($0) + ":" } ?? ""] where !p.isEmpty && out.hasPrefix(p) {
            out = String(out.dropFirst(p.count)).trimmingCharacters(in: .whitespaces)
        }
        out = out.trimmingCharacters(in: CharacterSet(charactersIn: "\"“”"))
        if out.isEmpty || out.count > 280 { return nil }
        return out
    }
}
