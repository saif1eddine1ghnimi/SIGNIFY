import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/about_screen.dart';
import 'services/model_service.dart';
import 'services/speech_service.dart';
import 'services/database_service.dart';
import 'services/hand_landmark_service.dart';

final darkModeNotifier = ValueNotifier<bool>(false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeApp();
  runApp(
    ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDark, _) => MyApp(isDark: isDark),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isDark;
  const MyApp({Key? key, required this.isDark}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIGNIFY',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Color(0xFFF8FAFF),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Color(0xFF4F6DF5),
        ),
        cardColor: Color(0xFFBBDEFB),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Color(0xFF222831),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Color(0xFF64B5F6),
        ),
        cardColor: Color(0xFF393E46),
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/about': (context) => AboutScreen(),
      },
    );
  }
}

Future<void> _initializeApp() async {
  try {
    print('🚀 Initializing SIGNIFY App...');

    // Initialize Hand Landmark Service
    await HandLandmarkService.initialize();

    // Initialize AI Model
    await ModelService.loadModel();

    // Initialize Text-to-Speech
    await SpeechService.init();

    // Initialize Database
    await DatabaseService.init();

    print('✅ All services initialized successfully');
  } catch (e) {
    print('❌ App initialization error: $e');
  }
}
