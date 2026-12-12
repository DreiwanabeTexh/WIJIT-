package com.wijit.wijit.contextgate

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper

/**
 * Reads one gravity sample for the snapshot (spec 016), then stops listening, so the sensor is on
 * for a moment per check, not all the time. Facts only: Dart decides whether the user is lying down.
 * The reading is sent to Dart and never stored. No permission is needed.
 */
internal class GravityProbe(context: Context) {

    private val sensors = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager?
    private val sensor: Sensor? =
        sensors?.getDefaultSensor(Sensor.TYPE_GRAVITY) ?: sensors?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private val main = Handler(Looper.getMainLooper())

    /** Calls [done] exactly once, on the main thread: [x, y, z] in m/s², or null if there is none. */
    fun read(done: (List<Double>?) -> Unit) {
        val manager = sensors
        val s = sensor
        if (manager == null || s == null) return done(null)
        var finished = false
        lateinit var listener: SensorEventListener
        val timeout = Runnable {
            if (finished) return@Runnable
            finished = true
            manager.unregisterListener(listener)
            done(null)
        }
        listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                if (finished) return
                finished = true
                main.removeCallbacks(timeout)
                manager.unregisterListener(this)
                done(event.values.take(3).map { it.toDouble() })
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
        }
        val listening = runCatching {
            manager.registerListener(listener, s, SensorManager.SENSOR_DELAY_UI, main)
        }.getOrDefault(false)
        if (!listening) return done(null)
        main.postDelayed(timeout, TIMEOUT_MS)
    }

    private companion object {
        const val TIMEOUT_MS = 400L
    }
}
