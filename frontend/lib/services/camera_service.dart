import 'package:camera/camera.dart';

class CameraService {
  static late CameraController controller;
  static late List<CameraDescription> cameras;

  static Future<void> initialize() async {
    cameras = await availableCameras();
    controller = CameraController(cameras[0], ResolutionPreset.medium);
    await controller.initialize();
  }

  static Future<void> dispose() async {
    await controller.dispose();
  }
}