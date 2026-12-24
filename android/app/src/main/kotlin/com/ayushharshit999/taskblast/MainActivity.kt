package com.ayushharshit999.taskblast

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.ayushharshit999.taskblast/sound"
        private const val SAMPLE_RATE = 22050
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "playCelebration") {
                    val style = call.argument<String>("style") ?: "celebration_confetti"
                    playStyleSound(style)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun playStyleSound(style: String) {
        val notes: List<Pair<Double, Int>> = when (style) {
            "celebration_stars" -> listOf(
                659.25 to 90,  // E5
                830.61 to 90,  // G#5
                987.77 to 220, // B5
            )
            "celebration_fire" -> listOf(
                440.00 to 90,  // A4
                659.25 to 100, // E5
                880.00 to 220, // A5
            )
            "celebration_hearts" -> listOf(
                698.46 to 110, // F5
                880.00 to 220, // A5
            )
            "celebration_coins" -> listOf(
                987.77 to 85,  // B5
                1318.51 to 240 // E6
            )
            else -> listOf(
                523.25 to 100, // C5
                783.99 to 200, // G5
            )
        }

        val addHarmonic = style == "celebration_fire" || style == "celebration_stars"

        thread(start = true) {
            try {
                val pcm = synthesizeNotes(notes, addHarmonic)
                val bufferBytes = pcm.size * 2
                val track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_GAME)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(SAMPLE_RATE)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .setBufferSizeInBytes(bufferBytes)
                    .build()

                track.setVolume(1.0f)
                track.write(pcm, 0, pcm.size)
                track.play()
                val totalMs = notes.sumOf { it.second }.toLong()
                Thread.sleep(totalMs + 250L)
                track.stop()
                track.release()
            } catch (_: Throwable) {
                // Ignore audio playback errors on restricted/muted devices.
            }
        }
    }

    private fun synthesizeNotes(
        notes: List<Pair<Double, Int>>,
        addHarmonic: Boolean,
    ): ShortArray {
        val totalSamples = notes.sumOf { (SAMPLE_RATE * it.second) / 1000 }
        val out = ShortArray(totalSamples)
        var offset = 0

        for ((freq, durationMs) in notes) {
            val count = (SAMPLE_RATE * durationMs) / 1000
            val attack = (SAMPLE_RATE * 0.008).toInt().coerceAtLeast(1)
            for (i in 0 until count) {
                val t = i.toDouble() / SAMPLE_RATE
                val envAttack = if (i < attack) i.toDouble() / attack else 1.0
                val envDecay = exp(-4.5 * i / count)
                var wave = sin(2.0 * PI * freq * t)
                if (addHarmonic) {
                    wave = 0.75 * wave + 0.25 * sin(2.0 * PI * (freq * 1.5) * t)
                }
                val sample = (wave * envAttack * envDecay * 0.78 * Short.MAX_VALUE)
                    .toInt()
                    .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                out[offset + i] = sample.toShort()
            }
            offset += count
        }
        return out
    }
}
