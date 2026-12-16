import SwiftUI

enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case warm, realistic, tough
    var id: String { rawValue }
    var label: String {
        switch self { case .warm: "Warm"; case .realistic: "Realistisch"; case .tough: "Pittig" }
    }
    var note: String {
        switch self {
        case .warm: "Staat open voor een gesprek. Een paar milde bezwaren. Goed om je opening soepel te krijgen."
        case .realistic: "Druk en op hun hoede. Meerdere bezwaren, onderbreekt je als je doorratelt. Zoals de meeste echte gesprekken."
        case .tough: "Onderbreekt je, test je, en hangt op als je klinkt als een script of te opdringerig bent."
        }
    }
    /// Seconds of silence after the prospect speaks before they say "Hello?"
    var nudgeAfter: Double? {
        switch self { case .warm: nil; case .realistic: 9; case .tough: 6 }
    }
    /// Words in one answer before the prospect cuts in.
    var cutInWords: Int? {
        switch self { case .warm: nil; case .realistic: 75; case .tough: 50 }
    }
    var startInterest: Int {
        switch self { case .warm: 45; case .realistic: 30; case .tough: 20 }
    }
}

struct Objection {
    let key: String
    let lines: [String]
}

struct Persona: Identifiable {
    let id: String
    let name: String
    let business: String
    let initials: String
    let color: Color
    let greeting: String
    let bio: String
    let pitch: Double       // voice pitch for text-to-speech
    let voiceHint: String   // "male" or "female", used to pick a voice
    /// Words that show the caller did their homework about this kind of business.
    let relevant: [String]
    let objections: [Objection]
    let warmLines: [String]
    let agreeLine: String
}

enum Speaker: String, Codable { case me, prospect, system }

struct Turn: Identifiable, Codable {
    var id = UUID()
    let speaker: Speaker
    var text: String
    /// Seconds before the caller started talking (caller turns only).
    var startDelay: Double? = nil
    /// Pauses over 1.2s in the middle of the caller's answer.
    var midPauses: Int = 0
    var cutOff: Bool = false
}

enum Outcome: String, Codable {
    case meeting = "Afspraak gemaakt"
    case callback = "Mag terugbellen"
    case sendInfo = "Wil info ontvangen"
    case rejected = "Afgewezen"
    case hungUp = "Opgehangen"
    case none = "Geen vervolgstap"
}

struct CallRecord: Identifiable, Codable {
    var id = UUID()
    let date: Date
    let who: String
    let difficulty: Difficulty
    let outcome: Outcome
    let score: Double
    let seconds: Int
}

final class HistoryStore: ObservableObject {
    @Published var records: [CallRecord] = []
    private let key = "coldcall.history.nl.v1"
    init() {
        if let d = UserDefaults.standard.data(forKey: key),
           let r = try? JSONDecoder().decode([CallRecord].self, from: d) { records = r }
    }
    func add(_ r: CallRecord) {
        records.insert(r, at: 0)
        if records.count > 100 { records.removeLast(records.count - 100) }
        if let d = try? JSONEncoder().encode(records) { UserDefaults.standard.set(d, forKey: key) }
    }
}

enum Prefs {
    static let defaultOffer = "Ik maak snelle, moderne websites voor lokale ondernemers, zodat klanten je vinden op Google en direct vanaf hun telefoon kunnen bellen of boeken."
    static let defaultPrice = "tussen de 750 en 1.500 euro"
    static var price: String { let p = UserDefaults.standard.string(forKey: "price") ?? ""; return p.isEmpty ? defaultPrice : p }
    static var myName: String { UserDefaults.standard.string(forKey: "myName") ?? "" }
    static var offer: String { UserDefaults.standard.string(forKey: "offer") ?? defaultOffer }
    static var useAppleAI: Bool { UserDefaults.standard.object(forKey: "useAppleAI") as? Bool ?? true }
    static var neuralVoice: Bool { UserDefaults.standard.object(forKey: "neuralVoice") as? Bool ?? true }
    static var speechRate: Double { UserDefaults.standard.object(forKey: "speechRate") as? Double ?? 0.5 }
}
