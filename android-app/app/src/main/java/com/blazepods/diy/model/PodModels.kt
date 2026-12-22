package com.blazepods.diy.model

import androidx.compose.ui.graphics.Color

enum class PodColor(
    val displayName: String,
    val r: Int,
    val g: Int,
    val b: Int,
    val composeColor: Color
) {
    CYAN("Cyan", 0, 220, 255, Color(0xFF00DCFF)),
    GREEN("Grün", 0, 255, 90, Color(0xFF00FF5A)),
    RED("Rot", 255, 30, 50, Color(0xFFFF1E32)),
    BLUE("Blau", 30, 100, 255, Color(0xFF1E64FF)),
    ORANGE("Orange", 255, 140, 0, Color(0xFFFF8C00)),
    MAGENTA("Magenta", 230, 0, 255, Color(0xFFE600FF)),
    WHITE("Weiß", 255, 255, 255, Color(0xFFFFFFFF))
}

enum class LightMode(val code: Int) {
    ARMED_SOLID(0),
    IDENTIFY_BLINK(1),
    DECOY_ARMED(2),
    INDICATOR_ONLY(3)
}

enum class TrainingMode(
    val title: String,
    val subtitle: String,
    val minPods: Int
) {
    RANDOM_REACTION(
        title = "Zufalls-Reaktion",
        subtitle = "Zufälliger Pod leuchtet auf – so schnell wie möglich abschlagen!",
        minPods = 2
    ),
    HOME_BASE(
        title = "Home Base",
        subtitle = "Pod #1 ist die Basis: immer im Wechsel zwischen Basis & Außen-Pods.",
        minPods = 3
    ),
    COLOR_CHOICE(
        title = "Farbwahl (Go / No-Go)",
        subtitle = "Mehrere Pods leuchten – nur die Zielfarbe schlagen, Ablenkfarben ignorieren!",
        minPods = 3
    ),
    VERSUS_2P(
        title = "2-Spieler Duell",
        subtitle = "Team Blau vs. Team Rot kämpfen gleichzeitig auf bis zu 8 Pods!",
        minPods = 4
    ),
    SIMON_SEQUENCE(
        title = "Sequenz / Merkspiel",
        subtitle = "Lichtreihenfolge merken und in exakter Reihenfolge nachschlagen.",
        minPods = 3
    )
}

data class PodState(
    val id: Int,
    val online: Boolean = false,
    val batteryPct: Int = 0,
    val voltageMv: Int = 0,
    val activeColor: PodColor? = null,
    val armed: Boolean = false,
    val lastReactionMs: Long? = null
)

data class TrainingConfig(
    val mode: TrainingMode = TrainingMode.RANDOM_REACTION,
    val activePodCount: Int = 8,
    val durationSec: Int = 30,
    val podTimeoutMs: Long = 2500L,
    val delayBetweenMs: Long = 350L,
    val targetColor: PodColor = PodColor.GREEN
)

data class SessionResult(
    val timestampMs: Long = System.currentTimeMillis(),
    val mode: TrainingMode,
    val totalHits: Int,
    val misses: Int,
    val wrongHits: Int,
    val avgReactionMs: Int,
    val bestReactionMs: Int,
    val worstReactionMs: Int,
    val teamBlueHits: Int = 0,
    val teamRedHits: Int = 0,
    val maxSequenceLength: Int = 0
) {
    val accuracyPct: Int
        get() {
            val attempts = totalHits + misses + wrongHits
            return if (attempts <= 0) 100 else ((totalHits * 100) / attempts)
        }
}

sealed class PodEvent {
    data class Hit(val podId: Int, val reactionMs: Long, val force: Int) : PodEvent()
    data class Timeout(val podId: Int) : PodEvent()
}
