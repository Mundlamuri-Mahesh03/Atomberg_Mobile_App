import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const AtombergFanApp());
}

class AtombergFanApp extends StatelessWidget {
  const AtombergFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Atomberg Fan App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(),
    );
  }
}
