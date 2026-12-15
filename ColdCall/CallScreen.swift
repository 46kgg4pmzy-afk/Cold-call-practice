import SwiftUI

struct CallScreen: View {
    @ObservedObject var model: CallModel
    @ObservedObject private var voice: VoiceIO
    @AppStorage("showWords") private var showWords = true
    let close: () -> Void

    init(model: CallModel, close: @escaping () -> Void) {
        self.model = model
        self._voice = ObservedObject(wrappedValue: model.voice)
        self.close = close
    }

    var body: some View {
        Group {
            if let r = model.report {
                ReviewView(report: r, persona: model.persona, difficulty: model.difficulty, turns: model.turns, seconds: model.elapsed, close: close)
            } else {
                callBody
            }
        }
        .task { await model.start() }
    }

    private var callBody: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 6) {
                Avatar(persona: model.persona, size: 72)
                    .overlay(Circle().stroke(.white.opacity(voice.speaking ? 0.35 : 0), lineWidth: 6).scaleEffect(1.15))
                    .animation(.easeInOut(duration: 0.3), value: voice.speaking)
                Text(model.persona.name).font(.title2.weight(.heavy))
                Text("\(model.persona.business) · \(model.elapsed / 60):\(String(format: "%02d", model.elapsed % 60))")
                    .font(.subheadline).foregroundStyle(.white.opacity(0.6))
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.12))
                        Capsule().fill(Theme.amber).frame(width: g.size.width * CGFloat(max(4, model.interest)) / 100)
                    }
                }
                .frame(width: 200, height: 6)
                .animation(.easeInOut, value: model.interest)
                .accessibilityLabel("Interesse \(model.interest) procent")
            }
            .padding(.top, 12).padding(.bottom, 14)
            .frame(maxWidth: .infinity)
            .background(Theme.callPanel)

            // Transcript
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(model.turns) { t in bubble(t).id(t.id) }
                        if model.state == .yourTurn && !voice.partial.isEmpty {
                            HStack { Spacer(minLength: 50); Text(voice.partial).padding(12).background(Color.blue.opacity(0.45), in: RoundedRectangle(cornerRadius: 18)) }
                                .id("live")
                        }
                        if model.state == .thinking {
                            HStack { Text("…").font(.title2).foregroundStyle(.white.opacity(0.5)); Spacer() }.id("thinking")
                        }
                    }
                    .padding()
                }
                .onChange(of: model.turns.count) { _, _ in withAnimation { proxy.scrollTo(model.turns.last?.id, anchor: .bottom) } }
                .onChange(of: voice.partial) { _, _ in proxy.scrollTo("live", anchor: .bottom) }
            }

            if let h = model.hint {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Probeer te zeggen").font(.caption.weight(.bold))
                    Text(h.line).font(.body.weight(.semibold))
                    Text(h.tip).font(.footnote).opacity(0.8)
                }
                .foregroundStyle(.black)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.amber, in: RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal)
                .padding(.bottom, 8)
                .onTapGesture { model.hint = nil }
            }

            controls
        }
        .foregroundStyle(.white)
        .background(Theme.callBG.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private func bubble(_ t: Turn) -> some View {
        switch t.speaker {
        case .system:
            Text(t.text).font(.footnote).foregroundStyle(.white.opacity(0.5)).frame(maxWidth: .infinity)
        case .prospect:
            HStack {
                Text(t.text)
                    .padding(12)
                    .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
                    .blur(radius: showWords ? 0 : 6)
                Spacer(minLength: 50)
            }
        case .me:
            HStack {
                Spacer(minLength: 50)
                Text(t.text + (t.cutOff ? " —" : ""))
                    .padding(12)
                    .background(Color.blue, in: RoundedRectangle(cornerRadius: 18))
            }
        }
    }

    private var status: String {
        switch model.state {
        case .ringing: "Gaat over…"
        case .prospectTalking: "\(model.persona.name.split(separator: " ").first ?? "") praat"
        case .yourTurn: model.micAllowed ? (voice.partial.isEmpty ? "Jouw beurt. Praat gewoon." : "Luistert… even stil om af te ronden") : "Typ je antwoord"
        case .thinking: "…"
        case .ended: "Gesprek beëindigd"
        }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            Text(status).font(.footnote.weight(.semibold)).foregroundStyle(.white.opacity(0.7))
            if !model.micAllowed {
                HStack {
                    TextField("Zeg iets…", text: $model.typing, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .foregroundStyle(.primary)
                        .onSubmit { model.submit() }
                    Button { model.submit() } label: { Image(systemName: "arrow.up.circle.fill").font(.largeTitle) }
                }
                Text("Sta de microfoon en spraakherkenning toe in Instellingen om hardop te praten.").font(.caption2).foregroundStyle(.white.opacity(0.5))
            }
            HStack(spacing: 24) {
                circleButton("lightbulb.fill", "Ik zit vast", Color.white.opacity(0.15)) { model.imStuck() }
                    .disabled(model.state != .yourTurn)
                circleButton("phone.down.fill", "Ophangen", Theme.accent, big: true) { model.hangUp() }
                if model.micAllowed {
                    circleButton("checkmark", "Klaar", Color.white.opacity(0.15)) { model.submit() }
                        .disabled(model.state != .yourTurn || voice.partial.isEmpty)
                } else {
                    circleButton(showWords ? "eye.slash.fill" : "eye.fill", showWords ? "Verberg tekst" : "Toon tekst", Color.white.opacity(0.15)) { showWords.toggle() }
                }
            }
            if model.micAllowed {
                Button(showWords ? "Verberg hun tekst (alleen luisteren)" : "Toon hun tekst") { showWords.toggle() }
                    .font(.caption).foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.horizontal)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity)
        .background(Theme.callPanel)
    }

    private func circleButton(_ icon: String, _ label: String, _ bg: Color, big: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: big ? 28 : 22, weight: .semibold))
                    .frame(width: big ? 72 : 60, height: big ? 72 : 60)
                    .background(bg, in: Circle())
                Text(label).font(.caption)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: - Review

struct ReviewView: View {
    let report: Report
    let persona: Persona
    let difficulty: Difficulty
    let turns: [Turn]
    let seconds: Int
    let close: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(persona.name) · \(difficulty.label) · \(seconds / 60):\(String(format: "%02d", seconds % 60))")
                            .font(.footnote).foregroundStyle(.secondary)
                        Text(report.verdict).font(.title.weight(.heavy))
                        Text("\(report.outcome.rawValue) · \(String(format: "%.1f", report.average))/10")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(.primary, in: Capsule())
                            .foregroundStyle(Color(.systemBackground))
                    }

                    if !report.scores.isEmpty {
                        block("Score") {
                            ForEach(report.scores.indices, id: \.self) { i in
                                let s = report.scores[i]
                                HStack(spacing: 10) {
                                    Text(s.0).frame(width: 140, alignment: .leading)
                                    GeometryReader { g in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(.gray.opacity(0.2))
                                            Capsule().fill(color(s.1)).frame(width: g.size.width * CGFloat(s.1) / 10)
                                        }
                                    }.frame(height: 12)
                                    Text("\(s.1)").font(.headline).frame(width: 26, alignment: .trailing)
                                }
                            }
                        }

                        block("In cijfers") {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                stat("\(report.avgWords)", "woorden per antwoord (streef naar onder de 40)")
                                stat("\(report.questions)", "van je antwoorden bevatten een vraag")
                                stat(String(format: "%.1fs", report.avgStartDelay), "voordat je begon te praten")
                                stat("\(report.midPauses)", "lange stiltes midden in een zin")
                                stat("\(report.longest)", "woorden in je langste antwoord")
                                stat("\(report.stuckOrQuiet)", "keer vastgelopen of stil")
                            }
                        }

                        block("Stopwoorden en twijfel") {
                            chips(report.fillers.merging(report.hedges) { $0 + $1 }, empty: "Niks gevonden. Netjes.")
                            Text("Spraakherkenning laat \"eh\" en \"ehm\" vaak weg, dus de stiltes midden in een zin zeggen meer over vastlopen.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        block("Verkooptaal") { chips(report.hype, empty: "Geen. Je bleef echt.") }
                    }

                    if !report.fixes.isEmpty {
                        block("Zeg het beter") {
                            ForEach(report.fixes) { f in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("\u{201C}\(f.said)\u{201D}").strikethrough(color: Theme.accent).foregroundStyle(.secondary)
                                    Text(f.why).font(.footnote).foregroundStyle(.secondary)
                                    Text("Probeer: \u{201C}\(f.tryInstead)\u{201D}").font(.body.weight(.semibold))
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
                            }
                        }
                    }

                    if !report.wins.isEmpty {
                        block("Wat goed ging") {
                            ForEach(report.wins, id: \.self) { w in Label(w, systemImage: "checkmark.circle.fill").foregroundStyle(.primary).tint(Theme.green) }
                        }
                    }

                    block("Een sterkere opening voor \(persona.name.split(separator: " ").first ?? "")") {
                        Text("\u{201C}\(report.opener)\u{201D}").font(.body.weight(.semibold))
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Voor je volgende gesprek").font(.headline)
                        Text(report.drill)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)

                    DisclosureGroup("Volledig gesprek") {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(turns.filter { $0.speaker != .system }) { t in
                                (Text(t.speaker == .me ? "Jij: " : "\(persona.name.split(separator: " ").first ?? ""): ").bold() + Text(t.text))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
                .padding()
            }
            .navigationTitle("Hoe het ging")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Klaar", action: close) } }
        }
    }

    private func color(_ v: Int) -> Color { v >= 7 ? Theme.green : v >= 5 ? Theme.amber : Theme.accent }

    @ViewBuilder private func block<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.title3.weight(.heavy))
            content()
        }
    }

    private func stat(_ v: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(v).font(.title.weight(.heavy))
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 90, alignment: .topLeading)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder private func chips(_ d: [String: Int], empty: String) -> some View {
        if d.isEmpty {
            Text(empty).foregroundStyle(.secondary)
        } else {
            FlowText(items: d.sorted { $0.value > $1.value }.map { "\($0.key) ×\($0.value)" })
        }
    }
}

/// Simple wrapping row of chips.
struct FlowText: View {
    let items: [String]
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack { ForEach(items, id: \.self) { chip($0) } }
            VStack(alignment: .leading, spacing: 6) { ForEach(items, id: \.self) { chip($0) } }
        }
    }
    private func chip(_ s: String) -> some View {
        Text(s).font(.subheadline)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(.background.secondary, in: Capsule())
    }
}
