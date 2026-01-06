import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/camera_service.dart';
import '../services/hand_landmark_service.dart';
import '../services/model_service.dart';
import '../services/speech_service.dart';
import '../services/database_service.dart';
import 'result_screen.dart';

class RealCameraScreen extends StatefulWidget {
  @override
  _RealCameraScreenState createState() => _RealCameraScreenState();
}

class _RealCameraScreenState extends State<RealCameraScreen> {
  bool _isCameraReady = false;
  bool _isDetecting = false;
  String _lastDetection = 'None';
  double _lastConfidence = 0.0;
  int _detectionCounter = 0;
  bool _isProcessing = false;
  List<double> _lastProbs = [];
  List<String> _lastTopLabels = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      // 1. Initialiser la caméra
      await CameraService.initialize();

      // 2. Initialiser HandLandmarker
      await HandLandmarkService.initialize();

      setState(() {
        _isCameraReady = true;
      });

      print('✅ Caméra et landmarks prêts');

      // 3. Démarrer le stream de détection
      _startCameraStream();
    } catch (e) {
      print('❌ Erreur initialisation: $e');
    }
  }

  /// Démarrer le stream de détection en temps réel
  void _startCameraStream() {
    CameraService.controller.startImageStream((CameraImage image) async {
      // Éviter les détections multiples simultanées
      if (_isProcessing) return;

      _isProcessing = true;

      try {
        // 1. Extraire les landmarks de la main
        final landmarks = await HandLandmarkService.extractLandmarksFromCamera(
          image,
          CameraService.controller.description.sensorOrientation,
        );

        if (landmarks == null) {
          // Pas de main détectée
          if (mounted) {
            setState(() {
              _lastDetection = 'No Hand';
              _lastConfidence = 0.0;
              _lastProbs = [];
              _lastTopLabels = [];
            });
          }
        } else {
          // 2. Faire la prédiction avec le modèle
          final prediction = await ModelService.predictFromLandmarks(landmarks);

          // Ajout debug : top 5 classes (si dispo)
          List<double> probs = [];
          List<String> topLabels = [];
          if (prediction.containsKey('probs') && prediction['probs'] is List) {
            probs = List<double>.from(prediction['probs']);
            // labels.txt est dans l'ordre alphabétique
            List<String> allLabels = [
              'A',
              'B',
              'C',
              'D',
              'E',
              'F',
              'G',
              'H',
              'I',
              'J',
              'K',
              'L',
              'M',
              'N',
              'O',
              'P',
              'Q',
              'R',
              'S',
              'T',
              'U',
              'V',
              'W',
              'X',
              'Y',
              'Z'
            ];
            List<int> topIdx = List.generate(probs.length, (i) => i)
              ..sort((a, b) => probs[b].compareTo(probs[a]));
            topLabels = topIdx
                .take(5)
                .map((i) =>
                    "${allLabels[i]} (${(probs[i] * 100).toStringAsFixed(1)}%)")
                .toList();
          }

          if (mounted && prediction['confidence'] > 0.3) {
            setState(() {
              _lastDetection = prediction['letter'];
              _lastConfidence = prediction['confidence'];
              _detectionCounter++;
              _lastProbs = probs;
              _lastTopLabels = topLabels;
            });

            // 3. Parler et sauvegarder
            await SpeechService.speak(prediction['letter']);
            await DatabaseService.saveHistory(
              prediction['letter'],
              prediction['confidence'],
            );

            // 4. Afficher le feedback
            _showDetectionFeedback(
                prediction['letter'], prediction['confidence']);
          }
        }
      } catch (e) {
        print('❌ Erreur stream: $e');
      } finally {
        await Future.delayed(Duration(milliseconds: 1500));
        _isProcessing = false;
      }
    });
  }

  void _showDetectionFeedback(String letter, double confidence) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Detected: $letter (${(confidence * 100).toStringAsFixed(1)}%)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor:
            confidence > 0.8 ? Color(0xFF34C759) : Color(0xFFFF9500),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showResultScreen() {
    if (_lastDetection != 'None' &&
        _lastDetection != '?' &&
        _lastDetection != 'No Hand') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            letter: _lastDetection,
            confidence: _lastConfidence,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE3F0FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF2196F3)),
          onPressed: () {
            CameraService.controller.stopImageStream();
            CameraService.dispose();
            HandLandmarkService.dispose();
            Navigator.pop(context);
          },
        ),
        title: Text('Détection en temps réel',
            style: TextStyle(
                color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          if (_detectionCounter > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: Color(0xFF64B5F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_detectionCounter',
                style: TextStyle(
                    color: Color(0xFF1565C0), fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: _isCameraReady
          ? Column(
              children: [
                // Camera Preview
                Expanded(
                  child: Stack(
                    children: [
                      CameraPreview(CameraService.controller),
                      // Overlay de détection
                      Positioned(
                        top: 20,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(12),
                          margin: EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Color(0xCC2196F3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _lastDetection == 'No Hand'
                                        ? Icons.warning_amber
                                        : Icons.auto_awesome,
                                    color: _lastDetection == 'No Hand'
                                        ? Colors.orange
                                        : Colors.white,
                                    size: 22,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    _lastDetection == 'No Hand'
                                        ? 'Placez votre main dans le cadre'
                                        : 'Détection active',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Dernier : $_lastDetection (${(_lastConfidence * 100).toStringAsFixed(1)}%)',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Guide de placement de la main
                      Center(
                        child: Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _lastDetection == 'No Hand'
                                  ? Colors.red.withOpacity(0.5)
                                  : Color(0xFF2196F3).withOpacity(0.5),
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: _lastDetection == 'No Hand'
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.pan_tool,
                                          size: 60,
                                          color: Colors.red.withOpacity(0.7)),
                                      SizedBox(height: 10),
                                      Text(
                                        'Placez la main ici',
                                        style: TextStyle(
                                          color: Color(0xFF2196F3),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                // Controls + Debug
                Container(
                  height: 120,
                  color: Color(0xFFBBDEFB),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Bouton résultat
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.visibility,
                                  color: _lastDetection != 'None' &&
                                          _lastDetection != '?' &&
                                          _lastDetection != 'No Hand'
                                      ? Color(0xFF2196F3)
                                      : Colors.grey,
                                  size: 32,
                                ),
                                onPressed: _showResultScreen,
                              ),
                              Text(
                                'Voir résultat',
                                style: TextStyle(
                                  color: _lastDetection != 'None' &&
                                          _lastDetection != '?' &&
                                          _lastDetection != 'No Hand'
                                      ? Color(0xFF2196F3)
                                      : Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          // Statut
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: _isProcessing
                                      ? Color(0xFF2196F3)
                                      : Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                _isProcessing ? 'Analyse...' : 'Prêt',
                                style: TextStyle(
                                  color: _isProcessing
                                      ? Color(0xFF2196F3)
                                      : Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Debug : top 5 classes
                      if (_lastTopLabels.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Top 5 : ' + _lastTopLabels.join(' | '),
                            style: TextStyle(
                                color: Color(0xFF1565C0),
                                fontSize: 13,
                                fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF2196F3)),
                  SizedBox(height: 20),
                  Text('Initialisation de la caméra...',
                      style: TextStyle(color: Color(0xFF2196F3))),
                  SizedBox(height: 10),
                  Text('Veuillez patienter...',
                      style: TextStyle(color: Color(0xFF1565C0))),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    CameraService.controller.stopImageStream();
    CameraService.dispose();
    HandLandmarkService.dispose();
    super.dispose();
  }
}
