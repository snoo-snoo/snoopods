package com.blazepods.diy.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.blazepods.diy.ble.BlePodManager
import com.blazepods.diy.ble.ConnectionState
import com.blazepods.diy.game.LiveTrainingUiState
import com.blazepods.diy.game.TrainingEngine
import com.blazepods.diy.model.*
import java.text.SimpleDateFormat
import java.util.*

private val DarkBg = Color(0xFF0B0F17)
private val CardBg = Color(0xFF151C28)
private val AccentCyan = Color(0xFF00DCFF)
private val AccentLime = Color(0xFF00FF6A)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun BlazePodApp(
    bleManager: BlePodManager,
    engine: TrainingEngine,
    onRequestBlePermissionsAndScan: () -> Unit
) {
    val connectionState by bleManager.connectionState.collectAsState()
    val pods by bleManager.pods.collectAsState()
    val sensitivity by bleManager.sensitivity.collectAsState()
    val brightness by bleManager.brightness.collectAsState()
    val liveState by engine.liveState.collectAsState()
    val history by engine.history.collectAsState()

    var selectedTab by remember { mutableIntStateOf(0) }
    var config by remember { mutableStateOf(TrainingConfig()) }

    val colorScheme = darkColorScheme(
        primary = AccentLime,
        secondary = AccentCyan,
        background = DarkBg,
        surface = CardBg,
        onBackground = Color.White,
        onSurface = Color.White
    )

    MaterialTheme(colorScheme = colorScheme) {
        Scaffold(
            containerColor = DarkBg,
            topBar = {
                TopAppBar(
                    title = {
                        Column {
                            Text("SnooPods", fontWeight = FontWeight.Bold, fontSize = 20.sp, color = AccentLime)
                            Text(
                                connectionState.label,
                                fontSize = 12.sp,
                                color = when (connectionState) {
                                    ConnectionState.CONNECTED, ConnectionState.SIMULATION -> AccentLime
                                    ConnectionState.SCANNING, ConnectionState.CONNECTING -> Color(0xFFFFB020)
                                    ConnectionState.DISCONNECTED -> Color(0xFF8A94A6)
                                }
                            )
                        }
                    },
                    colors = TopAppBarDefaults.topAppBarColors(containerColor = CardBg),
                    actions = {
                        if (connectionState == ConnectionState.CONNECTED || connectionState == ConnectionState.SIMULATION) {
                            IconButton(onClick = { bleManager.turnOffAllPods() }) {
                                Icon(Icons.Default.Lightbulb, contentDescription = "Alle LEDs aus", tint = AccentCyan)
                            }
                            IconButton(onClick = {
                                engine.stopSession()
                                bleManager.disconnect()
                            }) {
                                Icon(Icons.Default.LinkOff, contentDescription = "Trennen", tint = Color(0xFFFF5252))
                            }
                        }
                    }
                )
            },
            bottomBar = {
                NavigationBar(containerColor = CardBg) {
                    NavigationBarItem(
                        selected = selectedTab == 0,
                        onClick = { selectedTab = 0 },
                        icon = { Icon(Icons.Default.Sensors, contentDescription = "Pods") },
                        label = { Text("8 Pods") }
                    )
                    NavigationBarItem(
                        selected = selectedTab == 1,
                        onClick = { selectedTab = 1 },
                        icon = { Icon(Icons.Default.FlashOn, contentDescription = "Training") },
                        label = { Text("Training") }
                    )
                    NavigationBarItem(
                        selected = selectedTab == 2,
                        onClick = { selectedTab = 2 },
                        icon = { Icon(Icons.Default.BarChart, contentDescription = "Ergebnisse") },
                        label = { Text("Statistik") }
                    )
                }
            }
        ) { innerPadding ->
            Box(modifier = Modifier.padding(innerPadding).fillMaxSize()) {
                when (selectedTab) {
                    0 -> PodsDashboardScreen(
                        connectionState = connectionState,
                        pods = pods,
                        sensitivity = sensitivity,
                        brightness = brightness,
                        onScanBle = onRequestBlePermissionsAndScan,
                        onEnableSim = { bleManager.enableSimulationMode() },
                        onPing = { bleManager.pingPods() },
                        onIdentifyPod = { bleManager.identifyPod(it) },
                        onSensitivityChange = { bleManager.setSensitivity(it) },
                        onBrightnessChange = { bleManager.setBrightness(it) }
                    )

                    1 -> TrainingScreen(
                        connectionState = connectionState,
                        pods = pods,
                        config = config,
                        liveState = liveState,
                        onConfigChange = { config = it },
                        onStart = { engine.startSession(config) },
                        onStop = { engine.stopSession() },
                        onVirtualPodTap = { bleManager.simulatePodTap(it) },
                        onEnableSim = { bleManager.enableSimulationMode() }
                    )

                    2 -> HistoryScreen(history = history)
                }
            }
        }
    }
}

@Composable
private fun PodsDashboardScreen(
    connectionState: ConnectionState,
    pods: List<PodState>,
    sensitivity: Int,
    brightness: Int,
    onScanBle: () -> Unit,
    onEnableSim: () -> Unit,
    onPing: () -> Unit,
    onIdentifyPod: (Int) -> Unit,
    onSensitivityChange: (Int) -> Unit,
    onBrightnessChange: (Int) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // Verbindungs-Karte
        Card(
            colors = CardDefaults.cardColors(containerColor = CardBg),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text("Verbindung (Pod #1 Master → Pods #2–#8)", fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                    Button(
                        onClick = onScanBle,
                        modifier = Modifier.weight(1f),
                        colors = ButtonDefaults.buttonColors(containerColor = AccentCyan, contentColor = Color.Black)
                    ) {
                        Icon(Icons.Default.BluetoothSearching, contentDescription = null, modifier = Modifier.size(18.dp))
                        Spacer(Modifier.width(6.dp))
                        Text("BLE Verbinden", fontWeight = FontWeight.Bold)
                    }
                    OutlinedButton(
                        onClick = onEnableSim,
                        modifier = Modifier.weight(1f),
                        border = BorderStroke(1.dp, AccentLime)
                    ) {
                        Icon(Icons.Default.SportsEsports, contentDescription = null, tint = AccentLime, modifier = Modifier.size(18.dp))
                        Spacer(Modifier.width(6.dp))
                        Text("Demo (8 Pods)", color = AccentLime)
                    }
                }
                if (connectionState == ConnectionState.CONNECTED) {
                    TextButton(onClick = onPing) {
                        Icon(Icons.Default.Refresh, contentDescription = null, modifier = Modifier.size(16.dp))
                        Spacer(Modifier.width(4.dp))
                        Text("Status aller 8 Pods abfragen (Ping)")
                    }
                }
            }
        }

        // 8-Pod Status-Raster (4x2)
        val onlineCount = pods.count { it.online }
        Text(
            "Pod-Übersicht ($onlineCount / 8 online) – Tippen zum Blink-Test",
            fontWeight = FontWeight.SemiBold,
            fontSize = 14.sp,
            color = Color(0xFFB4C0D3)
        )

        PodGrid8(
            pods = pods,
            onPodClick = { pod -> onIdentifyPod(pod.id) }
        )

        // Sensor- & LED-Einstellungen
        Card(
            colors = CardDefaults.cardColors(containerColor = CardBg),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text("Schlag-Empfindlichkeit (Piezo): $sensitivity / 10", fontWeight = FontWeight.Medium)
                Slider(
                    value = sensitivity.toFloat(),
                    onValueChange = { onSensitivityChange(it.toInt()) },
                    valueRange = 1f..10f,
                    steps = 8
                )
                Text("LED-Helligkeit: ${(brightness * 100) / 255} %", fontWeight = FontWeight.Medium)
                Slider(
                    value = brightness.toFloat(),
                    onValueChange = { onBrightnessChange(it.toInt()) },
                    valueRange = 25f..255f
                )
            }
        }
    }
}

@Composable
private fun TrainingScreen(
    connectionState: ConnectionState,
    pods: List<PodState>,
    config: TrainingConfig,
    liveState: LiveTrainingUiState,
    onConfigChange: (TrainingConfig) -> Unit,
    onStart: () -> Unit,
    onStop: () -> Unit,
    onVirtualPodTap: (Int) -> Unit,
    onEnableSim: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        if (connectionState == ConnectionState.DISCONNECTED) {
            Card(
                colors = CardDefaults.cardColors(containerColor = Color(0xFF281D15)),
                shape = RoundedCornerShape(14.dp)
            ) {
                Row(
                    modifier = Modifier.padding(14.dp).fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        "Noch kein Master-Pod verbunden.",
                        fontSize = 13.sp,
                        color = Color(0xFFFFC168),
                        modifier = Modifier.weight(1f)
                    )
                    TextButton(onClick = onEnableSim) {
                        Text("Demo starten", color = AccentLime, fontWeight = FontWeight.Bold)
                    }
                }
            }
        }

        // Live-HUD während Training
        if (liveState.isRunning) {
            Card(
                colors = CardDefaults.cardColors(containerColor = CardBg),
                shape = RoundedCornerShape(18.dp),
                border = BorderStroke(1.dp, AccentCyan)
            ) {
                Column(
                    modifier = Modifier.padding(18.dp).fillMaxWidth(),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Text(liveState.statusBanner, color = AccentCyan, fontWeight = FontWeight.SemiBold)
                    if (liveState.countdownText != null) {
                        Text(
                            liveState.countdownText,
                            fontSize = 54.sp,
                            fontWeight = FontWeight.Black,
                            color = AccentLime
                        )
                    } else {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceEvenly
                        ) {
                            StatChip("Zeit", if (config.mode == TrainingMode.SIMON_SEQUENCE) "Lvl ${liveState.simonLevel}" else "${liveState.remainingSec}s")
                            StatChip("Treffer", "${liveState.hits}")
                            StatChip("Ø Reak.", if (liveState.avgReactionMs > 0) "${liveState.avgReactionMs} ms" else "-")
                        }
                        if (config.mode == TrainingMode.VERSUS_2P) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceEvenly
                            ) {
                                Text("Blau: ${liveState.teamBlueHits}", color = PodColor.BLUE.composeColor, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                                Text("Rot: ${liveState.teamRedHits}", color = PodColor.RED.composeColor, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                            }
                        }
                    }

                    Spacer(Modifier.height(4.dp))
                    PodGrid8(
                        pods = pods.take(config.activePodCount),
                        onPodClick = { pod -> onVirtualPodTap(pod.id) }
                    )

                    if (connectionState == ConnectionState.SIMULATION) {
                        Text(
                            "Demo-Modus: Tippe direkt auf den leuchtenden Pod!",
                            fontSize = 12.sp,
                            color = Color(0xFF9AA7BD)
                        )
                    }

                    Button(
                        onClick = onStop,
                        modifier = Modifier.fillMaxWidth(),
                        colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFE53935))
                    ) {
                        Icon(Icons.Default.Stop, contentDescription = null)
                        Spacer(Modifier.width(6.dp))
                        Text("Training stoppen", fontWeight = FontWeight.Bold)
                    }
                }
            }
        } else {
            // Modus-Auswahl (5 Modi)
            Text("Trainingsmodus wählen", fontWeight = FontWeight.Bold, fontSize = 16.sp)
            TrainingMode.entries.forEach { mode ->
                val selected = config.mode == mode
                Card(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onConfigChange(config.copy(mode = mode)) },
                    colors = CardDefaults.cardColors(
                        containerColor = if (selected) Color(0xFF1A2A3D) else CardBg
                    ),
                    border = if (selected) BorderStroke(1.5.dp, AccentCyan) else null,
                    shape = RoundedCornerShape(14.dp)
                ) {
                    Column(modifier = Modifier.padding(14.dp)) {
                        Text(mode.title, fontWeight = FontWeight.Bold, color = if (selected) AccentCyan else Color.White)
                        Text(mode.subtitle, fontSize = 12.sp, color = Color(0xFF9AA7BD))
                    }
                }
            }

            // Parameter-Einstellungen
            Card(
                colors = CardDefaults.cardColors(containerColor = CardBg),
                shape = RoundedCornerShape(14.dp)
            ) {
                Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Aktive Pods: ${config.activePodCount} (max. 8)", fontWeight = FontWeight.Medium)
                    Slider(
                        value = config.activePodCount.toFloat(),
                        onValueChange = { onConfigChange(config.copy(activePodCount = it.toInt())) },
                        valueRange = config.mode.minPods.toFloat()..8f,
                        steps = (8 - config.mode.minPods - 1).coerceAtLeast(0)
                    )

                    if (config.mode != TrainingMode.SIMON_SEQUENCE) {
                        Text("Trainingsdauer: ${config.durationSec} Sekunden", fontWeight = FontWeight.Medium)
                        Slider(
                            value = config.durationSec.toFloat(),
                            onValueChange = { onConfigChange(config.copy(durationSec = (it.toInt() / 5) * 5)) },
                            valueRange = 15f..120f
                        )
                    }

                    Text("Pod-Timeout: ${config.podTimeoutMs} ms", fontWeight = FontWeight.Medium)
                    Slider(
                        value = config.podTimeoutMs.toFloat(),
                        onValueChange = { onConfigChange(config.copy(podTimeoutMs = (it.toLong() / 100L) * 100L)) },
                        valueRange = 800f..5000f
                    )

                    // Zielfarbe
                    Text("Zielfarbe: ${config.targetColor.displayName}", fontWeight = FontWeight.Medium)
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        listOf(PodColor.CYAN, PodColor.GREEN, PodColor.RED, PodColor.BLUE, PodColor.ORANGE, PodColor.MAGENTA).forEach { col ->
                            Box(
                                modifier = Modifier
                                    .size(34.dp)
                                    .clip(CircleShape)
                                    .background(col.composeColor)
                                    .border(
                                        width = if (config.targetColor == col) 3.dp else 1.dp,
                                        color = if (config.targetColor == col) Color.White else Color.Transparent,
                                        shape = CircleShape
                                    )
                                    .clickable { onConfigChange(config.copy(targetColor = col)) }
                            )
                        }
                    }
                }
            }

            Button(
                onClick = onStart,
                modifier = Modifier.fillMaxWidth().height(54.dp),
                colors = ButtonDefaults.buttonColors(containerColor = AccentLime, contentColor = Color.Black),
                shape = RoundedCornerShape(14.dp)
            ) {
                Icon(Icons.Default.PlayArrow, contentDescription = null)
                Spacer(Modifier.width(6.dp))
                Text("TRAINING STARTEN", fontWeight = FontWeight.Black, fontSize = 16.sp)
            }
        }
    }
}

@Composable
private fun PodGrid8(
    pods: List<PodState>,
    onPodClick: (PodState) -> Unit
) {
    val rows = pods.chunked(4)
    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        rows.forEach { rowPods ->
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                rowPods.forEach { pod ->
                    val glowColor = pod.activeColor?.composeColor
                    val borderColor = when {
                        glowColor != null -> glowColor
                        pod.online -> Color(0xFF2B3A52)
                        else -> Color(0xFF1D2330)
                    }
                    val fillColor = when {
                        glowColor != null -> glowColor.copy(alpha = 0.35f)
                        pod.online -> Color(0xFF162031)
                        else -> Color(0xFF11151E)
                    }

                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .aspectRatio(1f)
                            .clip(CircleShape)
                            .background(fillColor)
                            .border(width = if (glowColor != null) 4.dp else 2.dp, color = borderColor, shape = CircleShape)
                            .clickable { onPodClick(pod) },
                        contentAlignment = Alignment.Center
                    ) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            Text(
                                text = if (pod.id == 1) "M1" else "#${pod.id}",
                                fontWeight = FontWeight.Black,
                                fontSize = 17.sp,
                                color = if (glowColor != null || pod.online) Color.White else Color(0xFF5A6475)
                            )
                            Text(
                                text = if (pod.online) "${pod.batteryPct}%" else "offline",
                                fontSize = 10.sp,
                                color = if (pod.online) AccentLime else Color(0xFF5A6475)
                            )
                        }
                    }
                }
                // Leere Platzhalter falls < 4 in letzter Reihe
                repeat(4 - rowPods.size) {
                    Spacer(modifier = Modifier.weight(1f))
                }
            }
        }
    }
}

@Composable
private fun StatChip(label: String, value: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(value, fontWeight = FontWeight.Black, fontSize = 22.sp, color = Color.White)
        Text(label, fontSize = 12.sp, color = Color(0xFF9AA7BD))
    }
}

@Composable
private fun HistoryScreen(history: List<SessionResult>) {
    if (history.isEmpty()) {
        Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            Text(
                "Noch keine Trainings-Ergebnisse.\nStarte ein Training im Reiter „Training“!",
                textAlign = TextAlign.Center,
                color = Color(0xFF8A94A6)
            )
        }
        return
    }

    val fmt = remember { SimpleDateFormat("dd.MM. HH:mm", Locale.GERMANY) }
    LazyColumn(
        modifier = Modifier.fillMaxSize().padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        items(history) { item ->
            Card(
                colors = CardDefaults.cardColors(containerColor = CardBg),
                shape = RoundedCornerShape(14.dp)
            ) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text(item.mode.title, fontWeight = FontWeight.Bold, color = AccentCyan)
                        Text(fmt.format(Date(item.timestampMs)), fontSize = 12.sp, color = Color(0xFF8A94A6))
                    }
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text("Treffer: ${item.totalHits}", fontWeight = FontWeight.SemiBold)
                        Text("Quote: ${item.accuracyPct}%")
                        Text("Ø ${item.avgReactionMs} ms", color = AccentLime, fontWeight = FontWeight.Bold)
                    }
                    Text(
                        "Bestzeit: ${item.bestReactionMs} ms  •  Verpasst: ${item.misses}  •  Fehler: ${item.wrongHits}",
                        fontSize = 12.sp,
                        color = Color(0xFF9AA7BD)
                    )
                    if (item.mode == TrainingMode.VERSUS_2P) {
                        Text(
                            "Duell: Blau ${item.teamBlueHits} : ${item.teamRedHits} Rot",
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Bold,
                            color = Color.White
                        )
                    }
                    if (item.mode == TrainingMode.SIMON_SEQUENCE) {
                        Text(
                            "Längste gemerkte Sequenz: ${item.maxSequenceLength}",
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Bold,
                            color = PodColor.MAGENTA.composeColor
                        )
                    }
                }
            }
        }
    }
}
