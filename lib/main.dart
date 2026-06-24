import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCvZxA1FYgYcDNOdvUyOM-58_tyKMRc_14",
      authDomain: "test-5b464.firebaseapp.com",
      projectId: "test-5b464",
      storageBucket: "test-5b464.firebasestorage.app",
      messagingSenderId: "980209941459",
      appId: "1:980209941459:web:c196555efb086e28c1cd26",
      measurementId: "G-GQHN2QPR6K",
    ),
  );
  
  // Initialize analytics
  FirebaseAnalytics.instance;

  // Startup diagnostic test write to verify Firestore connectivity
  try {
    print("FIRESTORE DIAGNOSTIC: Triggering startup test write to 'scheduled_streams'...");
    await FirebaseFirestore.instance
        .collection('scheduled_streams')
        .doc('test_document')
        .set({
          'message': 'Firestore Test',
          'timestamp': FieldValue.serverTimestamp(),
        });
    print("FIRESTORE DIAGNOSTIC: Startup test write completed successfully!");
  } catch (e, stackTrace) {
    print("FIRESTORE DIAGNOSTIC ERROR: Startup test write failed!");
    print("Error details: $e");
    if (e is FirebaseException) {
      print("FirebaseException Code: ${e.code}");
      print("FirebaseException Message: ${e.message}");
    }
    print("Stack trace:\n$stackTrace");
  }

  // Startup diagnostic test write to verify live_streams collection connectivity
  try {
    print("FIRESTORE DIAGNOSTIC: Triggering startup test write to 'live_streams'...");
    await FirebaseFirestore.instance
        .collection('live_streams')
        .doc('test_live')
        .set({
          'message': 'live stream test',
        });
    print("FIRESTORE DIAGNOSTIC: Startup test write to 'live_streams' completed successfully!");
  } catch (e, stackTrace) {
    print("FIRESTORE DIAGNOSTIC ERROR: Startup test write to 'live_streams' failed!");
    print("Error details: $e");
    if (e is FirebaseException) {
      print("FirebaseException Code: ${e.code}");
      print("FirebaseException Message: ${e.message}");
    }
    print("Stack trace:\n$stackTrace");
  }

  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "YouTube Live Checker",
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}