package com.sky.coldcall

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.media.PlaybackParams
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import com.k2fsa.sherpa.onnx.OfflineTts
import com.k2fsa.sherpa.onnx.OfflineTtsConfig
import com.k2fsa.sherpa.onnx.OfflineTtsModelConfig
import com.k2fsa.sherpa.onnx.OfflineTtsVitsModelConfig
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import java.io.File
import java.util.Locale
import kotlin.coroutines.resume

/** Natural Dutch voices (Piper neural models via sherpa-onnx). Free and offline. */
object NeuralVoices {
    data class Style(val model: String, val fallback: String, val speed: Float, val pitch: Float)

    fun style(p: Persona): Style = when (p.id) {
        "youssef" -> Style("vits-piper-nl_NL-miro-high", "vits-piper-nl_NL-miro-high", 1.08f, 1.03f)
        "mark" -> Style("vits-piper-nl_NL-alex-medium", "vits-piper-nl_NL-miro-high", 1.02f, 0.97f)
        "henk" -> Style("vits-piper-nl_NL-alex-medium", "vits-piper-nl_NL-miro-high", 0.95f, 0.92f)
        "linh" -> Style("vits-piper-nl_NL-dii-high", "vits-piper-nl_NL-dii-high", 1.05f, 1.03f)
        "sanne" -> Style("vits-piper-nl_NL-dii-high", "vits-piper-nl_NL-dii-high", 1.1f, 1.07f)
        else -> if (p.male) Style("vits-piper-nl_NL-miro-high", "vits-piper-nl_NL-miro-high", 1f, 1f) else Style("vits-piper-nl_NL-dii-high", "vits-piper-nl_NL-dii-high", 1f, 1f)
    }

    private lateinit var ctx: Context
    private val engines = mutableMapOf<String, OfflineTts>()
    private var espeakDir: String? = null

    fun init(c: Context) { ctx = c.applicationContext }

    private fun has(model: String): Boolean = runCatching { ctx.assets.list("Voices/$model")?.any { it.endsWith(".onnx") } == true }.getOrDefault(false)

    val isBundled: Boolean get() = has("vits-piper-nl_NL-miro-high") || has("vits-piper-nl_NL-dii-high")

    fun resolved(s: Style): String? = when { has(s.model) -> s.model; has(s.fallback) -> s.fallback; else -> null }

    private fun copyAssets(path: String, dest: File) {
        val list = ctx.assets.list(path) ?: return
        if (list.isEmpty()) {
            dest.parentFile?.mkdirs()
            ctx.assets.open(path).use { i -> dest.outputStream().use { o -> i.copyTo(o) } }
        } else {
            dest.mkdirs()
            for (f in list) copyAssets("$path/$f", File(dest, f))
        }
    }

    private fun ensureEspeak(): String {
        espeakDir?.let { return it }
        val dest = File(ctx.filesDir, "espeak-ng-data")
        val marker = File(ctx.filesDir, "espeak.ok")
        if (!marker.exists()) {
            dest.deleteRecursively()
            copyAssets("Voices/espeak-ng-data", dest)
            marker.writeText("ok")
        }
        espeakDir = dest.absolutePath
        return dest.absolutePath
    }

    @Synchronized
    fun synthesize(text: String, model: String, speed: Float): Pair<FloatArray, Int>? = runCatching {
        val tts = engines.getOrPut(model) {
            val onnx = ctx.assets.list("Voices/$model")!!.first { it.endsWith(".onnx") }
            val cfg = OfflineTtsConfig(
                model = OfflineTtsModelConfig(
                    vits = OfflineTtsVitsModelConfig(
                        model = "Voices/$model/$onnx",
                        tokens = "Voices/$model/tokens.txt",
                        dataDir = ensureEspeak(),
                        noiseScale = 0.6f,
                        noiseScaleW = 0.8f,
                        lengthScale = 1.0f,
                    ),
                    numThreads = 2,
                    debug = false,
                    provider = "cpu",
                ),
                maxNumSentences = 1,
            )
            OfflineTts(assetManager = ctx.assets, config = cfg)
        }
        val audio = tts.generate(text = text, sid = 0, speed = speed)
        if (audio.samples.isEmpty()) null else audio.samples to audio.sampleRate
    }.getOrNull()

    fun warmUp(p: Persona) {
        val m = resolved(style(p)) ?: return
        Thread { synthesize("Hallo.", m, 1f) }.start()
    }

    fun spoken(text: String): String {
        var t = text.replace("…", ", ").replace(" - ", ", ").replace(" — ", ", ").trim()
        if (t.isNotEmpty() && t.last() !in ".?!") t += "."
        val lower = t.lowercase()
        val starters = listOf("eh", "nou", "ja", "oké", "hm", "oh", "hallo", "hoi", "goedemiddag", "barbershop", "de vries", "gentlemen", "nagelstudio", "nails", "met ")
        if (t.length > 25 && starters.none { lower.startsWith(it) } && (0..3).random() == 0) {
            t = listOf("Eh, ", "Nou, ", "Ja, ", "Hm, ").random() + t.take(1).lowercase() + t.drop(1)
        }
        return t
    }
}

/** Prospect voice out: neural first, Android's own TTS as a fallback. */
class VoiceOut(context: Context) {
    private var track: AudioTrack? = null
    private var sys: TextToSpeech? = null
    private var sysReady = false

    init {
        sys = TextToSpeech(context.applicationContext) { status ->
            if (status == TextToSpeech.SUCCESS) {
                sys?.language = Locale("nl", "NL")
                sysReady = true
            }
        }
    }

    suspend fun speak(text: String, p: Persona) {
        if (Prefs.neuralVoice) {
            val st = NeuralVoices.style(p)
            val model = NeuralVoices.resolved(st)
            if (model != null) {
                val line = NeuralVoices.spoken(text)
                val speed = st.speed * (1f + (Prefs.speechRate - 0.5f) * 2f)
                val out = withContext(Dispatchers.Default) { NeuralVoices.synthesize(line, model, speed) }
                if (out != null) { play(out.first, out.second, st.pitch); return }
            }
        }
        speakSystem(text, p)
    }

    private suspend fun play(samples: FloatArray, rate: Int, pitch: Float) {
        stop()
        val t = AudioTrack.Builder()
            .setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
            .setAudioFormat(AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_FLOAT).setSampleRate(rate).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
            .setBufferSizeInBytes(samples.size * 4)
            .setTransferMode(AudioTrack.MODE_STATIC)
            .build()
        track = t
        t.write(samples, 0, samples.size, AudioTrack.WRITE_BLOCKING)
        runCatching { t.playbackParams = PlaybackParams().setPitch(pitch).setSpeed(1f) }
        t.play()
        val ms = samples.size * 1000L / rate
        var waited = 0L
        while (waited < ms + 150 && track === t && t.playState == AudioTrack.PLAYSTATE_PLAYING) {
            delay(50); waited += 50
            if (t.playbackHeadPosition >= samples.size) break
        }
        if (track === t) { runCatching { t.stop(); t.release() }; track = null }
    }

    private suspend fun speakSystem(text: String, p: Persona) {
        val tts = sys ?: return
        var tries = 0
        while (!sysReady && tries < 30) { delay(100); tries++ }
        if (!sysReady) return
        tts.setPitch(if (p.male) 0.85f else 1.15f)
        tts.setSpeechRate(0.8f + Prefs.speechRate * 0.6f)
        suspendCancellableCoroutine { c ->
            val id = System.nanoTime().toString()
            tts.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}
                override fun onDone(utteranceId: String?) { if (c.isActive) c.resume(Unit) }
                @Deprecated("old") override fun onError(utteranceId: String?) { if (c.isActive) c.resume(Unit) }
                override fun onStop(utteranceId: String?, interrupted: Boolean) { if (c.isActive) c.resume(Unit) }
            })
            tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, id)
        }
    }

    fun stop() {
        track?.let { runCatching { it.stop(); it.release() } }
        track = null
        sys?.stop()
    }

    fun shutdown() {
        stop()
        sys?.shutdown()
        sys = null
    }
}

/** Your voice in: Android speech recognition in Dutch. */
class VoiceIn(context: Context, private val listener: Listener) {
    interface Listener {
        fun onPartial(text: String)
        fun onFinal(text: String)
        fun onNoSpeech()
    }

    private val sr: SpeechRecognizer? = if (SpeechRecognizer.isRecognitionAvailable(context)) SpeechRecognizer.createSpeechRecognizer(context) else null
    val available get() = sr != null
    var listening = false; private set
    var listenStart = 0L; private set
    var firstWordAt: Long? = null; private set
    var lastChangeAt: Long? = null; private set
    var midPauses = 0; private set
    var partial = ""; private set

    init {
        sr?.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) {}
            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) {}
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() {}
            override fun onEvent(eventType: Int, params: Bundle?) {}
            override fun onError(error: Int) {
                if (!listening) return
                listening = false
                if (partial.isNotBlank()) listener.onFinal(partial) else listener.onNoSpeech()
            }
            override fun onPartialResults(b: Bundle?) {
                val text = b?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull() ?: return
                if (text.isBlank() || text == partial) return
                val now = System.currentTimeMillis()
                lastChangeAt?.let { if (now - it > 1200) midPauses++ }
                if (firstWordAt == null) firstWordAt = now
                lastChangeAt = now
                partial = text
                listener.onPartial(text)
            }
            override fun onResults(b: Bundle?) {
                if (!listening) return
                listening = false
                val text = b?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull().orEmpty().ifBlank { partial }
                if (text.isNotBlank()) { partial = text; listener.onFinal(text) } else listener.onNoSpeech()
            }
        })
    }

    /** Start a new turn. Keeps pause counters if `resume` is true (listening again after a short silence). */
    fun start(resume: Boolean = false) {
        val r = sr ?: return
        if (!resume) {
            partial = ""; firstWordAt = null; lastChangeAt = null; midPauses = 0
            listenStart = System.currentTimeMillis()
        }
        val i = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, "nl-NL")
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 1900L)
            putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 1900L)
            putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_MINIMUM_LENGTH_MILLIS, 15000L)
        }
        listening = true
        r.startListening(i)
    }

    fun stop(): String {
        if (listening) { listening = false; sr?.cancel() }
        return partial
    }

    fun destroy() { sr?.destroy() }
}
