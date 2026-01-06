import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/model_service.dart';
import 'services/speech_service.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize all services
  await _initializeApp();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIGNIFY',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Color(0xFFF8FAFF),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Color(0xFF4F6DF5),
        ),
      ),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

Future<void> _initializeApp() async {
  try {
    print('🚀 Initializing SIGNIFY App...');
    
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