import 'package:flutter/services.dart';

/// Service de modèle utilisant TFLite natif via Platform Channel
class ModelService {
  static const platform = MethodChannel('com.example.signify/tflite');
  static bool _isModelLoaded = false;

  /// Charger le modèle TFLite natif
  static Future<void> loadModel() async {
    try {
      print('🔮 Chargement du modèle TFLite natif...');
      
      final bool result = await platform.invokeMethod('loadModel');
      
      if (result) {
        _isModelLoaded = true;
        print('✅ Modèle TFLite chargé avec succès (natif)!');
      } else {
        print('❌ Échec du chargement du modèle');
        _isModelLoaded = false;
      }
      
    } on PlatformException catch (e) {
      print('❌ Erreur Platform Channel: ${e.message}');
      _isModelLoaded = false;
    } catch (e) {
      print('❌ Erreur chargement modèle: $e');
      _isModelLoaded = false;
    }
  }

  /// Prédire à partir des landmarks (63 valeurs)
  static Future<Map<String, dynamic>> predictFromLandmarks(List<double> landmarks) async {
    if (!_isModelLoaded) {
      print('⚠️ Modèle non chargé, tentative de rechargement...');
      await loadModel();
      
      if (!_isModelLoaded) {
        return _getEmergencyFallback();
      }
    }

    if (landmarks.length != 63) {
      print('❌ Landmarks invalides: ${landmarks.length} au lieu de 63');
      return _getEmergencyFallback();
    }

    try {
      // Appeler la méthode native pour l'inférence
      final Map<dynamic, dynamic> result = await platform.invokeMethod(
        'predict',
        {'landmarks': landmarks},
      );

      final String letter = result['letter'] as String;
      final double confidence = result['confidence'] as double;
      
      print('🎯 Prédiction (TFLite natif): $letter (${(confidence * 100).toStringAsFixed(1)}%)');

      return {
        'letter': letter,
        'confidence': confidence,
      };

    } on PlatformException catch (e) {
      print('❌ Erreur prédiction Platform Channel: ${e.message}');
      return _getEmergencyFallback();
    } catch (e) {
      print('❌ Erreur prédiction: $e');
      return _getEmergencyFallback();
    }
  }

  /// Fallback en cas d'erreur
  static Map<String, dynamic> _getEmergencyFallback() {
    return {
      'letter': '?',
      'confidence': 0.0,
    };
  }

  /// Nettoyer les ressources
  static void dispose() {
    _isModelLoaded = false;
    print('🧹 ModelService nettoyé');
  }
}