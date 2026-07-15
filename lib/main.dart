// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、ゲーム画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'game/game_screen.dart';

void main() {
  runApp(const TypingApp());
}

class TypingApp extends StatelessWidget {
  const TypingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'タイピングゲーム',
      debugShowCheckedModeBanner: false, // 右上のDEBUG帯を消す
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      home: const GameScreen(),
    );
  }
}
