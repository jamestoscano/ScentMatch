import 'package:flutter/material.dart';
import 'ui/discover_screen.dart';

class ScentMatchApp extends StatelessWidget {
  const ScentMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScentMatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),
      home: const DiscoverScreen(),
    );
  }
}
