package com.sky.coldcall

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

enum class CallState { RINGING, PROSPECT_TALKING, YOUR_TURN, THINKING, ENDED }

class CallModel(context: Context, val persona: Persona, val difficulty: Difficulty, private val micAllowed: Boolean) : VoiceIn.Listener {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    val brain = ProspectBrain(persona, difficulty)
    private val out = VoiceOut(context)
    private val input = VoiceIn(context, this)

    val turns = mutableStateListOf<Turn>()
    var state by mutableStateOf(CallState.RINGING); private set
    var interest by mutableIntStateOf(difficulty.startInterest); private set
    var hint by mutableStateOf<Pair<String, String>?>(null)
    var elapsed by mutableIntStateOf(0); private set
    var report by mutableStateOf<Report?>(null); private set
    var partial by mutableStateOf(""); private set
    var typing by mutableStateOf("")
    val canTalk get() = micAllowed && input.available

    private var outcome = Outcome.NONE
    private var stuck = 0
    private var nudges = 0
    private var started = 0L
    private var loop: Job? = null
    /** Text already heard this turn, before the recognizer restarted after a short silence. */
    private var carried = ""
    private var restarts = 0
    private var turnStart = 0L

    fun start() {
        NeuralVoices.warmUp(persona)
        started = System.currentTimeMillis()
        loop = scope.launch {
            while (isActive) {
                elapsed = ((System.currentTimeMillis() - started) / 1000).toInt()
                tick()
                delay(200)
            }
        }
        scope.launch {
            turns.add(Turn(speaker = Speaker.SYSTEM, text = "Gaat over…"))
            delay((1200L..2400L).random())
            if (state != CallState.ENDED) prospect(persona.greeting, false)
        }
    }

    private suspend fun prospect(line: String, end: Boolean) {
        state = CallState.PROSPECT_TALKING
        turns.add(Turn(speaker = Speaker.PROSPECT, text = line))
        out.speak(line, persona)
        if (state == CallState.ENDED) return
        if (end) {
            turns.add(Turn(speaker = Speaker.SYSTEM, text = if (outcome == Outcome.MEETING) "Afspraak gemaakt. Ze hebben opgehangen." else "Ze hebben opgehangen."))
            delay(900)
            finish()
            return
        }
        state = CallState.YOUR_TURN
        hint = null
        partial = ""; carried = ""; restarts = 0
        turnStart = System.currentTimeMillis()
        if (canTalk) input.start()
    }

    private fun tick() {
        if (state != CallState.YOUR_TURN || !canTalk || !input.listening) return
        val now = System.currentTimeMillis()
        if (input.firstWordAt == null && carried.isBlank()) {
            val n = difficulty.nudgeAfter ?: return
            if ((now - turnStart) / 1000.0 > n && hint == null) {
                input.stop()
                nudges++
                val b = brain.nudge()
                if (b.endCall) outcome = Outcome.HUNG_UP
                scope.launch { prospect(b.line, b.endCall) }
            }
            return
        }
        val limit = difficulty.cutInWords ?: return
        if (currentText().split(' ').count { it.isNotBlank() } > limit) submit(cutOff = true)
    }

    private fun currentText() = (carried + " " + input.partial).trim()

    override fun onPartial(text: String) { partial = (carried + " " + text).trim() }

    override fun onFinal(text: String) {
        if (state != CallState.YOUR_TURN) return
        partial = (carried + " " + text).trim()
        submit()
    }

    override fun onNoSpeech() {
        if (state != CallState.YOUR_TURN) return
        // Recognizer gave up on silence; keep listening so the nudge timer decides.
        if (restarts < 20) { restarts++; scope.launch { delay(150); if (state == CallState.YOUR_TURN) input.start(resume = true) } }
    }

    fun submit(cutOff: Boolean = false) {
        if (state != CallState.YOUR_TURN) return
        val delayS = input.firstWordAt?.let { (it - input.listenStart) / 1000.0 }
        val pauses = input.midPauses
        val text = (if (canTalk) { input.stop(); partial.ifBlank { currentText() } } else typing.also { typing = "" }).trim()
        if (text.isBlank()) { if (canTalk) input.start(); return }
        turns.add(Turn(speaker = Speaker.ME, text = text, startDelay = delayS, midPauses = pauses, cutOff = cutOff))
        state = CallState.THINKING
        hint = null
        partial = ""
        scope.launch {
            delay((350L..800L).random())
            val beat = brain.respond(text, cutOff)
            interest = beat.interest
            beat.outcome?.let { outcome = it }
            if (state != CallState.ENDED) prospect(beat.line, beat.endCall)
        }
    }

    fun imStuck() {
        if (state != CallState.YOUR_TURN) return
        stuck++
        val last = turns.lastOrNull { it.speaker == Speaker.PROSPECT }?.text ?: ""
        hint = Coach.stuckLine(last, brain.pendingKey)
        if (canTalk && partial.isBlank()) input.start()
    }

    fun hangUp() = finish()

    private fun finish() {
        if (state == CallState.ENDED) return
        state = CallState.ENDED
        loop?.cancel()
        input.stop()
        out.stop()
        val r = Coach.review(turns, persona, brain, outcome, stuck, nudges)
        report = r
        Prefs.addHistory(CallRecord(System.currentTimeMillis(), "${persona.name}, ${persona.business}", difficulty, r.outcome, r.average, elapsed))
    }

    fun dispose() {
        finish()
        out.shutdown()
        input.destroy()
        scope.cancel()
    }
}
