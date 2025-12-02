import 'package:flutter/material.dart';
import 'ui/home_screen.dart';
import 'ui/popup_alert.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notifications
  await initializeNotifications();
  
  runApp(const SpamGuardApp());
}

class SpamGuardApp extends StatelessWidget {
  const SpamGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spam Guard',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

