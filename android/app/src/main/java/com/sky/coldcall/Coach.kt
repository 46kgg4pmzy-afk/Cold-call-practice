package com.sky.coldcall

import kotlin.math.roundToInt

data class Fix(val said: String, val why: String, val tryInstead: String)

data class Report(
    val verdict: String = "",
    val scores: List<Pair<String, Int>> = emptyList(),
    val average: Double = 0.0,
    val wins: List<String> = emptyList(),
    val fixes: List<Fix> = emptyList(),
    val fillers: Map<String, Int> = emptyMap(),
    val hedges: Map<String, Int> = emptyMap(),
    val hype: Map<String, Int> = emptyMap(),
    val avgWords: Int = 0,
    val longest: Int = 0,
    val questions: Int = 0,
    val avgStartDelay: Double = 0.0,
    val midPauses: Int = 0,
    val stuckOrQuiet: Int = 0,
    val opener: String = "",
    val drill: String = "",
    val outcome: Outcome = Outcome.NONE,
)

object Coach {
    fun opener(p: Persona): String {
        val name = Prefs.meName
        return when (p.id) {
            "youssef" -> "Hey ${p.firstName}, met $name. Ik hou het kort, je staat vast te knippen. Ik maak websites voor barbershops waar klanten zelf online een plek boeken. Hoe regel je dat nu met afspraken?"
            "linh" -> "Goedemiddag, met $name. Ik help nagelstudio's om online boekingen binnen te halen zonder commissie per boeking. Mag ik vragen hoe uw klanten nu meestal boeken?"
            "henk" -> "Goedemiddag meneer De Vries, met $name. Ik zal eerlijk zijn, dit is een koud telefoontje. Ik maak websites voor fietsenmakers, zodat mensen reparaties online inplannen. Krijgt u veel telefoontjes over openingstijden?"
            "mark" -> "Hoi Mark, met $name. Eerlijk gezegd: dit is een koud telefoontje. Ik bouw websites voor barbershops met online boeken en aanbetaling tegen no-shows. Mag ik vragen hoe nieuwe klanten jullie nu vinden?"
            "sanne" -> "Hoi Sanne, met $name! Ik zag je Instagram, echt mooi werk. Ik help nagelstylisten om klanten zelf te laten boeken, zodat je niet de hele avond appjes beantwoordt. Hoe regel je je afspraken nu?"
            else -> "Hoi ${p.firstName}, met $name. Ik hou het kort. Ik maak websites voor zaken zoals ${p.business}. Mag ik vragen hoe nieuwe klanten jullie nu vinden?"
        }
    }

    fun stuckLine(lastProspect: String, pendingKey: String?): Pair<String, String> {
        val t = lastProspect.lowercase()
        val key = pendingKey ?: ""
        fun has(vararg w: String) = w.any { t.contains(it) }
        return when {
            key == "who" || has("wie ", "met wie", "welk bedrijf", "waar gaat") ->
                "Met ${Prefs.meName}. Ik maak websites voor lokale ondernemers, en ik bel omdat ik een korte vraag had over hoe klanten jullie vinden." to "Naam, wat je doet, waarom je belt. In één adem, en dan stoppen."
            key == "price" || has("kost", "hoeveel", "budget", "geld", "bedrag") ->
                "De meeste sites die ik maak liggen ${Prefs.price}, afhankelijk van wat je nodig hebt. Mag ik eerst vragen wat de site voor je zou moeten doen?" to "Noem een echte prijs, en stel daarna meteen een vraag terug."
            key == "email" || has("stuur", "mail", "appje", "dm") ->
                "Doe ik. Zodat het ook echt nuttig is: wat is het belangrijkste dat een website voor jou zou moeten doen?" to "Ga akkoord, en stel één vraag zodat de mail niet het einde van het gesprek is."
            key == "busy" || has("druk", "klant", "kort", "knippen") ->
                "Snap ik helemaal. Kan ik je later vandaag beter bellen, of zal ik het nu in dertig seconden doen?" to "Respecteer hun tijd en laat ze kiezen."
            key == "noneed" || key == "haveone" || has("nodig", "al een", "instagram", "treatwell", "werkt") ->
                "Logisch, en het klinkt alsof het goed loopt. Uit nieuwsgierigheid: wat gebeurt er als iemand je 's avonds op Google vindt?" to "Geef ze eerst gelijk. Vraag dan naar één concreet gat."
            key in listOf("burned", "different", "proof") || has("anders", "vertrouwen", "laten zien", "voorbeelden") ->
                "Terechte vraag. Ik laat het je liever zien dan dat ik het vertel. Mag ik twee sites sturen die ik gemaakt heb, en dan deze week tien minuten bellen?" to "Ga niet in discussie. Bied bewijs en een kleine vervolgstap."
            key == "maybe" || has("nadenken", "misschien", "feestdagen") ->
                "Natuurlijk. Zullen we alvast een kwartiertje volgende week inplannen? Als het niks voor je is, zeg je het gewoon af." to "Maak van een vaag misschien een concreet, vrijblijvend moment."
            else -> "Sorry, ik begin even opnieuw. Kort gezegd: ik help zaken zoals die van jou aan meer klanten via hun website. Is dat iets waar je weleens over nadenkt?" to "Opnieuw beginnen mag. Zeg de korte versie en stel een vraag."
        }
    }

    fun review(turns: List<Turn>, persona: Persona, brain: ProspectBrain, outcome: Outcome, stuck: Int, nudges: Int): Report {
        val mine = turns.filter { it.speaker == Speaker.ME }
        if (mine.isEmpty()) return Report(
            verdict = "Je kwam deze keer niet aan het woord.",
            drill = "Zeg je opening drie keer hardop voordat je opnieuw belt: je naam, wat je doet, één vraag.",
            opener = opener(persona), outcome = outcome
        )
        val sig = mine.map { it to Signals.analyze(it.text, persona.relevant) }
        fun tally(a: List<String>) = a.groupingBy { it }.eachCount()
        val fillers = tally(sig.flatMap { it.second.fillers })
        val hedges = tally(sig.flatMap { it.second.hedges })
        val hype = tally(sig.flatMap { it.second.hype })
        val words = sig.map { it.second.words }
        val avgWords = words.sum() / maxOf(1, words.size)
        val longest = words.maxOrNull() ?: 0
        val questions = sig.count { it.second.question }
        val delays = mine.mapNotNull { it.startDelay }.filter { it in 0.0..60.0 }
        val avgDelay = if (delays.isEmpty()) 0.0 else (delays.average() * 10).roundToInt() / 10.0
        val midPauses = mine.sumOf { it.midPauses }
        val cutOffs = mine.count { it.cutOff }
        val hedgeN = hedges.values.sum(); val hypeN = hype.values.sum(); val fillN = fillers.values.sum()
        fun clamp(v: Double) = v.roundToInt().coerceIn(1, 10)
        val all = " " + mine.joinToString(" ") { it.text.lowercase() } + " "
        fun count(w: String) = all.split(w).size - 1
        val you = count(" je ") + count(" jij ") + count(" jouw ") + count(" u ") + count(" uw ") + count(" jullie ")
        val me = count(" ik ") + count(" wij ") + count(" we ") + count(" mijn ") + count(" ons ") + count(" onze ")

        val confidence = 10 - hedgeN * 1.2 - midPauses * 0.7 - stuck - nudges * 1.5 - (if (avgDelay > 3) 1.5 else 0.0)
        val natural = 10 - hypeN * 2.0 - (if (avgWords > 45) 2 else 0) - (if (longest > 80) 1.5 else 0.0) - fillN * 0.5
        val notSalesy = 10 - hypeN * 2.5 - (if (questions == 0) 3 else 0) - (if (me > you) 2 else 0)
        val clear = (if (avgWords <= 30) 9.0 else if (avgWords <= 45) 7.0 else if (avgWords <= 60) 5.0 else 3.0) - cutOffs * 1.5
        val objections = if (brain.raised == 0) 6.0 else 2 + 8.0 * brain.handled / maxOf(1, brain.raised)
        var step = when (outcome) { Outcome.MEETING -> 10.0; Outcome.CALLBACK, Outcome.SEND_INFO -> 5.0; Outcome.NONE, Outcome.REJECTED -> 3.0; Outcome.HUNG_UP -> 1.0 }
        if (brain.proposedStep && outcome != Outcome.MEETING) step += 2
        val scores = listOf("Zelfvertrouwen" to clamp(confidence), "Klinkt natuurlijk" to clamp(natural), "Niet verkoperig" to clamp(notSalesy), "Kort en duidelijk" to clamp(clear), "Bezwaren" to clamp(objections), "Vervolgstap" to clamp(step))
        val average = (scores.sumOf { it.second }.toDouble() / scores.size * 10).roundToInt() / 10.0

        val verdict = when (outcome) {
            Outcome.MEETING -> if (average >= 7) "Afspraak binnen, en je klonk als een pro." else "Je hebt de afspraak. Nu nog zorgen dat het makkelijker klinkt."
            Outcome.HUNG_UP -> if (hypeN > 0) "Ze hingen op. Het begon te klinken als een verkooppraatje." else if (avgWords > 45) "Ze hingen op. Je antwoorden waren te lang voor een drukke ondernemer." else "Ze hingen op voordat je hun aandacht had."
            Outcome.SEND_INFO, Outcome.CALLBACK -> "Bijna. Je kreeg een zacht misschien, geen echte vervolgstap."
            else -> "Geen vervolgstap deze keer. Hier is wat je er wel een oplevert."
        }

        val wins = mutableListOf<String>()
        val first = sig.first().second
        if (first.introduced && first.reason) wins += "Je opening zei wie je bent en waarom je belt."
        if (questions >= 2) wins += "Je stelde $questions vragen, waardoor het een gesprek bleef in plaats van een pitch."
        if (hypeN == 0) wins += "Geen verkooptaal. Je klonk als een mens, niet als een reclame."
        if (avgWords <= 35) wins += "Je hield je antwoorden kort (gemiddeld $avgWords woorden)."
        if (brain.handled > 0) wins += "Je kwam langs ${brain.handled} ${if (brain.handled == 1) "bezwaar" else "bezwaren"}."
        if (brain.proposedStep) wins += "Je vroeg om een concrete vervolgstap."
        if (sig.any { it.second.relevant }) wins += "Je had het over iets dat ertoe doet voor ${persona.business}."

        val fixes = mutableListOf<Pair<Int, Fix>>()
        val apology = listOf("sorry dat ik stoor", "sorry voor het storen", "sorry dat ik bel", "ik wilde even", "ik wilde alleen", "ik vroeg me af", "als je tijd hebt", "als u tijd heeft")
        sig.forEachIndexed { i, (t, s) ->
            when {
                s.hype.isNotEmpty() -> fixes += 10 to Fix(t.text, "\"${s.hype[0]}\" is verkooptaal. Ondernemers haken af zodra ze dat horen.", "Zeg gewoon wat er voor ze verandert, zoals meer boekingen of geen commissie meer aan Treatwell.")
                i == 0 && !(s.introduced && s.reason) -> fixes += 9 to Fix(t.text, "Je opening zei niet wie je bent en waarom je belt, dus moesten ze ernaar vragen.", opener(persona))
                t.cutOff || s.words > 60 -> fixes += 8 to Fix(t.text, "${s.words} woorden achter elkaar. Aan de telefoon klinkt alles boven de 40 als een speech.", "Zeg je punt in één zin, stel dan een vraag en hou je mond.")
                s.hedges.any { it in apology } -> fixes += 7 to Fix(t.text, "Sorry zeggen dat je belt laat klinken alsof je er niet hoort.", "Laat het sorry weg. \"Ik hou het kort\" respecteert hun tijd en klinkt zelfverzekerd.")
                s.hedges.size >= 2 -> fixes += 6 to Fix(t.text, "Woorden als \"${s.hedges.joinToString("\", \"")}\" laten je onzeker klinken over je eigen aanbod.", "Zeg het als een feit. In plaats van \"ik denk dat ik misschien kan helpen\": \"Ik help zaken zoals die van jou precies daarmee.\"")
                t.midPauses >= 2 -> fixes += 5 to Fix(t.text, "Je viel hier ${t.midPauses} keer stil midden in een zin. Daar klinkt het alsof je vastloopt.", "Als je de draad kwijt bent: stop en stel een vraag. \"Mag ik vragen hoe je dat nu regelt?\"")
            }
        }
        val worst = scores.minByOrNull { it.second }?.first ?: ""
        val drill = when (worst) {
            "Zelfvertrouwen" -> "Zeg je opening vijf keer hardop, en laat je stem aan het eind van elke zin zakken in plaats van omhoog gaan. Doe daarna één gesprek op Warm."
            "Klinkt natuurlijk", "Niet verkoperig" -> "Leg in twee zinnen aan een vriend uit wat je doet, zonder zakelijke woorden. Dat is je pitch."
            "Kort en duidelijk" -> "Volgende gesprek: elk antwoord is één zin plus één vraag. Niet meer."
            "Bezwaren" -> "Open het tabblad Leren, kies twee bezwaren uit dit gesprek en zeg de antwoorden elk drie keer hardop."
            else -> "Bepaal vóór je volgende gesprek precies om welke vervolgstap je vraagt: een dag, een tijd en hoe lang. Vraag er dan ook om."
        }
        return Report(verdict, scores, average, wins.take(3), fixes.sortedByDescending { it.first }.take(4).map { it.second },
            fillers, hedges, hype, avgWords, longest, questions, avgDelay, midPauses, stuck + nudges, opener(persona), drill, outcome)
    }
}
