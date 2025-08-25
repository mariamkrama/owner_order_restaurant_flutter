import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
// import 'package:star_pizza_owner/screens/dashboard_screen.dart';
import 'firebase_options.dart';
// ignore: unused_import
import 'screens/login_screen.dart';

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
      title: 'إدارة مطعم ستار بيتزا',
      theme: ThemeData(
        primarySwatch: Colors.red,
        fontFamily: 'Tajawal',
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.red.shade700,
          centerTitle: true,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
          ),
        ),
      ),
      home: const LoginScreen(),
      // home: DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}