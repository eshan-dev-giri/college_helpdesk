import 'package:college_helpdesk/firebase_options.dart';
import 'package:college_helpdesk/screens/admin/admin_dashboard.dart';
import 'package:college_helpdesk/screens/auth/login_screen.dart';
import 'package:college_helpdesk/screens/splash/splash_screen.dart';
import 'package:college_helpdesk/screens/student/student_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'College Helpdesk',
      home: const SplashScreen(),
    );
  }
}
