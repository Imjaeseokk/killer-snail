import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';
import 'theme.dart';

class ImmortalSnailApp extends StatelessWidget {
  const ImmortalSnailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Immortal Snail',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }
}
