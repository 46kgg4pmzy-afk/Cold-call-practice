import SwiftUI

@main
struct ColdCallApp: App {
    @StateObject private var history = HistoryStore()
    var body: some Scene {
        WindowGroup {
            TabView {
                PracticeView()
                    .tabItem { Label("Oefenen", systemImage: "phone.fill") }
                LearnView()
                    .tabItem { Label("Leren", systemImage: "book.fill") }
                HistoryView()
                    .tabItem { Label("Geschiedenis", systemImage: "chart.bar.fill") }
            }
            .tint(Theme.accent)
            .environment(\.locale, Locale(identifier: "nl_NL"))
            .environmentObject(history)
        }
    }
}

enum Theme {
    static let accent = Color(red: 0.91, green: 0.26, blue: 0.17)
    static let green = Color(red: 0.12, green: 0.62, blue: 0.42)
    static let amber = Color(red: 0.95, green: 0.70, blue: 0.24)
    static let callBG = Color(red: 0.06, green: 0.08, blue: 0.09)
    static let callPanel = Color(red: 0.11, green: 0.13, blue: 0.16)
}

struct Avatar: View {
    let persona: Persona
    var size: CGFloat = 46
    var body: some View {
        Text(persona.initials)
            .font(.system(size: size * 0.38, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(persona.color, in: Circle())
    }
}

// MARK: - Practice (setup)

struct PracticeView: View {
    @EnvironmentObject var history: HistoryStore
    @AppStorage("pickNL") private var pick = "youssef"
    @AppStorage("difficulty") private var diffRaw = Difficulty.realistic.rawValue
    @AppStorage("myName") private var myName = ""
    @AppStorage("offer") private var offer = Prefs.defaultOffer
    @AppStorage("price") private var price = ""
    @AppStorage("useAppleAI") private var useAppleAI = true
    @AppStorage("speechRate") private var speechRate = 0.5
    @AppStorage("neuralVoice") private var neuralVoice = true
    @State private var call: CallModel?

    private var difficulty: Difficulty { Difficulty(rawValue: diffRaw) ?? .realistic }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Bel een ondernemer die je niet kent, pitch je webdesign en kom langs de bezwaren zonder nerveus of verkoperig te klinken.")
                        .foregroundStyle(.secondary)

                    section("Wie bel je?") {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 10)], spacing: 10) {
                            ForEach(Personas.all) { p in
                                Button { pick = p.id } label: {
                                    HStack(alignment: .top, spacing: 10) {
                                        Avatar(persona: p, size: 40)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(p.name).font(.subheadline.weight(.semibold))
                                            Text(p.business).font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(pick == p.id ? Theme.accent : .clear, lineWidth: 2))
                                }
                                .buttonStyle(.plain)
                            }
                            Button { pick = "random" } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "shuffle").font(.headline).frame(width: 40, height: 40).background(.gray.opacity(0.3), in: Circle())
                                    Text("Verras me").font(.subheadline.weight(.semibold))
                                    Spacer(minLength: 0)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(pick == "random" ? Theme.accent : .clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    section("Hoe moeilijk?") {
                        Picker("Moeilijkheid", selection: $diffRaw) {
                            ForEach(Difficulty.allCases) { Text($0.label).tag($0.rawValue) }
                        }
                        .pickerStyle(.segmented)
                        Text(difficulty.note).font(.footnote).foregroundStyle(.secondary)
                    }

                    section("Jouw pitch") {
                        TextField("Je voornaam", text: $myName)
                            .textFieldStyle(.roundedBorder)
                        Text("Je prijs, zoals je hem aan de telefoon noemt").font(.footnote).foregroundStyle(.secondary)
                        TextField(Prefs.defaultPrice, text: $price)
                            .textFieldStyle(.roundedBorder)
                        Text("Wat je aanbiedt (alleen voor de coaching)").font(.footnote).foregroundStyle(.secondary)
                        TextEditor(text: $offer)
                            .frame(minHeight: 80)
                            .padding(6)
                            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 10))
                    }

                    section("Stem van de klant") {
                        Toggle("Natuurlijke stem (neuraal, op je iPhone)", isOn: $neuralVoice)
                        Text(NeuralVoices.shared.isBundled ? "Klinkt veel menselijker dan de standaard iPhone-stemmen. Werkt offline en is gratis." : "Neurale stemmen zitten niet in deze versie. De app gebruikt de iPhone-stemmen.")
                            .font(.footnote).foregroundStyle(.secondary)
                        Toggle("Natuurlijke antwoorden met Apple Intelligence", isOn: $useAppleAI)
                        Text(AppleAI.statusText).font(.footnote).foregroundStyle(.secondary)
                        HStack {
                            Text("Spreeksnelheid")
                            Slider(value: $speechRate, in: 0.35...0.65)
                        }
                        if !neuralVoice { Text("Tip: download een betere Nederlandse stem via Instellingen > Toegankelijkheid > Gesproken materiaal > Stemmen > Nederlands (bijvoorbeeld Xander of Claire, versie Verbeterd). De app kiest de beste die je hebt.")
                            .font(.footnote).foregroundStyle(.secondary) }
                    }

                    Button {
                        let p = pick == "random" ? Personas.all.randomElement()! : (Personas.all.first { $0.id == pick } ?? Personas.all[0])
                        let m = CallModel(persona: p, difficulty: difficulty)
                        m.onFinish = { r in
                            history.add(CallRecord(date: Date(), who: "\(p.name), \(p.business)", difficulty: difficulty, outcome: r.outcome, score: r.average, seconds: m.elapsed))
                        }
                        call = m
                    } label: {
                        Label("Bellen", systemImage: "phone.fill")
                            .font(.title3.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.green)
                    .clipShape(Capsule())
                }
                .padding()
            }
            .navigationTitle("Koud bellen oefenen")
            .fullScreenCover(item: Binding(get: { call.map(IdentifiedCall.init) }, set: { call = $0?.model })) { c in
                CallScreen(model: c.model) { call = nil }
            }
        }
    }

    @ViewBuilder func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.title3.weight(.heavy))
            content()
        }
    }
}

struct IdentifiedCall: Identifiable {
    let model: CallModel
    var id: ObjectIdentifier { ObjectIdentifier(model) }
}

// MARK: - History

struct HistoryView: View {
    @EnvironmentObject var history: HistoryStore
    var body: some View {
        NavigationStack {
            List {
                if history.records.isEmpty {
                    Text("Je gesprekken verschijnen hier met een score, zodat je ziet hoe je vooruitgaat.")
                        .foregroundStyle(.secondary)
                }
                ForEach(history.records) { r in
                    HStack(spacing: 14) {
                        Text(String(format: "%.1f", r.score))
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(r.score >= 7 ? Theme.green : r.score >= 5 ? Theme.amber : Theme.accent)
                            .frame(width: 54)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(r.who).font(.subheadline.weight(.semibold))
                            Text("\(r.difficulty.label) · \(r.outcome.rawValue) · \(r.seconds / 60):\(String(format: "%02d", r.seconds % 60))")
                                .font(.caption).foregroundStyle(.secondary)
                            Text(r.date.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "nl_NL")))).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Geschiedenis")
        }
    }
}
