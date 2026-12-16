package com.sky.coldcall

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.CallEnd
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Lightbulb
import androidx.compose.material.icons.filled.Phone
import androidx.compose.material.icons.filled.Shuffle
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Slider
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

private val card: Color @Composable get() = MaterialTheme.colorScheme.surfaceVariant

@Composable
fun Avatar(p: Persona, size: Int = 46) {
    Box(Modifier.size(size.dp).clip(CircleShape).background(p.color), contentAlignment = Alignment.Center) {
        Text(p.initials, color = Color.White, fontWeight = FontWeight.Black, fontSize = (size * 0.38).sp)
    }
}

@Composable
fun SectionTitle(t: String) = Text(t, fontSize = 20.sp, fontWeight = FontWeight.Black, modifier = Modifier.padding(top = 18.dp, bottom = 8.dp))

// ---------------- Practice ----------------

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PracticeScreen(modifier: Modifier, onCall: (Persona, Difficulty) -> Unit) {
    var pick by remember { mutableStateOf(Prefs.pick) }
    var diff by remember { mutableStateOf(Prefs.difficulty) }
    var name by remember { mutableStateOf(Prefs.myName) }
    var price by remember { mutableStateOf(Prefs.priceRaw) }
    var offer by remember { mutableStateOf(Prefs.offer) }
    var neural by remember { mutableStateOf(Prefs.neuralVoice) }
    var rate by remember { mutableFloatStateOf(Prefs.speechRate) }

    Column(modifier.fillMaxSize().verticalScroll(rememberScrollState()).statusBarsPadding().padding(16.dp)) {
        Text("Koud bellen oefenen", fontSize = 32.sp, fontWeight = FontWeight.Black)
        Text("Bel een ondernemer die je niet kent, pitch je webdesign en kom langs de bezwaren zonder nerveus of verkoperig te klinken.", color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(top = 6.dp))

        SectionTitle("Wie bel je?")
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Personas.all.forEach { p ->
                Row(
                    Modifier.widthIn(min = 160.dp).clip(RoundedCornerShape(14.dp)).background(card)
                        .border(2.dp, if (pick == p.id) Theme.accent else Color.Transparent, RoundedCornerShape(14.dp))
                        .clickable { pick = p.id; Prefs.pick = p.id }.padding(12.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Avatar(p, 40)
                    Column(Modifier.padding(start = 10.dp)) {
                        Text(p.name, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                        Text(p.business, fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
            Row(
                Modifier.widthIn(min = 160.dp).clip(RoundedCornerShape(14.dp)).background(card)
                    .border(2.dp, if (pick == "random") Theme.accent else Color.Transparent, RoundedCornerShape(14.dp))
                    .clickable { pick = "random"; Prefs.pick = "random" }.padding(12.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Box(Modifier.size(40.dp).clip(CircleShape).background(Color.Gray.copy(alpha = 0.3f)), contentAlignment = Alignment.Center) { Icon(Icons.Filled.Shuffle, null) }
                Text("Verras me", fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(start = 10.dp))
            }
        }

        SectionTitle("Hoe moeilijk?")
        SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth()) {
            Difficulty.entries.forEachIndexed { i, d ->
                SegmentedButton(selected = diff == d, onClick = { diff = d; Prefs.difficulty = d }, shape = SegmentedButtonDefaults.itemShape(i, Difficulty.entries.size)) { Text(d.label) }
            }
        }
        Text(diff.note, fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(top = 6.dp))

        SectionTitle("Jouw pitch")
        OutlinedTextField(name, { name = it; Prefs.myName = it }, label = { Text("Je voornaam") }, singleLine = true, modifier = Modifier.fillMaxWidth())
        OutlinedTextField(price, { price = it; Prefs.priceRaw = it }, label = { Text("Je prijs, zoals je hem aan de telefoon noemt") }, placeholder = { Text(Prefs.DEFAULT_PRICE) }, singleLine = true, modifier = Modifier.fillMaxWidth().padding(top = 8.dp))
        OutlinedTextField(offer, { offer = it; Prefs.offer = it }, label = { Text("Wat je aanbiedt (alleen voor de coaching)") }, modifier = Modifier.fillMaxWidth().padding(top = 8.dp).heightIn(min = 90.dp))

        SectionTitle("Stem van de klant")
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("Natuurlijke stem (neuraal, op je telefoon)", Modifier.weight(1f))
            Switch(neural, { neural = it; Prefs.neuralVoice = it })
        }
        Text(if (NeuralVoices.isBundled) "Klinkt veel menselijker dan de standaard Android-stem. Werkt offline en is gratis." else "Neurale stemmen zitten niet in deze versie. De app gebruikt de Android-stem.", fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("Spreeksnelheid")
            Slider(rate, { rate = it; Prefs.speechRate = it }, valueRange = 0.35f..0.65f, modifier = Modifier.padding(start = 12.dp))
        }

        Button(
            onClick = {
                val p = if (pick == "random") Personas.all.random() else Personas.all.firstOrNull { it.id == pick } ?: Personas.all[0]
                onCall(p, diff)
            },
            colors = ButtonDefaults.buttonColors(containerColor = Theme.green),
            modifier = Modifier.fillMaxWidth().padding(top = 20.dp).height(56.dp)
        ) {
            Icon(Icons.Filled.Phone, null)
            Text("  Bellen", fontSize = 19.sp, fontWeight = FontWeight.Bold)
        }
        Spacer(Modifier.height(24.dp))
    }
}

// ---------------- Call ----------------

@Composable
fun CallScreen(m: CallModel, onClose: () -> Unit, onAgain: () -> Unit) {
    val r = m.report
    if (r != null) { ReviewScreen(r, m, onClose, onAgain); return }
    var showWords by remember { mutableStateOf(Prefs.showWords) }
    val list = rememberLazyListState()
    LaunchedEffect(m.turns.size, m.partial) { val n = m.turns.size + (if (m.partial.isNotBlank()) 1 else 0); if (n > 0) list.animateScrollToItem(n - 1) }

    Column(Modifier.fillMaxSize().background(Theme.callBg)) {
        Column(Modifier.fillMaxWidth().background(Theme.callPanel).statusBarsPadding().padding(vertical = 14.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Avatar(m.persona, 72)
            Text(m.persona.name, color = Color.White, fontSize = 22.sp, fontWeight = FontWeight.Black, modifier = Modifier.padding(top = 6.dp))
            Text("${m.persona.business} · ${m.elapsed / 60}:${"%02d".format(m.elapsed % 60)}", color = Color.White.copy(alpha = 0.6f), fontSize = 14.sp)
            LinearProgressIndicator(progress = { maxOf(4, m.interest) / 100f }, color = Theme.amber, trackColor = Color.White.copy(alpha = 0.12f), modifier = Modifier.width(200.dp).padding(top = 10.dp))
        }
        LazyColumn(state = list, modifier = Modifier.weight(1f).fillMaxWidth().padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item { Spacer(Modifier.height(4.dp)) }
            items(m.turns, key = { it.id }) { t -> Bubble(t, showWords) }
            if (m.partial.isNotBlank() && m.state == CallState.YOUR_TURN) item { Bubble(Turn(speaker = Speaker.ME, text = m.partial), true, live = true) }
            if (m.state == CallState.THINKING) item { Text("…", color = Color.White.copy(alpha = 0.5f), fontSize = 22.sp) }
        }
        m.hint?.let { (line, tip) ->
            Column(Modifier.padding(horizontal = 14.dp, vertical = 6.dp).fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(Theme.amber).clickable { m.hint = null }.padding(12.dp)) {
                Text("Probeer te zeggen", fontWeight = FontWeight.Bold, fontSize = 12.sp, color = Color.Black)
                Text(line, fontWeight = FontWeight.SemiBold, color = Color.Black)
                Text(tip, fontSize = 13.sp, color = Color.Black.copy(alpha = 0.75f))
            }
        }
        Column(Modifier.fillMaxWidth().background(Theme.callPanel).navigationBarsPadding().padding(12.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            val status = when (m.state) {
                CallState.RINGING -> "Gaat over…"
                CallState.PROSPECT_TALKING -> "${m.persona.firstName} praat"
                CallState.YOUR_TURN -> if (m.canTalk) (if (m.partial.isBlank()) "Jouw beurt. Praat gewoon." else "Luistert… even stil om af te ronden") else "Typ je antwoord"
                CallState.THINKING -> "…"
                CallState.ENDED -> "Gesprek beëindigd"
            }
            Text(status, color = Color.White.copy(alpha = 0.7f), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
            if (!m.canTalk) {
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(top = 6.dp)) {
                    OutlinedTextField(m.typing, { m.typing = it }, placeholder = { Text("Zeg iets…") }, modifier = Modifier.weight(1f))
                    IconButton({ m.submit() }) { Icon(Icons.AutoMirrored.Filled.Send, "Verstuur", tint = Color.White) }
                }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(28.dp), modifier = Modifier.padding(top = 10.dp)) {
                RoundButton(Icons.Filled.Lightbulb, "Ik zit vast", Color.White.copy(alpha = 0.15f)) { m.imStuck() }
                RoundButton(Icons.Filled.CallEnd, "Ophangen", Theme.accent, big = true) { m.hangUp() }
                RoundButton(Icons.Filled.Check, "Klaar", Color.White.copy(alpha = 0.15f)) { m.submit() }
            }
            TextButton({ showWords = !showWords; Prefs.showWords = showWords }) {
                Text(if (showWords) "Verberg hun tekst (alleen luisteren)" else "Toon hun tekst", color = Color.White.copy(alpha = 0.6f), fontSize = 12.sp)
            }
        }
    }
}

@Composable
private fun Bubble(t: Turn, showWords: Boolean, live: Boolean = false) {
    when (t.speaker) {
        Speaker.SYSTEM -> Text(t.text, color = Color.White.copy(alpha = 0.5f), fontSize = 13.sp, modifier = Modifier.fillMaxWidth().padding(4.dp))
        Speaker.PROSPECT -> Row(Modifier.fillMaxWidth()) {
            Text(t.text, color = Color.White, modifier = Modifier.widthIn(max = 300.dp).clip(RoundedCornerShape(18.dp)).background(Color.White.copy(alpha = 0.12f)).padding(12.dp).then(if (showWords) Modifier else Modifier.blur(8.dp)))
        }
        Speaker.ME -> Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
            Text(t.text + if (t.cutOff) " —" else "", color = Color.White, modifier = Modifier.widthIn(max = 300.dp).clip(RoundedCornerShape(18.dp)).background(if (live) Color(0x882F6FED) else Color(0xFF2F6FED)).padding(12.dp))
        }
    }
}

@Composable
private fun RoundButton(icon: ImageVector, label: String, bg: Color, big: Boolean = false, onClick: () -> Unit) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(if (big) 72.dp else 60.dp).clip(CircleShape).background(bg).clickable(onClick = onClick), contentAlignment = Alignment.Center) {
            Icon(icon, label, tint = Color.White, modifier = Modifier.size(if (big) 30.dp else 24.dp))
        }
        Text(label, color = Color.White, fontSize = 12.sp, modifier = Modifier.padding(top = 4.dp))
    }
}

// ---------------- Review ----------------

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun ReviewScreen(r: Report, m: CallModel, onClose: () -> Unit, onAgain: () -> Unit) {
    fun col(v: Int) = if (v >= 7) Theme.green else if (v >= 5) Theme.amber else Theme.accent
    Column(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background).verticalScroll(rememberScrollState()).statusBarsPadding().navigationBarsPadding().padding(16.dp)) {
        Text("${m.persona.name} · ${m.difficulty.label} · ${m.elapsed / 60}:${"%02d".format(m.elapsed % 60)}", fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(r.verdict, fontSize = 28.sp, fontWeight = FontWeight.Black, lineHeight = 32.sp, modifier = Modifier.padding(top = 6.dp))
        Text("${r.outcome.label} · ${"%.1f".format(r.average)}/10", color = MaterialTheme.colorScheme.background, fontWeight = FontWeight.SemiBold,
            modifier = Modifier.padding(top = 10.dp).clip(RoundedCornerShape(50)).background(MaterialTheme.colorScheme.onBackground).padding(horizontal = 12.dp, vertical = 6.dp))

        if (r.scores.isNotEmpty()) {
            SectionTitle("Score")
            r.scores.forEach { (k, v) ->
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(vertical = 4.dp)) {
                    Text(k, Modifier.width(140.dp))
                    LinearProgressIndicator(progress = { v / 10f }, color = col(v), trackColor = Color.Gray.copy(alpha = 0.2f), modifier = Modifier.weight(1f).height(10.dp).clip(RoundedCornerShape(5.dp)))
                    Text("$v", fontWeight = FontWeight.Bold, modifier = Modifier.width(30.dp).padding(start = 8.dp))
                }
            }
            SectionTitle("In cijfers")
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp), maxItemsInEachRow = 2) {
                Stat("${r.avgWords}", "woorden per antwoord (streef naar onder de 40)")
                Stat("${r.questions}", "van je antwoorden bevatten een vraag")
                Stat("%.1fs".format(r.avgStartDelay), "voordat je begon te praten")
                Stat("${r.midPauses}", "lange stiltes midden in een zin")
                Stat("${r.longest}", "woorden in je langste antwoord")
                Stat("${r.stuckOrQuiet}", "keer vastgelopen of stil")
            }
            SectionTitle("Stopwoorden en twijfel")
            Chips(r.fillers + r.hedges, "Niks gevonden. Netjes.")
            Text("Spraakherkenning laat \"eh\" en \"ehm\" vaak weg, dus de stiltes midden in een zin zeggen meer over vastlopen.", fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(top = 6.dp))
            SectionTitle("Verkooptaal")
            Chips(r.hype, "Geen. Je bleef echt.")
        }
        if (r.fixes.isNotEmpty()) {
            SectionTitle("Zeg het beter")
            r.fixes.forEach { f ->
                Column(Modifier.fillMaxWidth().padding(bottom = 10.dp).clip(RoundedCornerShape(14.dp)).background(card).padding(14.dp)) {
                    Text("“${f.said}”", textDecoration = TextDecoration.LineThrough, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(f.why, fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(top = 4.dp))
                    Text("Probeer: “${f.tryInstead}”", fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(top = 6.dp))
                }
            }
        }
        if (r.wins.isNotEmpty()) {
            SectionTitle("Wat goed ging")
            r.wins.forEach { Text("✓  $it", modifier = Modifier.padding(vertical = 3.dp)) }
        }
        SectionTitle("Een sterkere opening voor ${m.persona.firstName}")
        Text("“${r.opener}”", fontWeight = FontWeight.SemiBold)
        Column(Modifier.padding(top = 20.dp).fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Theme.accent).padding(16.dp)) {
            Text("Voor je volgende gesprek", color = Color.White, fontWeight = FontWeight.Bold)
            Text(r.drill, color = Color.White, modifier = Modifier.padding(top = 4.dp))
        }
        var showT by remember { mutableStateOf(false) }
        TextButton({ showT = !showT }, modifier = Modifier.padding(top = 12.dp)) { Text(if (showT) "Verberg gesprek" else "Volledig gesprek") }
        if (showT) m.turns.filter { it.speaker != Speaker.SYSTEM }.forEach { t ->
            Text(buildAnnotatedString {
                withStyle(SpanStyle(fontWeight = FontWeight.Bold)) { append(if (t.speaker == Speaker.ME) "Jij: " else "${m.persona.firstName}: ") }
                append(t.text)
            }, modifier = Modifier.padding(vertical = 3.dp))
        }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.padding(top = 20.dp)) {
            Button(onAgain, colors = ButtonDefaults.buttonColors(containerColor = Theme.green), modifier = Modifier.weight(1f)) { Text("Nog een keer") }
            Button(onClose, colors = ButtonDefaults.buttonColors(containerColor = card, contentColor = MaterialTheme.colorScheme.onSurface), modifier = Modifier.weight(1f)) { Text("Klaar") }
        }
        Spacer(Modifier.height(24.dp))
    }
}

@Composable
private fun Stat(v: String, label: String) {
    Column(Modifier.widthIn(min = 150.dp, max = 180.dp).clip(RoundedCornerShape(14.dp)).background(card).padding(12.dp)) {
        Text(v, fontSize = 26.sp, fontWeight = FontWeight.Black)
        Text(label, fontSize = 12.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun Chips(d: Map<String, Int>, empty: String) {
    if (d.isEmpty()) { Text(empty, color = MaterialTheme.colorScheme.onSurfaceVariant); return }
    FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        d.entries.sortedByDescending { it.value }.forEach {
            Text("${it.key} ×${it.value}", fontSize = 14.sp, modifier = Modifier.clip(RoundedCornerShape(50)).background(card).padding(horizontal = 10.dp, vertical = 4.dp))
        }
    }
}

// ---------------- Learn ----------------

@Composable
fun LearnScreen(modifier: Modifier) {
    var open by remember { mutableStateOf<LessonGroup?>(null) }
    val g = open
    if (g != null) {
        androidx.activity.compose.BackHandler { open = null }
        Column(modifier.fillMaxSize().verticalScroll(rememberScrollState()).statusBarsPadding().padding(16.dp)) {
            TextButton({ open = null }) { Text("‹ Leren") }
            Text(g.title, fontSize = 26.sp, fontWeight = FontWeight.Black)
            Text(g.summary, fontSize = 17.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(vertical = 8.dp))
            g.lessons.forEach { l ->
                Column(Modifier.fillMaxWidth().padding(bottom = 12.dp).clip(RoundedCornerShape(16.dp)).background(card).padding(16.dp)) {
                    Text(l.title, fontWeight = FontWeight.Bold, fontSize = 17.sp)
                    Text(l.body, modifier = Modifier.padding(top = 4.dp))
                    if (l.say.isNotEmpty()) {
                        Text("Zeg", color = Theme.green, fontWeight = FontWeight.Bold, fontSize = 12.sp, modifier = Modifier.padding(top = 8.dp))
                        l.say.forEach { Text("“$it”", fontWeight = FontWeight.Medium, modifier = Modifier.padding(top = 4.dp).fillMaxWidth().clip(RoundedCornerShape(10.dp)).background(Theme.green.copy(alpha = 0.12f)).padding(10.dp)) }
                    }
                    if (l.avoid.isNotEmpty()) {
                        Text("Vermijd", color = Theme.accent, fontWeight = FontWeight.Bold, fontSize = 12.sp, modifier = Modifier.padding(top = 8.dp))
                        Text(l.avoid.joinToString("  ·  ") { "“$it”" }, textDecoration = TextDecoration.LineThrough, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
        }
        return
    }
    LazyColumn(modifier.fillMaxSize().statusBarsPadding().padding(horizontal = 16.dp)) {
        item {
            Text("Leren", fontSize = 32.sp, fontWeight = FontWeight.Black, modifier = Modifier.padding(top = 16.dp))
            Text("Hoe je koud belt zonder nerveus of verkoperig te klinken. Lees een onderdeel en oefen het daarna in een gesprek.", color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(vertical = 8.dp))
        }
        items(Playbook.groups, key = { it.title }) { grp ->
            Row(Modifier.fillMaxWidth().padding(vertical = 6.dp).clip(RoundedCornerShape(14.dp)).background(card).clickable { open = grp }.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(42.dp).clip(RoundedCornerShape(10.dp)).background(Theme.accent), contentAlignment = Alignment.Center) {
                    Text(grp.title.take(1), color = Color.White, fontWeight = FontWeight.Black, fontSize = 20.sp)
                }
                Column(Modifier.padding(start = 14.dp)) {
                    Text(grp.title, fontWeight = FontWeight.Bold)
                    Text(grp.summary, fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }
        }
    }
}

// ---------------- History ----------------

@Composable
fun HistoryScreen(modifier: Modifier) {
    val records = remember { Prefs.history() }
    val fmt = remember { SimpleDateFormat("d MMMM yyyy", Locale("nl", "NL")) }
    LazyColumn(modifier.fillMaxSize().statusBarsPadding().padding(horizontal = 16.dp)) {
        item { Text("Geschiedenis", fontSize = 32.sp, fontWeight = FontWeight.Black, modifier = Modifier.padding(vertical = 16.dp)) }
        if (records.isEmpty()) item { Text("Je gesprekken verschijnen hier met een score, zodat je ziet hoe je vooruitgaat.", color = MaterialTheme.colorScheme.onSurfaceVariant) }
        items(records) { r ->
            Row(Modifier.fillMaxWidth().padding(vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                Text("%.1f".format(r.score), fontSize = 22.sp, fontWeight = FontWeight.Black, color = if (r.score >= 7) Theme.green else if (r.score >= 5) Theme.amber else Theme.accent, modifier = Modifier.width(58.dp))
                Column {
                    Text(r.who, fontWeight = FontWeight.SemiBold)
                    Text("${r.difficulty.label} · ${r.outcome.label} · ${r.seconds / 60}:${"%02d".format(r.seconds % 60)}", fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(fmt.format(Date(r.date)), fontSize = 12.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }
        }
    }
}
