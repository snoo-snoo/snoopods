package com.blazepods.diy.game

import com.blazepods.diy.ble.BlePodManager
import com.blazepods.diy.model.*
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.*
import kotlin.random.Random

data class LiveTrainingUiState(
    val isRunning: Boolean = false,
    val countdownText: String? = null,
    val statusBanner: String = "Bereit für das Training",
    val remainingSec: Int = 0,
    val hits: Int = 0,
    val misses: Int = 0,
    val wrongHits: Int = 0,
    val lastReactionMs: Long? = null,
    val avgReactionMs: Int = 0,
    val teamBlueHits: Int = 0,
    val teamRedHits: Int = 0,
    val simonLevel: Int = 0
)

class TrainingEngine(private val bleManager: BlePodManager) {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private var sessionJob: Job? = null

    private val _liveState = MutableStateFlow(LiveTrainingUiState())
    val liveState: StateFlow<LiveTrainingUiState> = _liveState.asStateFlow()

    private val _history = MutableStateFlow<List<SessionResult>>(emptyList())
    val history: StateFlow<List<SessionResult>> = _history.asStateFlow()

    fun startSession(config: TrainingConfig) {
        stopSession()

        val onlineIds = bleManager.pods.value
            .filter { it.online }
            .map { it.id }
            .take(config.activePodCount)

        val podIds = if (onlineIds.size >= config.mode.minPods) {
            onlineIds
        } else {
            (1..config.activePodCount.coerceAtLeast(config.mode.minPods)).toList()
        }

        sessionJob = scope.launch {
            bleManager.turnOffAllPods()
            val reactions = mutableListOf<Long>()
            var hits = 0
            var misses = 0
            var wrongHits = 0
            var teamBlue = 0
            var teamRed = 0
            var maxSimon = 0

            // 3-2-1 Countdown auf allen aktiven Pods
            for (c in listOf("3", "2", "1")) {
                _liveState.value = LiveTrainingUiState(
                    isRunning = true,
                    countdownText = c,
                    statusBanner = "Mach dich bereit...",
                    remainingSec = config.durationSec
                )
                bleManager.lightPod(0, PodColor.ORANGE, LightMode.INDICATOR_ONLY, 300L)
                delay(750)
            }
            _liveState.value = LiveTrainingUiState(
                isRunning = true,
                countdownText = "LOS!",
                statusBanner = config.mode.title,
                remainingSec = config.durationSec
            )
            bleManager.lightPod(0, PodColor.GREEN, LightMode.INDICATOR_ONLY, 280L)
            delay(400)
            _liveState.update { it.copy(countdownText = null) }

            val endAtMs = System.currentTimeMillis() + config.durationSec * 1000L

            // Hintergrund-Timer für verbleibende Zeit (nicht bei Simon Says)
            val timerJob = launch {
                while (isActive) {
                    val left = ((endAtMs - System.currentTimeMillis()) / 1000L).toInt().coerceAtLeast(0)
                    _liveState.update { it.copy(remainingSec = left) }
                    if (config.mode != TrainingMode.SIMON_SEQUENCE && left <= 0) break
                    delay(200)
                }
            }

            fun recordHit(reactionMs: Long) {
                hits++
                reactions.add(reactionMs)
                val avg = reactions.average().toInt()
                _liveState.update {
                    it.copy(
                        hits = hits,
                        lastReactionMs = reactionMs,
                        avgReactionMs = avg,
                        teamBlueHits = teamBlue,
                        teamRedHits = teamRed
                    )
                }
            }

            try {
                when (config.mode) {
                    TrainingMode.RANDOM_REACTION -> {
                        var lastPod = -1
                        while (System.currentTimeMillis() < endAtMs && isActive) {
                            val nextPod = podIds.filter { it != lastPod }.random()
                            lastPod = nextPod
                            bleManager.lightPod(nextPod, config.targetColor, LightMode.ARMED_SOLID, config.podTimeoutMs)

                            val event = withTimeoutOrNull(config.podTimeoutMs + 300L) {
                                bleManager.events.first {
                                    (it is PodEvent.Hit && it.podId == nextPod) ||
                                        (it is PodEvent.Timeout && it.podId == nextPod)
                                }
                            }
                            when (event) {
                                is PodEvent.Hit -> recordHit(event.reactionMs)
                                else -> {
                                    misses++
                                    _liveState.update { it.copy(misses = misses) }
                                }
                            }
                            bleManager.turnOffAllPods()
                            delay(config.delayBetweenMs)
                        }
                    }

                    TrainingMode.HOME_BASE -> {
                        val homePod = podIds.first()
                        val outerPods = podIds.drop(1)
                        var expectHome = true
                        while (System.currentTimeMillis() < endAtMs && isActive) {
                            val activePod = if (expectHome) homePod else outerPods.random()
                            val color = if (expectHome) PodColor.ORANGE else config.targetColor
                            _liveState.update {
                                it.copy(statusBanner = if (expectHome) "Zurück zur Home Base (Pod #$homePod)!" else "Außen-Pod #$activePod!")
                            }
                            bleManager.lightPod(activePod, color, LightMode.ARMED_SOLID, config.podTimeoutMs)

                            val event = withTimeoutOrNull(config.podTimeoutMs + 300L) {
                                bleManager.events.first {
                                    (it is PodEvent.Hit && it.podId == activePod) ||
                                        (it is PodEvent.Timeout && it.podId == activePod)
                                }
                            }
                            when (event) {
                                is PodEvent.Hit -> recordHit(event.reactionMs)
                                else -> {
                                    misses++
                                    _liveState.update { it.copy(misses = misses) }
                                }
                            }
                            expectHome = !expectHome
                            bleManager.turnOffAllPods()
                            delay(config.delayBetweenMs)
                        }
                    }

                    TrainingMode.COLOR_CHOICE -> {
                        val decoyColors = PodColor.entries.filter { it != config.targetColor && it != PodColor.WHITE }
                        while (System.currentTimeMillis() < endAtMs && isActive) {
                            val chosen = podIds.shuffled().take(minOf(3, podIds.size))
                            val correctPod = chosen.first()
                            val decoyPods = chosen.drop(1)

                            _liveState.update {
                                it.copy(statusBanner = "Nur ${config.targetColor.displayName.uppercase()} schlagen!")
                            }
                            bleManager.lightPod(correctPod, config.targetColor, LightMode.ARMED_SOLID, config.podTimeoutMs)
                            decoyPods.forEach { dPod ->
                                bleManager.lightPod(dPod, decoyColors.random(), LightMode.DECOY_ARMED, config.podTimeoutMs)
                            }

                            val event = withTimeoutOrNull(config.podTimeoutMs + 300L) {
                                bleManager.events.first { evt ->
                                    (evt is PodEvent.Hit && evt.podId in chosen) ||
                                        (evt is PodEvent.Timeout && evt.podId == correctPod)
                                }
                            }
                            when {
                                event is PodEvent.Hit && event.podId == correctPod -> recordHit(event.reactionMs)
                                event is PodEvent.Hit && event.podId in decoyPods -> {
                                    wrongHits++
                                    _liveState.update {
                                        it.copy(wrongHits = wrongHits, statusBanner = "Falsche Farbe erwischt!")
                                    }
                                }
                                else -> {
                                    misses++
                                    _liveState.update { it.copy(misses = misses) }
                                }
                            }
                            bleManager.turnOffAllPods()
                            delay(config.delayBetweenMs)
                        }
                    }

                    TrainingMode.VERSUS_2P -> {
                        // Gleichzeitig leuchtet immer 1 blauer Pod (Spieler 1) & 1 roter Pod (Spieler 2)
                        var bluePod = podIds.random()
                        var redPod = podIds.filter { it != bluePod }.random()

                        _liveState.update { it.copy(statusBanner = "Team Blau vs. Team Rot!") }
                        bleManager.lightPod(bluePod, PodColor.BLUE, LightMode.ARMED_SOLID, 0L)
                        bleManager.lightPod(redPod, PodColor.RED, LightMode.ARMED_SOLID, 0L)

                        val collector = launch {
                            bleManager.events.collect { evt ->
                                if (evt is PodEvent.Hit) {
                                    when (evt.podId) {
                                        bluePod -> {
                                            teamBlue++
                                            recordHit(evt.reactionMs)
                                            bluePod = podIds.filter { it != redPod && it != bluePod }.random()
                                            bleManager.lightPod(bluePod, PodColor.BLUE, LightMode.ARMED_SOLID, 0L)
                                        }
                                        redPod -> {
                                            teamRed++
                                            recordHit(evt.reactionMs)
                                            redPod = podIds.filter { it != bluePod && it != redPod }.random()
                                            bleManager.lightPod(redPod, PodColor.RED, LightMode.ARMED_SOLID, 0L)
                                        }
                                    }
                                }
                            }
                        }
                        while (System.currentTimeMillis() < endAtMs && isActive) {
                            delay(100)
                        }
                        collector.cancel()
                    }

                    TrainingMode.SIMON_SEQUENCE -> {
                        val sequence = mutableListOf<Int>()
                        var alive = true
                        while (alive && isActive) {
                            sequence.add(podIds.random())
                            val level = sequence.size
                            _liveState.update {
                                it.copy(simonLevel = level, statusBanner = "Level $level: Reihenfolge merken!")
                            }
                            delay(500)
                            // Sequenz auf den Pods abspielen
                            for (p in sequence) {
                                bleManager.lightPod(p, PodColor.MAGENTA, LightMode.INDICATOR_ONLY, 480L)
                                delay(640)
                            }
                            // Alle Pods scharfschalten für Benutzereingabe
                            _liveState.update { it.copy(statusBanner = "Level $level: Jetzt nachschlagen!") }
                            podIds.forEach { p ->
                                bleManager.lightPod(p, PodColor.CYAN, LightMode.ARMED_SOLID, 5000L)
                            }

                            for (expectedPod in sequence) {
                                val evt = withTimeoutOrNull(5200L) {
                                    bleManager.events.first { it is PodEvent.Hit }
                                }
                                if (evt is PodEvent.Hit && evt.podId == expectedPod) {
                                    recordHit(evt.reactionMs)
                                    // Pod nach Treffer kurz wieder scharf machen falls er mehrfach in Sequenz vorkommt
                                    delay(160)
                                    bleManager.lightPod(expectedPod, PodColor.CYAN, LightMode.ARMED_SOLID, 5000L)
                                } else {
                                    wrongHits++
                                    alive = false
                                    _liveState.update {
                                        it.copy(wrongHits = wrongHits, statusBanner = "Falscher Pod! Ende bei Level $level")
                                    }
                                    bleManager.turnOffAllPods()
                                    bleManager.lightPod(0, PodColor.RED, LightMode.INDICATOR_ONLY, 600L)
                                    delay(700)
                                    break
                                }
                            }
                            if (alive) {
                                maxSimon = level
                                bleManager.turnOffAllPods()
                                bleManager.lightPod(0, PodColor.GREEN, LightMode.INDICATOR_ONLY, 350L)
                                delay(600)
                            }
                        }
                    }
                }
            } finally {
                timerJob.cancel()
                bleManager.turnOffAllPods()

                val result = SessionResult(
                    mode = config.mode,
                    totalHits = hits,
                    misses = misses,
                    wrongHits = wrongHits,
                    avgReactionMs = if (reactions.isNotEmpty()) reactions.average().toInt() else 0,
                    bestReactionMs = reactions.minOrNull()?.toInt() ?: 0,
                    worstReactionMs = reactions.maxOrNull()?.toInt() ?: 0,
                    teamBlueHits = teamBlue,
                    teamRedHits = teamRed,
                    maxSequenceLength = maxSimon
                )
                if (hits > 0 || misses > 0 || wrongHits > 0) {
                    _history.update { listOf(result) + it.take(29) }
                }
                _liveState.update {
                    it.copy(
                        isRunning = false,
                        countdownText = null,
                        statusBanner = "Training beendet! Treffer: $hits"
                    )
                }
            }
        }
    }

    fun stopSession() {
        sessionJob?.cancel()
        sessionJob = null
        bleManager.turnOffAllPods()
        _liveState.update {
            it.copy(isRunning = false, countdownText = null, statusBanner = "Training gestoppt")
        }
    }
}
