import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'screen/splashscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    print(" Initializing Firebase...");
    final app = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print(" Firebase Initialized Successfully");
    print(" Firebase App Name: ${app.name}");
    print(" Project ID: ${app.options.projectId}");

    // Test Firestore connection
    try {
      final firestore = FirebaseFirestore.instance;
      await firestore.collection('doctors').limit(1).get();
      print(" Firestore connection test successful");
    } catch (e) {
      print(" Firestore connection test failed: $e");
    }

    // Enable persistence only for non-web platforms
    if (!kIsWeb) {
      FirebaseDatabase.instance.setPersistenceEnabled(true);
      print(" Firebase persistence enabled");
    }
  } catch (e) {
    print(" Firebase Initialization Error: $e");
    print("Stack trace: ${StackTrace.current}");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), // SplashScreen will navigate to LoginScreen
    );
  }
}
