package com.blazepods.diy

import android.Manifest
import android.os.Build
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import com.blazepods.diy.ble.BlePodManager
import com.blazepods.diy.game.TrainingEngine
import com.blazepods.diy.ui.BlazePodApp

class MainActivity : ComponentActivity() {

    private lateinit var bleManager: BlePodManager
    private lateinit var trainingEngine: TrainingEngine

    private val blePermissionLauncher = registerForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { results ->
        if (results.values.all { it }) {
            bleManager.startScanAndConnect()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        bleManager = BlePodManager(applicationContext)
        trainingEngine = TrainingEngine(bleManager)

        setContent {
            BlazePodApp(
                bleManager = bleManager,
                engine = trainingEngine,
                onRequestBlePermissionsAndScan = { requestBlePermissionsAndScan() }
            )
        }
    }

    private fun requestBlePermissionsAndScan() {
        val requiredPermissions = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_CONNECT
            )
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        blePermissionLauncher.launch(requiredPermissions)
    }

    override fun onDestroy() {
        super.onDestroy()
        trainingEngine.stopSession()
        bleManager.disconnect()
    }
}
