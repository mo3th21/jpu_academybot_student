import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:jpu_academybot_student/screens/signup_screen.dart';
import 'services/ai_service.dart';
import 'models/firebase_options.dart';
import 'app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/courses_list_screen.dart';
import 'screens/course_chat_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // load .env first so services can read configuration (API keys, model)
  await dotenv.load(fileName: '.env');
  // Initialize AIService so it can load API key from .env or secure sto
  await AIService.instance.initialize();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JPU Academy Bot Student',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      // إضافة دعم RTL للتطبيق بالكامل
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      initialRoute: '/',
      routes: {
        '/': (ctx) => const LoginScreen(),
        '/register': (ctx) => const SignUpScreen(),
        '/home': (ctx) => const HomeScreen(),
        '/courses': (ctx) => const CoursesListScreen(),
        '/course_chat': (ctx) => const CourseChatScreen(),
      },
    );
  }
}
