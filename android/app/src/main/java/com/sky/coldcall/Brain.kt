package com.sky.coldcall

import kotlin.math.roundToInt

class Signals {
    var words = 0
    var hype = listOf<String>()
    var hedges = listOf<String>()
    var fillers = listOf<String>()
    var question = false
    var introduced = false
    var reason = false
    var relevant = false
    var acknowledged = false
    var nextStep = false
    var goodbye = false
    var gavePrice = false

    companion object {
        val hypeWords = listOf("gamechanger", "game changer", "revolutionair", "garantie", "gegarandeerd", "garanderen", "hoger niveau", "next level", "beperkte tijd", "unieke kans", "geweldige kans", "de beste van", "100%", "honderd procent", "cutting edge", "state of the art", "wereldklasse", "exclusief aanbod", "speciale aanbieding", "alleen vandaag", "nu of nooit", "no-brainer", "no brainer", "explosief", "omzet verdubbelen", "verdubbelen", "concurrentie verpletteren", "top notch", "fantastische deal", "skyrocket")
        val hedgeWords = listOf("ik denk", "misschien", "sorry dat ik stoor", "sorry voor het storen", "sorry dat ik bel", "ik wilde even", "ik wilde alleen", "ik vroeg me af", "als het uitkomt", "als dat oké is", "als dat goed is", "hopelijk", "waarschijnlijk", "een beetje", "ik weet niet", "ik weet het niet", "als je tijd hebt", "als u tijd heeft", "snapt u", "snap je wat ik bedoel", "of zo")
        val fillerWords = listOf("eh", "ehm", "uh", "uhm", "euh", "zeg maar", "weet je", "nou ja", "dus ja", "gewoon", "eigenlijk", "dinges", "enzo")
        val ackWords = listOf("snap ik", "begrijp ik", "dat begrijp ik", "terecht", "klopt", "helemaal goed", "logisch", "goed punt", "dat snap ik", "natuurlijk", "precies", "geen probleem", "dat is eerlijk", "fair", "heel begrijpelijk", "dat hoor ik vaker", "je hebt gelijk", "u heeft gelijk", "snap ik helemaal")
        val stepWords = listOf("afspraak", "minuten", "minuutjes", "kwartier", "kwartiertje", "maandag", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag", "morgen", "volgende week", "deze week", "terugbellen", "terug bellen", "langskomen", "langs komen", "even langs", "laten zien", "even bellen", "agenda", "schikt het", "uitkomt", "voorbeelden", "voorbeeld", "ontwerp", "mockup", "opzetje", "gratis ontwerp", "koffie")
        val byeWords = listOf(" doei", " dag ", " daag", "fijne dag", "fijne middag", "fijne avond", "prettige dag", "bedankt voor uw tijd", "bedankt voor je tijd", "tot ziens", "tot later", "doeg")
        val qStarts = listOf("hoe ", "wat ", "wanneer ", "wie ", "waar ", "waarom ", "welke ", "heb je", "heeft u", "hebt u", "ben je", "bent u", "is het", "zou je", "zou u", "kan ik vragen", "mag ik vragen", "doe je", "doet u", "krijg je", "krijgt u", "werk je", "werkt u", "gebruik je", "gebruikt u")

        fun analyze(raw: String, relevantWords: List<String>): Signals {
            val cleaned = raw.lowercase().map { if (it.isLetterOrDigit() || "'%-€$ ".contains(it)) it else ' ' }.joinToString("")
            val t = " $cleaned "
            val s = Signals()
            s.words = raw.split(' ', '\n').count { it.isNotBlank() }
            fun hits(list: List<String>): List<String> {
                val out = mutableListOf<String>()
                for (w in list) {
                    var from = 0
                    while (true) {
                        val i = t.indexOf(" $w ", from)
                        if (i < 0) break
                        out.add(w)
                        from = i + w.length + 1
                    }
                }
                return out
            }
            s.hype = hits(hypeWords)
            s.hedges = hits(hedgeWords)
            s.fillers = hits(fillerWords)
            s.question = raw.contains("?") || qStarts.any { t.contains(" $it") }
            s.introduced = t.contains(" mijn naam") || t.contains(" met ") || t.contains(" ik ben ") || t.contains(" spreekt met")
            s.reason = t.contains("website") || t.contains("webdesign") || t.contains("site") || t.contains("ik bel ") || t.contains("reden") || t.contains("waarom ik bel")
            s.relevant = relevantWords.any { t.contains(it) }
            s.acknowledged = ackWords.any { t.contains(it) }
            s.nextStep = stepWords.any { t.contains(it) }
            s.goodbye = byeWords.any { t.contains(it) }
            s.gavePrice = raw.contains("€") || t.contains("euro") || Regex("\\d{3,}").containsMatchIn(t) || t.contains("honderd") || t.contains("duizend") || t.contains("vanaf") || t.contains("hangt af") || t.contains("tussen de")
            return s
        }
    }
}

data class Beat(val line: String, val interest: Int, val endCall: Boolean, val outcome: Outcome?)

class ProspectBrain(val persona: Persona, val difficulty: Difficulty) {
    var interest = difficulty.startInterest
        private set
    private val queue: MutableList<Objection>
    private var pending: Objection? = null
    var handled = 0
        private set
    var raised = 0
        private set
    var proposedStep = false
        private set
    val pendingKey: String? get() = pending?.key
    private var weakStreak = 0
    private var turn = 0
    private val used = mutableSetOf<String>()
    private var nudges = 0

    init {
        val q = persona.objections.toMutableList()
        val first = q.firstOrNull { it.key == "who" }
        q.removeAll { it.key == "who" }
        q.shuffle()
        val keep = when (difficulty) { Difficulty.WARM -> 2; Difficulty.REALISTIC -> 3; Difficulty.TOUGH -> 4 }
        queue = q.take(keep).toMutableList()
        if (first != null) queue.add(0, first)
    }

    private val neededHandled get() = when (difficulty) { Difficulty.WARM -> 1; Difficulty.REALISTIC -> 2; Difficulty.TOUGH -> 3 }
    private val neededInterest get() = when (difficulty) { Difficulty.WARM -> 45; Difficulty.REALISTIC -> 58; Difficulty.TOUGH -> 68 }

    private fun pick(lines: List<String>): String {
        val fresh = lines.filter { it !in used }
        val l = (fresh.ifEmpty { lines }).randomOrNull() ?: "Oké."
        used.add(l)
        return l
    }

    fun nudge(): Beat {
        nudges++
        if (nudges >= 3) return Beat("Oké, ik hang op. Doei.", interest, true, Outcome.HUNG_UP)
        interest -= 6
        val l = if (nudges == 1) pick(listOf("Hallo?", "Ben je er nog?", "Hallo? Hoor je me?")) else pick(listOf("Hallo? Ik heb wel wat anders te doen.", "…Hallo?"))
        return Beat(l, interest, false, null)
    }

    fun respond(text: String, cutOff: Boolean): Beat {
        turn++
        nudges = 0
        val s = Signals.analyze(text, persona.relevant)
        val negScale = when (difficulty) { Difficulty.WARM -> 0.5; Difficulty.REALISTIC -> 1.0; Difficulty.TOUGH -> 1.5 }
        var pos = 0.0
        var neg = 0.0
        if (s.relevant) pos += 8
        if (s.question) pos += 6
        if (s.acknowledged) pos += 5
        if (s.words in 1..35) pos += 4
        neg += minOf(2, s.hype.size) * 10.0
        neg += minOf(3, s.hedges.size) * 4.0
        if (cutOff || s.words > (difficulty.cutInWords ?: 110)) neg += 10
        if (turn == 1 && !(s.introduced || s.reason)) neg += 6
        val delta = pos - neg * negScale
        interest = (interest + delta.roundToInt()).coerceIn(0, 100)
        val weak = delta < 0
        weakStreak = if (weak) weakStreak + 1 else 0

        if (s.goodbye && !s.nextStep) return Beat(pick(listOf("Oké. Doei.", "Oké, fijne dag.", "Ja. Dag.")), interest, true, null)

        val limit = when (difficulty) { Difficulty.WARM -> 5; Difficulty.REALISTIC -> 3; Difficulty.TOUGH -> 2 }
        if (interest <= 5 || weakStreak >= limit) {
            val l = if (s.hype.isEmpty()) pick(listOf("Nee, ik heb geen interesse. Fijne dag.", "Kijk, ik moet gaan. Niks voor mij.", "Ik pas. Doei."))
            else pick(listOf("Dit klinkt als een verkooppraatje. Geen interesse, doei.", "Ja, ik krijg elke dag van dit soort telefoontjes. Nee, dank je."))
            return Beat(l, interest, true, Outcome.HUNG_UP)
        }

        if (cutOff) return Beat(pick(listOf("Wacht even, wacht even. Wat verkoop je nou precies?", "Sorry, ik ga je even onderbreken. Waar wil je naartoe?", "Oké, rustig aan. Wat wil je nou eigenlijk van me?")), interest, false, null)

        pending?.let { p ->
            val answered = !weak && (s.acknowledged || s.question || s.relevant || (p.key == "price" && s.gavePrice) || (p.key == "who" && (s.introduced || s.reason)))
            if (answered) { handled++; pending = null }
        }

        if (s.nextStep) {
            proposedStep = true
            if (interest >= neededInterest && handled >= neededHandled) return Beat(persona.agreeLine, maxOf(interest, 75), true, Outcome.MEETING)
            if (interest >= neededInterest - 15) return Beat(pick(listOf("Weet ik niet. Stuur eerst maar wat op.", "Ik ga erover nadenken. Stuur maar een mailtje.", "Misschien. Bel volgende week maar terug, ik heb het druk.")), interest, false, Outcome.SEND_INFO)
        }

        val p = pending
        if (p != null && weak) return Beat(pick(p.lines), interest, false, null)

        var prefix = ""
        if (!weak && handled > 0 && (0..2).random() == 0) prefix = pick(persona.warmLines) + " "

        if (pending == null && queue.isNotEmpty()) {
            val o = queue.removeAt(0)
            pending = o
            raised++
            return Beat(prefix + pick(o.lines), interest, false, null)
        }
        if (interest >= neededInterest) return Beat(prefix + pick(listOf("Oké. Wat stel je dan voor?", "Goed, wat is dan de volgende stap?", "En hoe zou dat er voor mij uitzien?")), interest, false, null)
        return Beat(prefix + pick(listOf("Hoe lang duurt zoiets?", "En wat krijg ik dan precies?", "Oké, en waarom zou mij dat iets kunnen schelen?", "Hm-hm. En?", "En wat is er anders aan jou?")), interest, false, null)
    }
}
