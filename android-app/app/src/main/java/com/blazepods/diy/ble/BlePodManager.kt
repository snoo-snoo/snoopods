package com.blazepods.diy.ble

import android.annotation.SuppressLint
import android.bluetooth.*
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.os.Build
import android.os.ParcelUuid
import com.blazepods.diy.model.LightMode
import com.blazepods.diy.model.PodColor
import com.blazepods.diy.model.PodEvent
import com.blazepods.diy.model.PodState
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.*
import java.util.UUID
import java.util.concurrent.ConcurrentLinkedQueue

enum class ConnectionState(val label: String) {
    DISCONNECTED("Getrennt"),
    SCANNING("Suche SnooPod-Master..."),
    CONNECTING("Verbinde..."),
    CONNECTED("Verbunden (BLE + ESP-NOW)"),
    SIMULATION("8-Pod Demo-Modus aktiv")
}

@SuppressLint("MissingPermission")
class BlePodManager(private val context: Context) {

    companion object {
        const val DEVICE_NAME = "SnooPod-Master"
        val SERVICE_UUID: UUID = UUID.fromString("6E400001-B5A3-F393-E0A9-E50E24DCCA9E")
        val CHAR_RX_UUID: UUID = UUID.fromString("6E400002-B5A3-F393-E0A9-E50E24DCCA9E")
        val CHAR_TX_UUID: UUID = UUID.fromString("6E400003-B5A3-F393-E0A9-E50E24DCCA9E")
        val CCCD_UUID: UUID    = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")
    }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    private val bluetoothManager =
        context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
    private val bluetoothAdapter: BluetoothAdapter?
        get() = bluetoothManager?.adapter

    private var gatt: BluetoothGatt? = null
    private var rxChar: BluetoothGattCharacteristic? = null
    private var isWriting = false
    private val writeQueue = ConcurrentLinkedQueue<String>()
    private val rxLineBuffer = StringBuilder()

    // Simulations-Zustand für 8 virtuelle Pods (funktioniert ohne Hardware!)
    private val simLitAtMs = mutableMapOf<Int, Long>()
    private val simTimeoutJobs = mutableMapOf<Int, Job>()

    private val _connectionState = MutableStateFlow(ConnectionState.DISCONNECTED)
    val connectionState: StateFlow<ConnectionState> = _connectionState.asStateFlow()

    private val _pods = MutableStateFlow((1..8).map { PodState(id = it) })
    val pods: StateFlow<List<PodState>> = _pods.asStateFlow()

    private val _events = MutableSharedFlow<PodEvent>(extraBufferCapacity = 32)
    val events: SharedFlow<PodEvent> = _events.asSharedFlow()

    private val _sensitivity = MutableStateFlow(6)
    val sensitivity: StateFlow<Int> = _sensitivity.asStateFlow()

    private val _brightness = MutableStateFlow(140)
    val brightness: StateFlow<Int> = _brightness.asStateFlow()

    val isSimulation: Boolean
        get() = _connectionState.value == ConnectionState.SIMULATION

    // =========================================================================
    // Demo-Simulator (alle 8 Pods virtuell am Bildschirm testen)
    // =========================================================================

    fun enableSimulationMode() {
        disconnectBleOnly()
        _connectionState.value = ConnectionState.SIMULATION
        _pods.value = (1..8).map { id ->
            PodState(
                id = id,
                online = true,
                batteryPct = 95 - (id * 3),
                voltageMv = 4120 - (id * 18)
            )
        }
    }

    fun simulatePodTap(podId: Int) {
        if (!isSimulation) return
        val pod = _pods.value.firstOrNull { it.id == podId } ?: return
        if (!pod.armed) return

        val litAt = simLitAtMs.remove(podId) ?: System.currentTimeMillis()
        val reactionMs = (System.currentTimeMillis() - litAt).coerceAtLeast(15L)
        simTimeoutJobs.remove(podId)?.cancel()

        updatePod(podId) {
            it.copy(activeColor = null, armed = false, lastReactionMs = reactionMs)
        }
        scope.launch {
            _events.emit(PodEvent.Hit(podId = podId, reactionMs = reactionMs, force = 85))
        }
    }

    // =========================================================================
    // BLE Scan & Verbindung zum Master-Pod (#1)
    // =========================================================================

    private val scanCallback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            val device = result.device ?: return
            val name = device.name ?: result.scanRecord?.deviceName ?: ""
            if (name.equals(DEVICE_NAME, ignoreCase = true) ||
                result.scanRecord?.serviceUuids?.any { it.uuid == SERVICE_UUID } == true
            ) {
                stopScan()
                connectToDevice(device)
            }
        }
    }

    fun startScanAndConnect() {
        val adapter = bluetoothAdapter
        if (adapter == null || !adapter.isEnabled) {
            _connectionState.value = ConnectionState.DISCONNECTED
            return
        }
        disconnect()
        _connectionState.value = ConnectionState.SCANNING

        val filter = ScanFilter.Builder()
            .setServiceUuid(ParcelUuid(SERVICE_UUID))
            .build()
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()

        adapter.bluetoothLeScanner?.startScan(listOf(filter), settings, scanCallback)

        // Timeout nach 12 Sekunden
        scope.launch {
            delay(12_000)
            if (_connectionState.value == ConnectionState.SCANNING) {
                stopScan()
                _connectionState.value = ConnectionState.DISCONNECTED
            }
        }
    }

    private fun stopScan() {
        bluetoothAdapter?.bluetoothLeScanner?.stopScan(scanCallback)
    }

    private fun connectToDevice(device: BluetoothDevice) {
        _connectionState.value = ConnectionState.CONNECTING
        gatt = device.connectGatt(context, false, gattCallback, BluetoothDevice.TRANSPORT_LE)
    }

    private fun disconnectBleOnly() {
        stopScan()
        writeQueue.clear()
        isWriting = false
        gatt?.disconnect()
        gatt?.close()
        gatt = null
        rxChar = null
    }

    fun disconnect() {
        simTimeoutJobs.values.forEach { it.cancel() }
        simTimeoutJobs.clear()
        simLitAtMs.clear()
        disconnectBleOnly()
        _connectionState.value = ConnectionState.DISCONNECTED
        _pods.value = (1..8).map { PodState(id = it) }
    }

    private val gattCallback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
            if (newState == BluetoothProfile.STATE_CONNECTED) {
                gatt.discoverServices()
            } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                disconnect()
            }
        }

        override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
            if (status != BluetoothGatt.GATT_SUCCESS) return
            val service = gatt.getService(SERVICE_UUID) ?: return
            rxChar = service.getCharacteristic(CHAR_RX_UUID)
            val txChar = service.getCharacteristic(CHAR_TX_UUID) ?: return

            gatt.setCharacteristicNotification(txChar, true)
            val descriptor = txChar.getDescriptor(CCCD_UUID)
            if (descriptor != null) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    gatt.writeDescriptor(descriptor, BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE)
                } else {
                    @Suppress("DEPRECATION")
                    descriptor.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                    @Suppress("DEPRECATION")
                    gatt.writeDescriptor(descriptor)
                }
            }
            _connectionState.value = ConnectionState.CONNECTED
            pingPods()
        }

        override fun onCharacteristicWrite(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic,
            status: Int
        ) {
            isWriting = false
            drainWriteQueue()
        }

        override fun onCharacteristicChanged(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic,
            value: ByteArray
        ) {
            handleIncomingBytes(value)
        }

        @Deprecated("Legacy Android < 13 callback")
        override fun onCharacteristicChanged(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic
        ) {
            @Suppress("DEPRECATION")
            val data = characteristic.value ?: return
            handleIncomingBytes(data)
        }
    }

    // =========================================================================
    // Befehle an Master-Pod (#1) senden (oder lokal simulieren)
    // =========================================================================

    fun lightPod(
        podId: Int,
        color: PodColor,
        mode: LightMode = LightMode.ARMED_SOLID,
        timeoutMs: Long = 0L
    ) {
        val armed = mode == LightMode.ARMED_SOLID || mode == LightMode.DECOY_ARMED
        val targetIds = if (podId == 0) (1..8).toList() else listOf(podId)

        if (isSimulation) {
            targetIds.forEach { id ->
                simTimeoutJobs.remove(id)?.cancel()
                if (mode == LightMode.IDENTIFY_BLINK) {
                    scope.launch {
                        repeat(3) {
                            updatePod(id) { it.copy(activeColor = color, armed = false) }
                            delay(140)
                            updatePod(id) { it.copy(activeColor = null, armed = false) }
                            delay(110)
                        }
                    }
                } else {
                    updatePod(id) { it.copy(activeColor = color, armed = armed) }
                    if (armed) simLitAtMs[id] = System.currentTimeMillis()
                    if (timeoutMs > 0) {
                        simTimeoutJobs[id] = scope.launch {
                            delay(timeoutMs)
                            simLitAtMs.remove(id)
                            updatePod(id) { it.copy(activeColor = null, armed = false) }
                            if (armed) {
                                _events.emit(PodEvent.Timeout(id))
                            }
                        }
                    }
                }
            }
            return
        }

        if (mode != LightMode.IDENTIFY_BLINK) {
            targetIds.forEach { id ->
                updatePod(id) { it.copy(activeColor = color, armed = armed) }
            }
        }
        enqueueBleLine("L,$podId,${color.r},${color.g},${color.b},${mode.code},$timeoutMs\n")
    }

    fun turnOffPod(podId: Int) {
        val targetIds = if (podId == 0) (1..8).toList() else listOf(podId)
        targetIds.forEach { id ->
            simTimeoutJobs.remove(id)?.cancel()
            simLitAtMs.remove(id)
            updatePod(id) { it.copy(activeColor = null, armed = false) }
        }
        if (!isSimulation) {
            enqueueBleLine("O,$podId\n")
        }
    }

    fun turnOffAllPods() = turnOffPod(0)

    fun identifyPod(podId: Int) {
        lightPod(podId, PodColor.CYAN, LightMode.IDENTIFY_BLINK, 0L)
    }

    fun setSensitivity(level: Int) {
        val clamped = level.coerceIn(1, 10)
        _sensitivity.value = clamped
        if (!isSimulation) {
            enqueueBleLine("S,$clamped\n")
        }
    }

    fun setBrightness(value: Int) {
        val clamped = value.coerceIn(10, 255)
        _brightness.value = clamped
        if (!isSimulation) {
            enqueueBleLine("B,$clamped\n")
        }
    }

    fun pingPods() {
        if (!isSimulation) {
            enqueueBleLine("P\n")
        }
    }

    private fun enqueueBleLine(line: String) {
        writeQueue.add(line)
        drainWriteQueue()
    }

    private fun drainWriteQueue() {
        if (isWriting) return
        val g = gatt ?: return
        val ch = rxChar ?: return
        val next = writeQueue.poll() ?: return

        isWriting = true
        val bytes = next.toByteArray(Charsets.UTF_8)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            g.writeCharacteristic(ch, bytes, BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE)
            // Bei WRITE_TYPE_NO_RESPONSE sofort weiterschreiben nach kurzem Pacing
            scope.launch {
                delay(12)
                isWriting = false
                drainWriteQueue()
            }
        } else {
            @Suppress("DEPRECATION")
            ch.writeType = BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
            @Suppress("DEPRECATION")
            ch.value = bytes
            @Suppress("DEPRECATION")
            g.writeCharacteristic(ch)
        }
    }

    // =========================================================================
    // Eingehende BLE-Nachrichten vom Master-Pod parsen (H, T, ST)
    // =========================================================================

    private fun handleIncomingBytes(bytes: ByteArray) {
        val chunk = String(bytes, Charsets.UTF_8)
        synchronized(rxLineBuffer) {
            rxLineBuffer.append(chunk)
            while (true) {
                val nl = rxLineBuffer.indexOf("\n")
                if (nl < 0) break
                val line = rxLineBuffer.substring(0, nl).trim()
                rxLineBuffer.delete(0, nl + 1)
                if (line.isNotEmpty()) parseIncomingLine(line)
            }
        }
    }

    private fun parseIncomingLine(line: String) {
        val parts = line.split(",")
        if (parts.isEmpty()) return

        when (parts[0]) {
            "H" -> {
                // H,<podId>,<reactionMs>,<force>
                val podId = parts.getOrNull(1)?.toIntOrNull() ?: return
                val reactionMs = parts.getOrNull(2)?.toLongOrNull() ?: 0L
                val force = parts.getOrNull(3)?.toIntOrNull() ?: 100
                updatePod(podId) {
                    it.copy(activeColor = null, armed = false, lastReactionMs = reactionMs)
                }
                scope.launch { _events.emit(PodEvent.Hit(podId, reactionMs, force)) }
            }
            "T" -> {
                // T,<podId>
                val podId = parts.getOrNull(1)?.toIntOrNull() ?: return
                updatePod(podId) { it.copy(activeColor = null, armed = false) }
                scope.launch { _events.emit(PodEvent.Timeout(podId)) }
            }
            "ST" -> {
                // ST,<podId>,<online:0|1>,<batteryPct>,<voltageMv>
                val podId = parts.getOrNull(1)?.toIntOrNull() ?: return
                val online = (parts.getOrNull(2)?.toIntOrNull() ?: 0) == 1
                val batt = parts.getOrNull(3)?.toIntOrNull() ?: 0
                val mv = parts.getOrNull(4)?.toIntOrNull() ?: 0
                updatePod(podId) {
                    it.copy(online = online, batteryPct = batt, voltageMv = mv)
                }
            }
        }
    }

    private fun updatePod(podId: Int, transform: (PodState) -> PodState) {
        _pods.update { list ->
            list.map { if (it.id == podId) transform(it) else it }
        }
    }
}
