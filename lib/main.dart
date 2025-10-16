import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Supabase
  await Supabase.initialize(
    url: 'https://gqqgmrwpbtygsvqzmfzw.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdxcWdtcndwYnR5Z3N2cXptZnp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAxNzI1NjgsImV4cCI6MjA3NTc0ODU2OH0.TSLoYnjOXO4XyCmutnur5MzECQsqGJ8OiI5vO8dDDl0',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      // ✅ Automatically open HomePage if already logged in
      home: session != null ? const HomePage() : const LoginPage(),
    );
  }
}
