import SwiftUI

struct Lesson: Identifiable {
    let id = UUID()
    let title: String
    let body: String
    var say: [String] = []
    var avoid: [String] = []
}

struct LessonGroup: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let summary: String
    let lessons: [Lesson]
}

enum Playbook {
    static let groups: [LessonGroup] = [
        LessonGroup(title: "The shape of a good call", icon: "map.fill", summary: "Six steps, about two minutes. Your only goal is a next step, not a sale.", lessons: [
            Lesson(title: "Your goal is a meeting, not a sale",
                   body: "Nobody buys a website on a cold call. You're trying to earn 10 to 15 minutes later, when they're not busy. Knowing that takes the pressure off you, and they can hear it."),
            Lesson(title: "1. Opener (5 seconds)",
                   body: "Your name, what you do, and a reason you called them. Then stop and let them talk.",
                   say: ["Hey Mike, it's Sky. I'll be quick. I build websites for plumbers. Are you the one who handles that side of things?"],
                   avoid: ["Hi, how are you today?", "Sorry to bother you…", "Do you have a few minutes to talk about your online presence?"]),
            Lesson(title: "2. The reason (10 seconds)",
                   body: "One specific thing you noticed about their business. Specific beats impressive.",
                   say: ["I was looking for a plumber near me last night and your Google listing came up, but there's no site to book from.", "Your reviews are great, but your website doesn't load properly on a phone."]),
            Lesson(title: "3. Ask, then listen",
                   body: "Ask one question about how things work for them now. Whoever asks the questions controls the call, and you learn what to say next.",
                   say: ["How do most new customers find you right now?", "What happens when someone calls after hours?", "Is the website something you think about, or not really?"]),
            Lesson(title: "4. One line of value",
                   body: "Connect what they just told you to one result. Use their words, not yours.",
                   say: ["So that's exactly what I fix. People find you on Google, see your reviews, and book from their phone without calling."]),
            Lesson(title: "5. Handle the pushback",
                   body: "Agree first, then ask a question. Never argue. See the Objections section for exact lines."),
            Lesson(title: "6. Ask for a specific next step",
                   body: "A day, a time, and how long. Make it small and easy to say yes to.",
                   say: ["Could I show you a quick mockup Thursday at four? Ten minutes.", "What's better for you, Tuesday morning or Wednesday afternoon?"],
                   avoid: ["Let me know if you're interested!", "I'll just send you some info."])
        ]),
        LessonGroup(title: "Objections and what to say", icon: "shield.lefthalf.filled", summary: "Agree, then ask. The objection is usually just a reflex, not a real no.", lessons: [
            Lesson(title: "The formula",
                   body: "1. Acknowledge: \"That makes sense.\" 2. Ask a question or share one fact. 3. Go back to a small next step. Keep it under 25 words.",
                   say: ["Totally fair. Can I ask…?"]),
            Lesson(title: "\"I'm busy\"",
                   body: "Respect it and give them a choice. Often they'll give you 30 seconds right then.",
                   say: ["Totally get it. Is there a better time today, or should I take thirty seconds now?"]),
            Lesson(title: "\"We don't need a website\" / \"Word of mouth is enough\"",
                   body: "Don't argue. Agree it's working, then ask about the gap.",
                   say: ["That's great, word of mouth is the best kind. When someone hears about you and Googles you, what do they find?"]),
            Lesson(title: "\"We already have one\" / \"We have a guy\"",
                   body: "Don't trash their current site or their guy. Ask a question that makes them look at it.",
                   say: ["Nice. How's it working for you? Do people book or call from it on their phones?", "Good, then you know the value. Is there anything you wish it did that it doesn't?"]),
            Lesson(title: "\"How much does it cost?\"",
                   body: "Give an honest range. Dodging the price sounds shady. Then ask what they'd need.",
                   say: ["Most of my sites are between fifteen hundred and three thousand, depending on what you need. What would you want it to do for you?"]),
            Lesson(title: "\"Just send me an email\"",
                   body: "Agree, but make the email worth something by asking one question first. Then book a time to follow up.",
                   say: ["Happy to. So it's actually useful, what's the one thing you'd want a website to do for you?", "Will do. Can I give you a quick call Friday to see if it made sense?"]),
            Lesson(title: "\"We got burned before\"",
                   body: "Take it seriously and offer proof instead of promises.",
                   say: ["Sorry to hear that, that's way too common. I'd rather show you than tell you. Can I send you two sites I built and you can call those owners?"]),
            Lesson(title: "\"Let me think about it\"",
                   body: "Usually means \"I'm not sure yet.\" Make the next step smaller and specific.",
                   say: ["Of course. What part are you unsure about?", "Totally. Could we pencil in ten minutes next week? You can cancel if it's not a fit."]),
            Lesson(title: "\"Who is this?\" / \"How did you get my number?\"",
                   body: "Be honest and quick. Honesty disarms people.",
                   say: ["It's Sky, I build websites for local businesses. Honestly, this is a cold call. Can I have thirty seconds to tell you why I called you?"])
        ]),
        LessonGroup(title: "Sounding confident", icon: "waveform", summary: "Confidence is mostly pace, tone and short sentences.", lessons: [
            Lesson(title: "Slow down",
                   body: "Nervous people talk fast. Say your opener at about 80% of your normal speed. It sounds calm and in control."),
            Lesson(title: "End sentences going down",
                   body: "When your voice goes up at the end, statements sound like questions and you sound unsure. Say \"I build websites for plumbers.\" with a full stop, not \"I build websites for plumbers?\""),
            Lesson(title: "Silence is fine",
                   body: "After you ask a question, stop. Count to three in your head. The pause feels long to you but normal to them."),
            Lesson(title: "Stand up and smile",
                   body: "It sounds silly, but standing up gives your voice more energy and smiling changes your tone. People hear it."),
            Lesson(title: "Drop the apologies",
                   body: "\"Sorry to bother you\" tells them you think you're a bother. \"I'll be quick\" respects their time without shrinking.",
                   avoid: ["Sorry to bother you", "I just wanted to", "I was wondering if maybe", "If that's okay"]),
            Lesson(title: "Talk like a person, not an ad",
                   body: "Say it the way you'd explain it to a friend. Plain words, short sentences.",
                   say: ["I build websites that make it easy for people to book you from their phone."],
                   avoid: ["game-changer", "take your business to the next level", "skyrocket your sales", "cutting-edge", "guaranteed results", "amazing opportunity"])
        ]),
        LessonGroup(title: "When you get stuck", icon: "lifepreserver.fill", summary: "Freezing mid-sentence happens to everyone. Have a way back in ready.", lessons: [
            Lesson(title: "Stop and ask a question",
                   body: "When you lose your train of thought, don't push through. Stop the sentence and ask something. It hands them the mic while you reset.",
                   say: ["Actually, let me ask you this: how do most of your customers find you?", "Sorry, let me back up. Can I ask you a quick question?"]),
            Lesson(title: "Say what you just heard",
                   body: "Repeating their point back buys you time and makes them feel heard.",
                   say: ["So you're mostly getting work from word of mouth right now?", "Got it, so the front desk handles all the booking by phone."]),
            Lesson(title: "Use a short reset line",
                   body: "It's fine to admit it. It sounds human, not weak.",
                   say: ["Let me say that better.", "The short version is…", "Okay, simpler: I help businesses like yours get more calls from their website."]),
            Lesson(title: "Keep a cheat sheet",
                   body: "Write your opener, three questions, and your next-step ask on one card. Look at it when you freeze. Pros do this too.")
        ]),
        LessonGroup(title: "Good questions to ask", icon: "questionmark.bubble.fill", summary: "Questions keep it a conversation and show you what to say next.", lessons: [
            Lesson(title: "Discovery questions",
                   body: "Pick one or two. Don't interrogate.",
                   say: ["How do most new customers find you right now?",
                         "What happens when someone tries to book after hours?",
                         "If your website brought in more of one kind of job, what would you want it to be?",
                         "Do people ever mention your website, good or bad?",
                         "Who handles that stuff for you now?",
                         "What would have to be true for it to be worth looking at?"]),
            Lesson(title: "Closing questions",
                   body: "Ask for something small, specific and easy.",
                   say: ["Would it be crazy to grab ten minutes Thursday so I can show you a mockup?", "Is mornings or afternoons better for you?", "If I put together a free homepage mockup, would you look at it?"])
        ]),
        LessonGroup(title: "Before you dial", icon: "checklist", summary: "Two minutes of prep makes the call twice as easy.", lessons: [
            Lesson(title: "Look them up for 60 seconds",
                   body: "Google the business. Check: does the site load on a phone, can you book online, are the hours and photos up to date, what do reviews say? Pick one thing to mention."),
            Lesson(title: "Know your one next step",
                   body: "Decide before the call what you'll ask for: a 10 minute call, a mockup, a visit. Ask for exactly that."),
            Lesson(title: "Best times to call",
                   body: "Avoid opening hours, lunch and dinner rushes for restaurants, and Monday mornings. Mid-morning and mid-afternoon usually work best. Tradespeople often pick up early or after 4."),
            Lesson(title: "Warm up",
                   body: "Do one practice call in this app on Warm before your real calls. Say your opener out loud a few times.")
        ])
    ]
}

struct LearnView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("How to cold call without sounding nervous or salesy. Read a section, then practice it on a call.")
                        .foregroundStyle(.secondary)
                }
                ForEach(Playbook.groups) { g in
                    NavigationLink {
                        LessonList(group: g)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: g.icon)
                                .font(.title3)
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 42)
                                .background(Theme.accent, in: RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(g.title).font(.headline)
                                Text(g.summary).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Learn")
        }
    }
}

struct LessonList: View {
    let group: LessonGroup
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(group.summary).font(.title3.weight(.semibold))
                ForEach(group.lessons) { l in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(l.title).font(.headline)
                        Text(l.body)
                        if !l.say.isEmpty {
                            Text("Say").font(.caption.weight(.bold)).foregroundStyle(Theme.green).padding(.top, 4)
                            ForEach(l.say, id: \.self) { s in
                                Text("\u{201C}\(s)\u{201D}")
                                    .font(.body.weight(.medium))
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Theme.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        if !l.avoid.isEmpty {
                            Text("Avoid").font(.caption.weight(.bold)).foregroundStyle(Theme.accent).padding(.top, 4)
                            Text(l.avoid.map { "\u{201C}\($0)\u{201D}" }.joined(separator: "  ·  "))
                                .foregroundStyle(.secondary)
                                .strikethrough(color: Theme.accent)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
        .navigationTitle(group.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
