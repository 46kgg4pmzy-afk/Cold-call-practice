package com.sky.coldcall

import androidx.compose.ui.graphics.Color

object Personas {
    val all: List<Persona> = listOf(
        Persona(
            id = "youssef", name = "Youssef El Amrani", business = "Barbershop Noord", initials = "YE",
            color = Color(0.18f, 0.44f, 0.93f),
            greeting = "Barbershop Noord, met Youssef.",
            bio = "Eigenaar van een drukke barbershop in Amsterdam-Noord, 34 jaar. Neemt op terwijl hij een klant knipt, met tondeuse en muziek op de achtergrond. Werkt met walk-ins en Instagram, klanten sturen een DM voor een afspraak. Denkt dat een website ouderwets is. Kort van stof, niet onaardig. Respecteert mensen die snel to the point komen.",
            male = true,
            relevant = listOf("instagram", "dm", "online boeken", "boeken", "afspraak", "walk-in", "wachttijd", "wachten", "google", "reviews", "openingstijden", "no-show", "agenda", "prijzen", "fade"),
            objections = listOf(
                Objection("who", listOf("Met wie spreek ik?", "Sorry, wie is dit?", "Ja, wie belt er?")),
                Objection("busy", listOf("Ik sta te knippen, bro. Wat is er?", "Ik heb een klant in de stoel, maak het kort.", "Ik heb het echt druk nu.")),
                Objection("noneed", listOf("Ik zit elke dag vol. Ik heb echt geen extra klanten nodig.", "Mensen lopen gewoon binnen, dat werkt prima.", "Alles gaat via Instagram, website heb ik niet nodig.")),
                Objection("haveone", listOf("Ik heb Instagram, daar staat alles op.", "Mijn neefje heeft iets op Google gezet, dat is genoeg.")),
                Objection("price", listOf("Wat kost zoiets dan? Want ik ga geen duizenden euro's betalen.", "Oké, hoeveel?")),
                Objection("email", listOf("Stuur maar een appje, dan kijk ik later.", "Stuur me maar een DM op Instagram."))
            ),
            warmLines = listOf("Hm. Daar heb je wel een punt.", "Ja, die DM's beantwoorden kost me wel elke avond een uur, dat klopt.", "Oké, dat is eerlijk.", "Oké. Ga door."),
            agreeLine = "Oké, kom donderdag om half vijf even langs, dan is het rustig. Tien minuten, niet langer."
        ),
        Persona(
            id = "linh", name = "Linh Nguyen", business = "Nagelstudio Linh", initials = "LN",
            color = Color(0.69f, 0.22f, 0.61f),
            greeting = "Goedemiddag, Nagelstudio Linh!",
            bio = "Eigenaar van een nagelstudio in Utrecht, werkt met twee medewerkers. Boekingen gaan via Treatwell en ze baalt van de commissie die ze per boeking betaalt. Heeft last van no-shows. Vriendelijk maar voorzichtig met geld. Is aan het werk en heeft weinig tijd tussen klanten.",
            male = false,
            relevant = listOf("treatwell", "salonized", "commissie", "kosten per boeking", "online boeken", "boeken", "no-show", "aanbetaling", "instagram", "foto", "portfolio", "gellak", "biab", "google", "reviews", "agenda"),
            objections = listOf(
                Objection("who", listOf("Oh, sorry, waar gaat het over?", "Van welk bedrijf bent u?")),
                Objection("busy", listOf("Ik ben met een klant bezig, kan het snel?", "Ik heb over twee minuten de volgende klant.")),
                Objection("haveone", listOf("We zitten al op Treatwell, daar boeken mensen.", "Mijn Instagram werkt eigenlijk heel goed.")),
                Objection("price", listOf("Wat kost dat? Ik ben maar een kleine zaak.", "Ik heb daar eigenlijk geen budget voor nu.")),
                Objection("maybe", listOf("Klinkt leuk, ik ga erover nadenken.", "Misschien na de feestdagen? Het is nu zo druk.")),
                Objection("email", listOf("Kunt u me een mailtje sturen?", "Stuur maar wat informatie, dan kijk ik ernaar."))
            ),
            warmLines = listOf("Ja, die Treatwell-commissie, dat tikt echt aan.", "Die no-shows zijn echt vervelend, dat klopt.", "Hm, daar had ik nog niet aan gedacht.", "Oké, vertel."),
            agreeLine = "Oké. Dinsdagochtend om tien uur, voordat ik open ga. Dan kunt u me laten zien hoe het eruit zou zien."
        ),
        Persona(
            id = "henk", name = "Henk de Vries", business = "Fietsenmaker De Vries", initials = "HV",
            color = Color(0.12f, 0.62f, 0.42f),
            greeting = "De Vries tweewielers, met Henk.",
            bio = "Fietsenmaker van 58 in Zwolle, zaak van zijn vader overgenomen. Ouderwets, praat rustig maar is nuchter en wantrouwig tegenover verkopers. Klanten komen al dertig jaar via mond-tot-mond. Heeft een oude website uit 2012 die niet werkt op de telefoon. Verkoopt steeds meer e-bikes en krijgt veel telefoontjes met vragen over openingstijden en reparaties.",
            male = true,
            relevant = listOf("google", "reparatie", "onderhoud", "e-bike", "afspraak", "openingstijden", "telefoon", "bellen", "reviews", "occasions", "voorraad", "webshop", "lease", "werkplaats", "mobiel"),
            objections = listOf(
                Objection("who", listOf("Met wie spreek ik?", "En u bent?")),
                Objection("noneed", listOf("Ik zit hier al dertig jaar, de mensen weten me wel te vinden.", "Mond-tot-mond, meer heb ik nooit nodig gehad.")),
                Objection("haveone", listOf("We hebben al een website hoor.", "Mijn zoon heeft ooit een website gemaakt, die doet het prima.")),
                Objection("price", listOf("Wat gaat me dat kosten?", "Daar hangt vast een flink prijskaartje aan.")),
                Objection("busy", listOf("Ik sta in de werkplaats, ik heb niet veel tijd.", "Ik heb een klant aan de balie staan.")),
                Objection("email", listOf("Stuur maar een brief of een mailtje.", "Laat maar een folder achter, dan kijk ik er eens naar."))
            ),
            warmLines = listOf("Ja, die telefoon gaat de hele dag over openingstijden, dat klopt.", "Hm. Dat is wel waar.", "Nou, dat is een eerlijk antwoord.", "Ga verder."),
            agreeLine = "Nou goed. Kom maandagmiddag maar even langs, dan ben ik dicht. Een kwartiertje."
        ),
        Persona(
            id = "mark", name = "Mark Jansen", business = "Gentlemen's Cut", initials = "MJ",
            color = Color(0.54f, 0.35f, 0.17f),
            greeting = "Gentlemen's Cut, Mark.",
            bio = "Eigenaar van twee barbershops in Rotterdam. Is twee jaar geleden genaaid door een marketingbureau dat 3.500 euro rekende voor een template-site waar niemand op kwam. Sceptisch, stelt scherpe vragen: wat maakt jou anders, heb je voorbeelden, wat levert het op. Heeft een hekel aan vage beloftes en respecteert eerlijkheid.",
            male = true,
            relevant = listOf("voorbeelden", "portfolio", "resultaten", "online boeken", "google", "reviews", "twee vestigingen", "vestiging", "instagram", "no-show", "aanbetaling", "vindbaar", "boekingen"),
            objections = listOf(
                Objection("who", listOf("Oké, en van welk bedrijf ben je?", "Waar gaat dit over?")),
                Objection("burned", listOf("Ik heb twee jaar geleden 3.500 euro aan een bureau betaald en er kwam niks van. Dus nee.", "Iedereen die belt zegt hetzelfde. De vorige heeft me ook genaaid.")),
                Objection("proof", listOf("Wat kun je me echt laten zien? Resultaten, geen praatjes.", "Heb je voorbeelden van zaken zoals de mijne?")),
                Objection("different", listOf("En wat maakt jou anders dan die vorige?", "Waarom zou ik jou wel vertrouwen?")),
                Objection("price", listOf("Wat kost het, en wat krijg ik daar precies voor?", "Noem gewoon een bedrag. Ik heb geen zin in dat gedraai."))
            ),
            warmLines = listOf("Oké, dat is eerlijker dan de vorige.", "Ja, online boeken met aanbetaling, daar zou ik wel wat aan hebben.", "Oké. Dat is een echt antwoord.", "Fair enough."),
            agreeLine = "Prima. Stuur me twee sites die je hebt gemaakt, en dan bellen we vrijdagochtend een kwartier. Als het me bevalt, praten we verder."
        ),
        Persona(
            id = "sanne", name = "Sanne Bakker", business = "Nails by Sanne", initials = "SB",
            color = Color(0.91f, 0.26f, 0.17f),
            greeting = "Hoi, met Sanne!",
            bio = "Heeft een nagelsalon aan huis in Haarlem. Heel vriendelijk en kletserig, waardoor je makkelijk gaat doorpraten. Alle afspraken gaan via WhatsApp en Instagram. Houdt de boot af met 'leuk, ik denk erover na'. De echte test is een concrete vervolgafspraak krijgen in plaats van een vaag misschien.",
            male = false,
            relevant = listOf("whatsapp", "instagram", "dm", "online boeken", "boeken", "agenda", "no-show", "aanbetaling", "prijslijst", "foto", "portfolio", "google", "reviews", "aan huis"),
            objections = listOf(
                Objection("who", listOf("Oh hoi! Sorry, met wie spreek ik?", "Oh! Waar gaat het over?")),
                Objection("haveone", listOf("Eerlijk gezegd werkt Instagram echt goed voor mij.", "Mijn klanten appen me gewoon, dat is juist zo persoonlijk.")),
                Objection("maybe", listOf("Klinkt leuk! Ik ga erover nadenken.", "Misschien na de feestdagen? Het is nu zo gek druk.")),
                Objection("price", listOf("Wat kost zoiets ongeveer? Ik werk vanuit huis hoor.", "Ik heb daar nu eigenlijk geen geld voor.")),
                Objection("email", listOf("Kun je me een mailtje sturen? Dan kijk ik als het rustiger is.", "Stuur je Instagram maar, dan check ik het!"))
            ),
            warmLines = listOf("Haha, ik zit inderdaad elke avond appjes te beantwoorden.", "Oké, daar heb je wel gelijk in.", "Hm, daar had ik nog niet zo over nagedacht.", "Oké, vertel eens meer."),
            agreeLine = "Oké, oké. Dinsdag om tien uur, dan heb ik nog geen klant. Dan laat je me zien hoe het eruit zou zien."
        )
    )
}
