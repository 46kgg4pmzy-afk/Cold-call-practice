import SwiftUI

struct Lesson: Identifiable {
    var id: String { title }
    let title: String
    let body: String
    var say: [String] = []
    var avoid: [String] = []
}

struct LessonGroup: Identifiable {
    var id: String { title }
    let title: String
    let icon: String
    let summary: String
    let lessons: [Lesson]
}

enum Playbook {
    static var groups: [LessonGroup] { [
        LessonGroup(title: "De opbouw van een goed gesprek", icon: "map.fill", summary: "Zes stappen, ongeveer twee minuten. Je doel is een vervolgafspraak, geen verkoop.", lessons: [
            Lesson(title: "Je doel is een afspraak, geen verkoop",
                   body: "Niemand koopt een website tijdens een koud telefoontje. Je wilt 10 tot 15 minuten op een later moment, als ze niet druk zijn. Als je dat weet, valt de druk weg, en dat horen ze."),
            Lesson(title: "1. Opening (5 seconden)",
                   body: "Je naam, wat je doet en waarom je hén belt. Stop dan en laat ze praten.",
                   say: ["Hoi Youssef, met \(Coach.me). Ik hou het kort. Ik maak websites voor barbershops. Ben jij degene die daarover gaat?"],
                   avoid: ["Goedemiddag, hoe gaat het met u vandaag?", "Sorry dat ik stoor…", "Heeft u even een paar minuutjes om te praten over uw online aanwezigheid?"]),
            Lesson(title: "2. De reden (10 seconden)",
                   body: "Eén concreet ding dat je opviel aan hun zaak. Concreet werkt beter dan indrukwekkend.",
                   say: ["Ik zocht gisteravond een barbier in de buurt en jullie kwamen bovenaan op Google, maar ik kon nergens online boeken.", "Jullie reviews zijn top, maar de website werkt niet goed op een telefoon."]),
            Lesson(title: "3. Vraag, en luister",
                   body: "Stel één vraag over hoe het nu bij ze gaat. Wie de vragen stelt, leidt het gesprek, en je hoort meteen wat je daarna moet zeggen.",
                   say: ["Hoe vinden nieuwe klanten jullie nu meestal?", "Hoe gaat het als iemand na sluitingstijd een afspraak wil maken?", "Is de website iets waar je mee bezig bent, of niet echt?"]),
            Lesson(title: "4. Eén zin waarde",
                   body: "Koppel wat ze net zeiden aan één resultaat. Gebruik hún woorden, niet de jouwe.",
                   say: ["Precies dat los ik op. Mensen vinden je op Google, zien je reviews en boeken direct vanaf hun telefoon, zonder te bellen of te appen."]),
            Lesson(title: "5. Ga om met bezwaren",
                   body: "Eerst gelijk geven, dan een vraag stellen. Nooit in discussie. Zie het onderdeel Bezwaren voor letterlijke zinnen."),
            Lesson(title: "6. Vraag om een concrete vervolgstap",
                   body: "Een dag, een tijd en hoe lang. Maak het klein en makkelijk om ja op te zeggen.",
                   say: ["Zal ik donderdag om vier uur even langskomen met een voorbeeld? Tien minuten.", "Wat komt je beter uit, dinsdagochtend of woensdagmiddag?"],
                   avoid: ["Laat maar weten als je interesse hebt!", "Ik stuur je wel even wat informatie."])
        ]),
        LessonGroup(title: "Bezwaren en wat je zegt", icon: "shield.lefthalf.filled", summary: "Gelijk geven, dan vragen. Een bezwaar is meestal een reflex, geen echt nee.", lessons: [
            Lesson(title: "De formule",
                   body: "1. Erken het: \"Snap ik.\" 2. Stel een vraag of noem één feit. 3. Terug naar een kleine vervolgstap. Hou het onder de 25 woorden.",
                   say: ["Terecht. Mag ik vragen…?"]),
            Lesson(title: "\"Ik heb het druk\"",
                   body: "Respecteer het en geef ze de keuze. Vaak krijg je dan alsnog 30 seconden.",
                   say: ["Snap ik helemaal. Kan ik je later vandaag beter bellen, of zal ik het nu in dertig seconden doen?"]),
            Lesson(title: "\"Ik zit al vol\" / \"Mond-tot-mond is genoeg\"",
                   body: "Ga niet in discussie. Geef ze gelijk, en vraag naar het gat.",
                   say: ["Mooi, mond-tot-mond is de beste reclame. Als iemand over je hoort en je opzoekt op Google, wat vinden ze dan?", "Lekker. Zou je liever meer van een bepaald soort klant hebben, of andere tijden vullen?"]),
            Lesson(title: "\"Ik heb Instagram\" / \"We zitten op Treatwell\"",
                   body: "Kraak hun huidige oplossing niet af. Stel een vraag waardoor ze er zelf naar kijken.",
                   say: ["Top, je werk ziet er goed uit daar. Hoeveel tijd ben je per avond kwijt aan DM's beantwoorden?", "Hoeveel betaal je Treatwell ongeveer per maand aan commissie?"]),
            Lesson(title: "\"Wat kost dat?\"",
                   body: "Noem eerlijk een bedrag. Ontwijken klinkt schimmig. Vraag daarna wat ze nodig hebben. Pas je prijs aan op het tabblad Oefenen.",
                   say: ["De meeste sites die ik maak liggen \(Prefs.price), afhankelijk van wat je nodig hebt. Wat zou de site voor jou moeten doen?"]),
            Lesson(title: "\"Stuur maar een mailtje\"",
                   body: "Ga akkoord, maar maak de mail waardevol door eerst één vraag te stellen. Plan dan een moment om na te bellen.",
                   say: ["Doe ik. Zodat het ook nuttig is: wat is het belangrijkste dat een site voor jou zou moeten doen?", "Doe ik. Mag ik vrijdag even bellen of het iets voor je is?"]),
            Lesson(title: "\"We zijn al eens genaaid\"",
                   body: "Neem het serieus en bied bewijs in plaats van beloftes.",
                   say: ["Vervelend, en dat hoor ik helaas vaker. Ik laat het je liever zien dan dat ik het vertel. Mag ik twee sites sturen die ik gemaakt heb? Je mag die eigenaren gewoon bellen."]),
            Lesson(title: "\"Ik denk erover na\"",
                   body: "Betekent meestal: ik weet het nog niet zeker. Maak de vervolgstap kleiner en concreter.",
                   say: ["Natuurlijk. Over welk deel twijfel je nog?", "Prima. Zullen we volgende week alvast een kwartiertje inplannen? Je kunt het altijd afzeggen."]),
            Lesson(title: "\"Met wie spreek ik?\" / \"Hoe kom je aan mijn nummer?\"",
                   body: "Wees eerlijk en kort. Eerlijkheid ontwapent.",
                   say: ["Met \(Coach.me), ik maak websites voor lokale ondernemers. Eerlijk gezegd is dit een koud telefoontje. Mag ik in dertig seconden vertellen waarom ik jou bel?", "Jullie nummer staat op Google, daar vond ik jullie."])
        ]),
        LessonGroup(title: "Zelfverzekerd klinken", icon: "waveform", summary: "Zelfvertrouwen zit vooral in tempo, toon en korte zinnen.", lessons: [
            Lesson(title: "Rustig aan",
                   body: "Zenuwen maken je snel. Zeg je opening op zo'n 80% van je normale tempo. Dan klink je rustig en zeker."),
            Lesson(title: "Laat je stem zakken aan het eind",
                   body: "Als je stem aan het eind omhoog gaat, klinkt elke zin als een vraag en klink je onzeker. Zeg \"Ik maak websites voor barbershops.\" met een punt, niet met een vraagteken."),
            Lesson(title: "Stilte is prima",
                   body: "Na een vraag: stoppen. Tel in je hoofd tot drie. Voor jou voelt de stilte lang, voor hen is het normaal."),
            Lesson(title: "Sta op en glimlach",
                   body: "Klinkt gek, maar staand heb je meer energie in je stem, en een glimlach hoor je echt."),
            Lesson(title: "Laat het sorry weg",
                   body: "\"Sorry dat ik stoor\" vertelt ze dat jij vindt dat je stoort. \"Ik hou het kort\" respecteert hun tijd zonder dat je jezelf klein maakt.",
                   avoid: ["Sorry dat ik stoor", "Ik wilde even…", "Ik vroeg me af of misschien", "Als dat oké is"]),
            Lesson(title: "Je of u?",
                   body: "Bij barbershops, nagelstudio's en jonge ondernemers is je meestal prima. Bij oudere ondernemers, zoals een fietsenmaker van zestig, begin je met u. Zeggen ze je, dan mag jij dat ook."),
            Lesson(title: "Praat als een mens, niet als een reclame",
                   body: "Zeg het zoals je het aan een vriend zou uitleggen. Gewone woorden, korte zinnen.",
                   say: ["Ik maak websites waar klanten direct vanaf hun telefoon een afspraak bij je boeken."],
                   avoid: ["gamechanger", "naar een hoger niveau tillen", "je omzet verdubbelen", "gegarandeerd resultaat", "unieke kans", "state of the art"])
        ]),
        LessonGroup(title: "Als je vastloopt", icon: "lifepreserver.fill", summary: "Vastlopen midden in een zin overkomt iedereen. Zorg dat je een weg terug klaar hebt.", lessons: [
            Lesson(title: "Stop en stel een vraag",
                   body: "Ben je de draad kwijt? Ga niet doorduwen. Stop de zin en stel een vraag. Zij praten, jij herpakt jezelf.",
                   say: ["Mag ik je eigenlijk eerst iets vragen: hoe vinden klanten je nu meestal?", "Sorry, ik begin even opnieuw. Mag ik een korte vraag stellen?"]),
            Lesson(title: "Herhaal wat je hoorde",
                   body: "Hun punt terugzeggen geeft je tijd en ze voelen zich gehoord.",
                   say: ["Dus het meeste komt nu via mond-tot-mond?", "Oké, dus alle afspraken lopen nu via WhatsApp."]),
            Lesson(title: "Gebruik een korte herstart-zin",
                   body: "Het mag gewoon. Het klinkt menselijk, niet zwak.",
                   say: ["Ik zeg het even beter.", "Kort gezegd…", "Oké, simpeler: ik help zaken zoals die van jou aan meer klanten via hun website."]),
            Lesson(title: "Hou een spiekbriefje bij de hand",
                   body: "Schrijf je opening, drie vragen en je vervolgstap op één kaartje. Kijk erop als je vastloopt. Professionals doen dat ook.")
        ]),
        LessonGroup(title: "Goede vragen om te stellen", icon: "questionmark.bubble.fill", summary: "Vragen houden het een gesprek en vertellen je wat je moet zeggen.", lessons: [
            Lesson(title: "Vragen om te ontdekken",
                   body: "Kies er een of twee. Geen kruisverhoor.",
                   say: ["Hoe vinden nieuwe klanten je nu meestal?",
                         "Hoe gaat het als iemand 's avonds een afspraak wil maken?",
                         "Hoeveel no-shows heb je ongeveer per week?",
                         "Wat betaal je nu aan Treatwell of een ander boekingsplatform?",
                         "Wie regelt dat soort dingen nu voor je?",
                         "Wat zou er moeten gebeuren om het de moeite waard te maken?"]),
            Lesson(title: "Vragen om af te sluiten",
                   body: "Vraag om iets kleins, concreets en makkelijks.",
                   say: ["Zou het gek zijn als ik donderdag tien minuten langskom met een voorbeeld?", "Komt ochtend of middag je beter uit?", "Als ik gratis een opzetje maak voor je homepage, kijk je er dan naar?"])
        ]),
        LessonGroup(title: "Voordat je belt", icon: "checklist", summary: "Twee minuten voorbereiding maakt het gesprek twee keer zo makkelijk.", lessons: [
            Lesson(title: "Zoek ze 60 seconden op",
                   body: "Google de zaak. Werkt de site op een telefoon, kun je online boeken, kloppen openingstijden en foto's, wat zeggen de reviews? Kies één ding om te noemen."),
            Lesson(title: "Weet je ene vervolgstap",
                   body: "Bepaal vóór het gesprek waar je om vraagt: tien minuten bellen, een voorbeeld, langskomen. Vraag precies daarom."),
            Lesson(title: "Wanneer bellen",
                   body: "Barbershops en nagelstudio's: bel vlak na openingstijd of in een rustig gat midden op de dag, niet op zaterdag. Fietsenmakers: vroeg in de ochtend of na vieren, en niet op maandagochtend. Veel kappers en barbiers zijn op maandag dicht."),
            Lesson(title: "Opwarmen",
                   body: "Doe één oefengesprek op Warm in deze app voor je echte telefoontjes. Zeg je opening een paar keer hardop.")
        ])
    ] }
}

struct LearnView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Hoe je koud belt zonder nerveus of verkoperig te klinken. Lees een onderdeel en oefen het daarna in een gesprek.")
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
            .navigationTitle("Leren")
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
                            Text("Zeg").font(.caption.weight(.bold)).foregroundStyle(Theme.green).padding(.top, 4)
                            ForEach(l.say, id: \.self) { s in
                                Text("\u{201C}\(s)\u{201D}")
                                    .font(.body.weight(.medium))
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Theme.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        if !l.avoid.isEmpty {
                            Text("Vermijd").font(.caption.weight(.bold)).foregroundStyle(Theme.accent).padding(.top, 4)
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
