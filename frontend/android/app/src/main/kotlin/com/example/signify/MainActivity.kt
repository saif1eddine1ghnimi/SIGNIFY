package com.example.signify

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Context
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.MappedByteBuffer
import java.nio.channels.FileChannel
import java.nio.ByteBuffer
import java.nio.ByteOrder

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.signify/tflite"
    private var tfliteInterpreter: Interpreter? = null
    private var labels: List<String> = listOf()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "loadModel" -> {
                    try {
                        loadTFLiteModel()
                        loadLabels()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("LOAD_ERROR", e.message, null)
                    }
                }
                "predict" -> {
                    try {
                        val landmarks = call.argument<List<Double>>("landmarks")
                        if (landmarks != null && landmarks.size == 63) {
                            val prediction = runInference(landmarks)
                            result.success(prediction)
                        } else {
                            result.error("INVALID_INPUT", "Expected 63 landmarks", null)
                        }
                    } catch (e: Exception) {
                        result.error("PREDICT_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun loadTFLiteModel() {
        val modelFile = loadModelFile("flutter_assets/assets/models/model.tflite")
        val options = Interpreter.Options()
        options.setNumThreads(4)
        tfliteInterpreter = Interpreter(modelFile, options)
    }

    private fun loadLabels() {
        val labelsText = context.assets.open("flutter_assets/assets/models/labels.txt")
            .bufferedReader().use { it.readText() }
        labels = labelsText.split("\n").filter { it.isNotEmpty() }
    }

    private fun loadModelFile(path: String): MappedByteBuffer {
        val fileDescriptor = context.assets.openFd(path)
        val inputStream = FileInputStream(fileDescriptor.fileDescriptor)
        val fileChannel = inputStream.channel
        val startOffset = fileDescriptor.startOffset
        val declaredLength = fileDescriptor.declaredLength
        return fileChannel.map(FileChannel.MapMode.READ_ONLY, startOffset, declaredLength)
    }

    private fun runInference(landmarks: List<Double>): Map<String, Any> {
        if (tfliteInterpreter == null) {
            throw Exception("Model not loaded")
        }

        // Préparer l'input
        val inputArray = Array(1) { FloatArray(63) }
        for (i in 0 until 63) {
            inputArray[0][i] = landmarks[i].toFloat()
        }

        // Préparer l'output
        val outputArray = Array(1) { FloatArray(labels.size) }

        // Exécuter l'inférence
        tfliteInterpreter!!.run(inputArray, outputArray)

        // Trouver la classe avec la plus haute probabilité
        val probabilities = outputArray[0]
        var maxProb = probabilities[0]
        var maxIndex = 0

        for (i in 1 until probabilities.size) {
            if (probabilities[i] > maxProb) {
                maxProb = probabilities[i]
                maxIndex = i
            }
        }

        return mapOf(
            "letter" to labels[maxIndex],
            "confidence" to maxProb.toDouble()
        )
    }

    override fun onDestroy() {
        super.onDestroy()
        tfliteInterpreter?.close()
    }
}