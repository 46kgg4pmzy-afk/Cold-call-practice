package com.sky.coldcall

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.ui.graphics.Color
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

enum class Difficulty(val label: String, val note: String, val nudgeAfter: Double?, val cutInWords: Int?, val startInterest: Int) {
    WARM("Warm", "Staat open voor een gesprek. Een paar milde bezwaren. Goed om je opening soepel te krijgen.", null, null, 45),
    REALISTIC("Realistisch", "Druk en op hun hoede. Meerdere bezwaren, onderbreekt je als je doorratelt. Zoals de meeste echte gesprekken.", 9.0, 75, 30),
    TOUGH("Pittig", "Onderbreekt je, test je, en hangt op als je klinkt als een script of te opdringerig bent.", 6.0, 50, 20)
}

data class Objection(val key: String, val lines: List<String>)

data class Persona(
    val id: String,
    val name: String,
    val business: String,
    val initials: String,
    val color: Color,
    val greeting: String,
    val bio: String,
    val male: Boolean,
    val relevant: List<String>,
    val objections: List<Objection>,
    val warmLines: List<String>,
    val agreeLine: String,
) {
    val firstName: String get() = name.substringBefore(' ')
}

enum class Speaker { ME, PROSPECT, SYSTEM }

data class Turn(
    val id: String = UUID.randomUUID().toString(),
    val speaker: Speaker,
    val text: String,
    val startDelay: Double? = null,
    val midPauses: Int = 0,
    val cutOff: Boolean = false,
)

enum class Outcome(val label: String) {
    MEETING("Afspraak gemaakt"),
    CALLBACK("Mag terugbellen"),
    SEND_INFO("Wil info ontvangen"),
    REJECTED("Afgewezen"),
    HUNG_UP("Opgehangen"),
    NONE("Geen vervolgstap")
}

data class CallRecord(val date: Long, val who: String, val difficulty: Difficulty, val outcome: Outcome, val score: Double, val seconds: Int)

object Prefs {
    const val DEFAULT_OFFER = "Ik maak snelle, moderne websites voor lokale ondernemers, zodat klanten je vinden op Google en direct vanaf hun telefoon kunnen bellen of boeken."
    const val DEFAULT_PRICE = "tussen de 750 en 1.500 euro"
    lateinit var sp: SharedPreferences
    fun init(c: Context) { sp = c.getSharedPreferences("prefs", Context.MODE_PRIVATE) }

    var myName: String
        get() = sp.getString("myName", "") ?: ""
        set(v) = sp.edit().putString("myName", v).apply()
    var offer: String
        get() = sp.getString("offer", DEFAULT_OFFER) ?: DEFAULT_OFFER
        set(v) = sp.edit().putString("offer", v).apply()
    var priceRaw: String
        get() = sp.getString("price", "") ?: ""
        set(v) = sp.edit().putString("price", v).apply()
    val price: String get() = priceRaw.ifBlank { DEFAULT_PRICE }
    var pick: String
        get() = sp.getString("pick", "youssef") ?: "youssef"
        set(v) = sp.edit().putString("pick", v).apply()
    var difficulty: Difficulty
        get() = runCatching { Difficulty.valueOf(sp.getString("difficulty", "REALISTIC")!!) }.getOrDefault(Difficulty.REALISTIC)
        set(v) = sp.edit().putString("difficulty", v.name).apply()
    var neuralVoice: Boolean
        get() = sp.getBoolean("neuralVoice", true)
        set(v) = sp.edit().putBoolean("neuralVoice", v).apply()
    var showWords: Boolean
        get() = sp.getBoolean("showWords", true)
        set(v) = sp.edit().putBoolean("showWords", v).apply()
    var speechRate: Float
        get() = sp.getFloat("speechRate", 0.5f)
        set(v) = sp.edit().putFloat("speechRate", v).apply()

    val meName: String get() = myName.ifBlank { "[je naam]" }

    fun history(): List<CallRecord> = runCatching {
        val a = JSONArray(sp.getString("history", "[]"))
        (0 until a.length()).map { i ->
            val o = a.getJSONObject(i)
            CallRecord(o.getLong("date"), o.getString("who"), Difficulty.valueOf(o.getString("diff")), Outcome.valueOf(o.getString("outcome")), o.getDouble("score"), o.getInt("seconds"))
        }
    }.getOrDefault(emptyList())

    fun addHistory(r: CallRecord) {
        val list = (listOf(r) + history()).take(100)
        val a = JSONArray()
        list.forEach {
            a.put(JSONObject().put("date", it.date).put("who", it.who).put("diff", it.difficulty.name).put("outcome", it.outcome.name).put("score", it.score).put("seconds", it.seconds))
        }
        sp.edit().putString("history", a.toString()).apply()
    }
}
