import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/mode_selection_screen.dart';
import 'providers/app_state_provider.dart';

void main() {
  runApp(const CarFullApp());
}

class CarFullApp extends StatelessWidget {
  const CarFullApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppStateProvider(),
      child: MaterialApp(
        title: 'CarFull',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32), // 친환경 녹색 테마
          ),
          useMaterial3: true,
        ),
        home: const ModeSelectionScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}