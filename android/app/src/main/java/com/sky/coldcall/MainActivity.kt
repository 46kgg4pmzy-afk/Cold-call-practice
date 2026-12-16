package com.sky.coldcall

import android.Manifest
import android.content.pm.PackageManager
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.BarChart
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.Phone
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.core.content.ContextCompat

object Theme {
    val accent = Color(0xFFE8432C)
    val green = Color(0xFF1F9E6B)
    val amber = Color(0xFFF2B33D)
    val callBg = Color(0xFF0F1417)
    val callPanel = Color(0xFF1C2228)
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Prefs.init(this)
        NeuralVoices.init(this)
        enableEdgeToEdge()
        setContent {
            val dark = isSystemInDarkTheme()
            MaterialTheme(colorScheme = if (dark) darkColorScheme(primary = Theme.accent) else lightColorScheme(primary = Theme.accent)) {
                App()
            }
        }
    }
}

@Composable
fun App() {
    val ctx = LocalContext.current
    var tab by remember { mutableIntStateOf(0) }
    var call by remember { mutableStateOf<CallModel?>(null) }
    var pending by remember { mutableStateOf<Pair<Persona, Difficulty>?>(null) }

    val permission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        pending?.let { (p, d) -> call = CallModel(ctx, p, d, granted).also { it.start() } }
        pending = null
    }

    fun startCall(p: Persona, d: Difficulty) {
        val has = ContextCompat.checkSelfPermission(ctx, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        if (has) call = CallModel(ctx, p, d, true).also { it.start() }
        else { pending = p to d; permission.launch(Manifest.permission.RECORD_AUDIO) }
    }

    val c = call
    if (c != null) {
        DisposableEffect(c) { onDispose { c.dispose() } }
        BackHandler { call = null }
        CallScreen(c, onClose = { call = null }, onAgain = { call = null; startCall(c.persona, c.difficulty) })
        return
    }

    Scaffold(bottomBar = {
        NavigationBar {
            NavigationBarItem(selected = tab == 0, onClick = { tab = 0 }, icon = { Icon(Icons.Filled.Phone, null) }, label = { Text("Oefenen") })
            NavigationBarItem(selected = tab == 1, onClick = { tab = 1 }, icon = { Icon(Icons.Filled.MenuBook, null) }, label = { Text("Leren") })
            NavigationBarItem(selected = tab == 2, onClick = { tab = 2 }, icon = { Icon(Icons.Filled.BarChart, null) }, label = { Text("Geschiedenis") })
        }
    }) { pad ->
        val m = Modifier.padding(pad)
        when (tab) {
            0 -> PracticeScreen(m, ::startCall)
            1 -> LearnScreen(m)
            else -> HistoryScreen(m)
        }
    }
}
