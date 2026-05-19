import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const DocuScanApp());
}

class DocuScanApp extends StatelessWidget {
  const DocuScanApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocuScan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto', // Default fallback
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
