import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/main_chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ocr_screen.dart';
import 'screens/detect_screen.dart';
import 'screens/diary_screen.dart';
import 'screens/emotional_screen.dart';
import 'screens/parental_screen.dart';
import 'screens/medical_screen.dart';
import 'screens/settings_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const EdgeSightApp());
}

class EdgeSightApp extends StatelessWidget {
  const EdgeSightApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiService()),
      ],
      child: MaterialApp(
        title: 'EDGE SIGHT',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.dark(
            primary: Color(0xFF667eea),
            secondary: Color(0xFF764ba2),
            background: Color(0xFF020617),
            surface: Color(0xFF0f172a),
          ),
          scaffoldBackgroundColor: Color(0xFF020617),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const MainChatScreen(),
          '/old_home': (context) => const HomeScreen(),
          '/ocr': (context) => const OcrScreen(),
          '/detect': (context) => const DetectScreen(),
          '/diary': (context) => const DiaryScreen(),
          '/emotional': (context) => const EmotionalScreen(),
          '/parental': (context) => const ParentalScreen(),
          '/medical': (context) => const MedicalScreen(),
          '/settings': (context) => const SettingsScreen(),
        },
      ),
    );
  }
}
