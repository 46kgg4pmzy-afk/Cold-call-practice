import SwiftUI

@main
struct ColdCallApp: App {
    @StateObject private var history = HistoryStore()
    var body: some Scene {
        WindowGroup {
            TabView {
                PracticeView()
                    .tabItem { Label("Practice", systemImage: "phone.fill") }
                LearnView()
                    .tabItem { Label("Learn", systemImage: "book.fill") }
                HistoryView()
                    .tabItem { Label("History", systemImage: "chart.bar.fill") }
            }
            .tint(Theme.accent)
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
    @AppStorage("pick") private var pick = "mike"
    @AppStorage("difficulty") private var diffRaw = Difficulty.realistic.rawValue
    @AppStorage("myName") private var myName = ""
    @AppStorage("offer") private var offer = Prefs.defaultOffer
    @AppStorage("useAppleAI") private var useAppleAI = true
    @AppStorage("speechRate") private var speechRate = 0.5
    @State private var call: CallModel?

    private var difficulty: Difficulty { Difficulty(rawValue: diffRaw) ?? .realistic }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Call a business owner who doesn't know you, pitch your web design, and get through the objections without sounding nervous or salesy.")
                        .foregroundStyle(.secondary)

                    section("Who are you calling?") {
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
                                    Text("Surprise me").font(.subheadline.weight(.semibold))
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

                    section("How hard?") {
                        Picker("Difficulty", selection: $diffRaw) {
                            ForEach(Difficulty.allCases) { Text($0.label).tag($0.rawValue) }
                        }
                        .pickerStyle(.segmented)
                        Text(difficulty.note).font(.footnote).foregroundStyle(.secondary)
                    }

                    section("Your pitch") {
                        TextField("Your first name", text: $myName)
                            .textFieldStyle(.roundedBorder)
                        Text("What you're offering (only used for coaching)").font(.footnote).foregroundStyle(.secondary)
                        TextEditor(text: $offer)
                            .frame(minHeight: 80)
                            .padding(6)
                            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 10))
                    }

                    section("Prospect voice") {
                        Toggle("Natural replies with Apple Intelligence", isOn: $useAppleAI)
                        Text(AppleAI.statusText).font(.footnote).foregroundStyle(.secondary)
                        HStack {
                            Text("Talking speed")
                            Slider(value: $speechRate, in: 0.35...0.65)
                        }
                        Text("Tip: download a better voice in Settings > Accessibility > Spoken Content > Voices > English. The app picks the best one you have.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }

                    Button {
                        let p = pick == "random" ? Personas.all.randomElement()! : (Personas.all.first { $0.id == pick } ?? Personas.all[0])
                        let m = CallModel(persona: p, difficulty: difficulty)
                        m.onFinish = { r in
                            history.add(CallRecord(date: Date(), who: "\(p.name), \(p.business)", difficulty: difficulty, outcome: r.outcome, score: r.average, seconds: m.elapsed))
                        }
                        call = m
                    } label: {
                        Label("Call", systemImage: "phone.fill")
                            .font(.title3.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.green)
                    .clipShape(Capsule())
                }
                .padding()
            }
            .navigationTitle("Cold call practice")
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
                    Text("Your calls will show up here with a score, so you can see yourself improve.")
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
                            Text(r.date, style: .date).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }
}
