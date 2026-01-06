import 'package:camera/camera.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

/// Service pour extraire de VRAIS landmarks avec MediaPipe
class HandLandmarkService {
  static HandLandmarkerPlugin? _plugin;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    try {
      // ✅ API version 2.1.2 - Configuration optimisée
      _plugin = HandLandmarkerPlugin.create(
        numHands: 1,  // Détecter 1 main à la fois
        minHandDetectionConfidence: 0.5,  // Seuil de confiance
        delegate: HandLandmarkerDelegate.GPU,  // Utiliser GPU pour performance
      );
      
      _isInitialized = true;
      print('✅ HandLandmarker MediaPipe initialisé (GPU)');
    } catch (e) {
      print('❌ Erreur initialisation: $e');
      _isInitialized = false;
    }
  }

  /// Extraire de VRAIS landmarks depuis CameraImage avec MediaPipe
  static Future<List<double>?> extractLandmarksFromCamera(
    CameraImage image,
    int sensorOrientation,
  ) async {
    if (!_isInitialized || _plugin == null) {
      await initialize();
      if (!_isInitialized || _plugin == null) {
        print('⚠️ Plugin non initialisé');
        return null;
      }
    }

    try {
      // Détection synchrone avec MediaPipe - TRÈS rapide et PRÉCIS!
      final List<Hand> hands = _plugin!.detect(image, sensorOrientation);
      
      if (hands.isEmpty) {
        return null;
      }

      // Extraire les 21 landmarks (63 valeurs: x, y, z)
      final Hand hand = hands.first;
      List<double> landmarks = [];
      
      for (final Landmark landmark in hand.landmarks) {
        landmarks.add(landmark.x);
        landmarks.add(landmark.y);
        landmarks.add(landmark.z);
      }

      // Vérifier qu'on a exactement 63 valeurs
      if (landmarks.length == 63) {
        print('✅ MediaPipe: ${landmarks.length} landmarks RÉELS extraits!');
        return landmarks;
      } else {
        print('❌ Landmarks incorrects: ${landmarks.length}');
        return null;
      }

    } catch (e) {
      print('❌ Erreur extraction MediaPipe: $e');
      return null;
    }
  }

  /// Nettoyer les ressources
  static void dispose() {
    _plugin = null;
    _isInitialized = false;
    print('🧹 HandLandmarker nettoyé');
  }
}