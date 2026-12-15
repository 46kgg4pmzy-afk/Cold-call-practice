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
    static var me: String { Prefs.myName.isEmpty ? "[je naam]" : Prefs.myName }

    static func openers(for p: Persona, me: String) -> String {
        let first = p.name.split(separator: " ").first.map(String.init) ?? p.name
        let name = me.isEmpty ? "[je naam]" : me
        switch p.id {
        case "youssef": return "Hey \(first), met \(name). Ik hou het kort, je staat vast te knippen. Ik maak websites voor barbershops waar klanten zelf online een plek boeken. Hoe regel je dat nu met afspraken?"
        case "linh": return "Goedemiddag, met \(name). Ik help nagelstudio's om online boekingen binnen te halen zonder commissie per boeking. Mag ik vragen hoe uw klanten nu meestal boeken?"
        case "henk": return "Goedemiddag meneer De Vries, met \(name). Ik zal eerlijk zijn, dit is een koud telefoontje. Ik maak websites voor fietsenmakers, zodat mensen reparaties online inplannen. Krijgt u veel telefoontjes over openingstijden?"
        case "mark": return "Hoi Mark, met \(name). Eerlijk gezegd: dit is een koud telefoontje. Ik bouw websites voor barbershops met online boeken en aanbetaling tegen no-shows. Mag ik vragen hoe nieuwe klanten jullie nu vinden?"
        case "sanne": return "Hoi Sanne, met \(name)! Ik zag je Instagram, echt mooi werk. Ik help nagelstylisten om klanten zelf te laten boeken, zodat je niet de hele avond appjes beantwoordt. Hoe regel je je afspraken nu?"
        default: return "Hoi \(first), met \(name). Ik hou het kort. Ik maak websites voor zaken zoals \(p.business). Mag ik vragen hoe nieuwe klanten jullie nu vinden?"
        }
    }

    /// Eén rustige zin om weer op gang te komen, gekozen op basis van wat de klant net zei.
    static func stuckLine(lastProspect: String, pendingKey: String?) -> (line: String, tip: String) {
        let t = lastProspect.lowercased()
        let key = pendingKey ?? ""
        if key == "who" || t.contains("wie ") || t.contains("met wie") || t.contains("welk bedrijf") || t.contains("waar gaat") {
            return ("Met \(me). Ik maak websites voor lokale ondernemers, en ik bel omdat ik een korte vraag had over hoe klanten jullie vinden.", "Naam, wat je doet, waarom je belt. In één adem, en dan stoppen.")
        }
        if key == "price" || t.contains("kost") || t.contains("hoeveel") || t.contains("budget") || t.contains("geld") || t.contains("bedrag") {
            return ("De meeste sites die ik maak liggen \(Prefs.price), afhankelijk van wat je nodig hebt. Mag ik eerst vragen wat de site voor je zou moeten doen?", "Noem een echte prijs, en stel daarna meteen een vraag terug.")
        }
        if key == "email" || t.contains("stuur") || t.contains("mail") || t.contains("appje") || t.contains("dm") {
            return ("Doe ik. Zodat het ook echt nuttig is: wat is het belangrijkste dat een website voor jou zou moeten doen?", "Ga akkoord, en stel één vraag zodat de mail niet het einde van het gesprek is.")
        }
        if key == "busy" || t.contains("druk") || t.contains("klant") || t.contains("kort") || t.contains("knippen") {
            return ("Snap ik helemaal. Kan ik je later vandaag beter bellen, of zal ik het nu in dertig seconden doen?", "Respecteer hun tijd en laat ze kiezen.")
        }
        if key == "noneed" || key == "haveone" || t.contains("nodig") || t.contains("al een") || t.contains("instagram") || t.contains("treatwell") || t.contains("werkt") {
            return ("Logisch, en het klinkt alsof het goed loopt. Uit nieuwsgierigheid: wat gebeurt er als iemand je 's avonds op Google vindt?", "Geef ze eerst gelijk. Vraag dan naar één concreet gat.")
        }
        if key == "burned" || key == "different" || key == "proof" || t.contains("anders") || t.contains("vertrouwen") || t.contains("laten zien") || t.contains("voorbeelden") {
            return ("Terechte vraag. Ik laat het je liever zien dan dat ik het vertel. Mag ik twee sites sturen die ik gemaakt heb, en dan deze week tien minuten bellen?", "Ga niet in discussie. Bied bewijs en een kleine vervolgstap.")
        }
        if key == "maybe" || t.contains("nadenken") || t.contains("misschien") || t.contains("feestdagen") {
            return ("Natuurlijk. Zullen we alvast een kwartiertje volgende week inplannen? Als het niks voor je is, zeg je het gewoon af.", "Maak van een vaag misschien een concreet, vrijblijvend moment.")
        }
        return ("Sorry, ik begin even opnieuw. Kort gezegd: ik help zaken zoals die van jou aan meer klanten via hun website. Is dat iets waar je weleens over nadenkt?", "Opnieuw beginnen mag. Zeg de korte versie en stel een vraag.")
    }

    static func review(turns: [Turn], persona: Persona, difficulty: Difficulty, brain: ProspectBrain, outcome: Outcome, stuck: Int, nudges: Int) -> Report {
        var r = Report()
        r.outcome = outcome
        let mine = turns.filter { $0.speaker == .me }
        guard !mine.isEmpty else {
            r.verdict = "Je kwam deze keer niet aan het woord."
            r.drill = "Zeg je opening drie keer hardop voordat je opnieuw belt: je naam, wat je doet, één vraag."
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
        let all = " " + mine.map { $0.text.lowercased() }.joined(separator: " ") + " "
        func count(_ w: String) -> Int { all.components(separatedBy: w).count - 1 }
        let youCount = count(" je ") + count(" jij ") + count(" jouw ") + count(" u ") + count(" uw ") + count(" jullie ")
        let meCount = count(" ik ") + count(" wij ") + count(" we ") + count(" mijn ") + count(" ons ") + count(" onze ")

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
        r.scores = [("Zelfvertrouwen", clamp(confidence)), ("Klinkt natuurlijk", clamp(natural)), ("Niet verkoperig", clamp(notSalesy)), ("Kort en duidelijk", clamp(clear)), ("Bezwaren", clamp(objections)), ("Vervolgstap", clamp(step))]
        r.average = (Double(r.scores.reduce(0) { $0 + $1.1 }) / Double(r.scores.count) * 10).rounded() / 10

        switch outcome {
        case .meeting: r.verdict = r.average >= 7 ? "Afspraak binnen, en je klonk als een pro." : "Je hebt de afspraak. Nu nog zorgen dat het makkelijker klinkt."
        case .hungUp: r.verdict = hypeN > 0 ? "Ze hingen op. Het begon te klinken als een verkooppraatje." : (r.avgWords > 45 ? "Ze hingen op. Je antwoorden waren te lang voor een drukke ondernemer." : "Ze hingen op voordat je hun aandacht had.")
        case .sendInfo, .callback: r.verdict = "Bijna. Je kreeg een zacht misschien, geen echte vervolgstap."
        default: r.verdict = "Geen vervolgstap deze keer. Hier is wat je er wel een oplevert."
        }

        let first = sig.first!.1
        if first.introduced && first.reason { r.wins.append("Je opening zei wie je bent en waarom je belt.") }
        if r.questions >= 2 { r.wins.append("Je stelde \(r.questions) vragen, waardoor het een gesprek bleef in plaats van een pitch.") }
        if hypeN == 0 { r.wins.append("Geen verkooptaal. Je klonk als een mens, niet als een reclame.") }
        if r.avgWords <= 35 { r.wins.append("Je hield je antwoorden kort (gemiddeld \(r.avgWords) woorden).") }
        if brain.handled > 0 { r.wins.append("Je kwam langs \(brain.handled) bezwa\(brain.handled == 1 ? "ar" : "ren").") }
        if brain.proposedStep { r.wins.append("Je vroeg om een concrete vervolgstap.") }
        if sig.contains(where: { $0.1.relevant }) { r.wins.append("Je had het over iets dat ertoe doet voor \(persona.business).") }
        r.wins = Array(r.wins.prefix(3))

        var fixes: [(Int, Fix)] = []
        for (i, (t, s)) in sig.enumerated() {
            let said = t.text
            if !s.hype.isEmpty {
                fixes.append((10, Fix(said: said, why: "\"\(s.hype[0])\" is verkooptaal. Ondernemers haken af zodra ze dat horen.", tryInstead: "Zeg gewoon wat er voor ze verandert, zoals meer boekingen of geen commissie meer aan Treatwell.")))
            } else if i == 0 && !(s.introduced && s.reason) {
                fixes.append((9, Fix(said: said, why: "Je opening zei niet wie je bent en waarom je belt, dus moesten ze ernaar vragen.", tryInstead: openers(for: persona, me: Prefs.myName))))
            } else if t.cutOff || s.words > 60 {
                fixes.append((8, Fix(said: said, why: "\(s.words) woorden achter elkaar. Aan de telefoon klinkt alles boven de 40 als een speech.", tryInstead: "Zeg je punt in één zin, stel dan een vraag en hou je mond.")))
            } else if s.hedges.contains(where: { ["sorry dat ik stoor", "sorry voor het storen", "sorry dat ik bel", "ik wilde even", "ik wilde alleen", "ik vroeg me af", "als je tijd hebt", "als u tijd heeft"].contains($0) }) {
                fixes.append((7, Fix(said: said, why: "Sorry zeggen dat je belt laat klinken alsof je er niet hoort.", tryInstead: "Laat het sorry weg. \"Ik hou het kort\" respecteert hun tijd en klinkt zelfverzekerd.")))
            } else if s.hedges.count >= 2 {
                fixes.append((6, Fix(said: said, why: "Woorden als \"\(s.hedges.joined(separator: "\", \""))\" laten je onzeker klinken over je eigen aanbod.", tryInstead: "Zeg het als een feit. In plaats van \"ik denk dat ik misschien kan helpen\": \"Ik help zaken zoals die van jou precies daarmee.\"")))
            } else if t.midPauses >= 2 {
                fixes.append((5, Fix(said: said, why: "Je viel hier \(t.midPauses) keer stil midden in een zin. Daar klinkt het alsof je vastloopt.", tryInstead: "Als je de draad kwijt bent: stop en stel een vraag. \"Mag ik vragen hoe je dat nu regelt?\"")))
            }
        }
        r.fixes = fixes.sorted { $0.0 > $1.0 }.prefix(4).map { $0.1 }

        r.opener = openers(for: persona, me: Prefs.myName)
        let worst = r.scores.min { $0.1 < $1.1 }?.0 ?? ""
        switch worst {
        case "Zelfvertrouwen": r.drill = "Zeg je opening vijf keer hardop, en laat je stem aan het eind van elke zin zakken in plaats van omhoog gaan. Doe daarna één gesprek op Warm."
        case "Klinkt natuurlijk", "Niet verkoperig": r.drill = "Leg in twee zinnen aan een vriend uit wat je doet, zonder zakelijke woorden. Dat is je pitch."
        case "Kort en duidelijk": r.drill = "Volgende gesprek: elk antwoord is één zin plus één vraag. Niet meer."
        case "Bezwaren": r.drill = "Open het tabblad Leren, kies twee bezwaren uit dit gesprek en zeg de antwoorden elk drie keer hardop."
        default: r.drill = "Bepaal vóór je volgende gesprek precies om welke vervolgstap je vraagt: een dag, een tijd en hoe lang. Vraag er dan ook om."
        }
        return r
    }

    /// Laat het model op de iPhone de zwakste zinnen natuurlijk herschrijven.
    static func improveFixes(_ r: inout Report, persona: Persona) async {
        guard AppleAI.isAvailable else { return }
        for i in r.fixes.indices {
            let f = r.fixes[i]
            let instr = "Je coacht een freelance webdesigner bij koude telefoontjes naar Nederlandse ondernemers. Herschrijf zinnen zodat ze rustig, zelfverzekerd, kort en menselijk klinken, nooit verkoperig. Schrijf in gewoon gesproken Nederlands. Geef alleen de nieuwe zin, maximaal 35 woorden, zonder aanhalingstekens. Prijzen in euro's."
            let prompt = "Ze belden \(persona.name) van \(persona.business). Ze zeiden: \(f.said)\nProbleem: \(f.why)\nSchrijf wat ze in plaats daarvan kunnen zeggen."
            if let out = await AppleAI.generate(instructions: instr, prompt: prompt)?.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "\"“”")), !out.isEmpty, out.count < 300 {
                r.fixes[i].tryInstead = out
            }
        }
    }
}
