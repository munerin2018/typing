// =============================================================
// game_screen.dart
// タイピングゲーム本体（画面・タイマー・入力・UI）。
//   ・お題の英単語を表示し、キーボードで打ち込む
//   ・正しい文字を打つと1つ進む／間違いはミスとして記録
//   ・制限時間内に何文字打てるかを競う
// 計算は logic.dart、残り時間バーの描画は gauge_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gauge_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  final FocusNode _focusNode = FocusNode();

  GameState _state = GameState.ready;

  String _target = ''; // 現在のお題
  int _pos = 0; // お題の何文字目まで正しく打てたか

  int _totalKeys = 0; // 打ったキーの総数
  int _correctKeys = 0; // 正しく打てたキー数
  int _wordsDone = 0; // 打ち切った単語数

  Timer? _timer;
  double _remaining = GameConfig.durationSeconds.toDouble(); // 残り秒

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _startGame() {
    _state = GameState.playing;
    _pos = 0;
    _totalKeys = 0;
    _correctKeys = 0;
    _wordsDone = 0;
    _remaining = GameConfig.durationSeconds.toDouble();
    _nextWord();

    _timer?.cancel();
    // 0.1秒ごとに残り時間を減らす（バーをなめらかに動かすため細かく刻む）
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _remaining -= 0.1;
      if (_remaining <= 0) {
        _remaining = 0;
        _finish();
      }
      setState(() {});
    });
    setState(() {});
  }

  void _finish() {
    _timer?.cancel();
    _state = GameState.finished;
  }

  // 次のお題を選ぶ
  void _nextWord() {
    _target = pickWord(wordList, _random);
    _pos = 0;
  }

  // -----------------------------------------------------------
  // 入力処理（物理キーボード）
  // -----------------------------------------------------------
  void _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return; // 押した瞬間だけ処理
    if (_state != GameState.playing) return;

    final ch = event.character;
    if (ch == null || ch.isEmpty) return;

    // 小文字に統一し、英字1文字だけを受け付ける
    final c = ch.toLowerCase();
    if (c.length != 1 || !RegExp(r'[a-z]').hasMatch(c)) return;

    _handleType(c);
  }

  // 1文字ぶんの入力を反映する
  void _handleType(String c) {
    _totalKeys++;
    if (matchesNext(_target, _pos, c)) {
      // 正解：1つ進む
      _correctKeys++;
      _pos++;
      // 単語を打ち切ったら次のお題へ
      if (_pos >= _target.length) {
        _wordsDone++;
        _nextWord();
      }
    }
    // 間違いは _pos を進めない（正しい文字を打つまで止まる）
    setState(() {});
  }

  // -----------------------------------------------------------
  // 画面
  // -----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1428),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Stack(
            children: [
              Column(
                children: [
                  _buildStatusBar(),
                  Expanded(child: Center(child: _buildWord())),
                ],
              ),
              if (_state == GameState.ready)
                _buildOverlay('⌨ タイピングゲーム', 'Start Game'),
              if (_state == GameState.finished) _buildResultOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  // 上部：スコア・WPM・残り時間バー
  Widget _buildStatusBar() {
    final elapsed = GameConfig.durationSeconds - _remaining;
    final wpm = calcWpm(_correctKeys, elapsed);
    final acc = calcAccuracy(_correctKeys, _totalKeys);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stat('SCORE', '$_correctKeys'),
              _stat('WORDS', '$_wordsDone'),
              _stat('WPM', wpm.toStringAsFixed(0)),
              _stat('正確度', '${acc.toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 10),
          // 残り時間バー（CustomPainter）
          Row(
            children: [
              Text('${_remaining.ceil()}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 14,
                  child: CustomPaint(
                    painter: GaugePainter(
                      ratio: _remaining / GameConfig.durationSeconds,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 11)),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // 中央：お題の単語（打てた部分は緑、次の文字は下線、残りは白）
  Widget _buildWord() {
    if (_target.isEmpty) {
      return const SizedBox.shrink();
    }
    final spans = <TextSpan>[];
    for (int i = 0; i < _target.length; i++) {
      final ch = _target[i];
      if (i < _pos) {
        // 打ち終わった文字
        spans.add(TextSpan(
            text: ch,
            style: const TextStyle(color: Color(0xFF66BB6A))));
      } else if (i == _pos) {
        // 次に打つ文字（下線で強調）
        spans.add(TextSpan(
            text: ch,
            style: const TextStyle(
              color: Colors.white,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFFFFCA28),
              decorationThickness: 3,
            )));
      } else {
        // まだ打っていない文字
        spans.add(TextSpan(
            text: ch, style: const TextStyle(color: Colors.white38)));
      }
    }
    return RichText(
      text: TextSpan(
        style: const TextStyle(
            fontSize: 52, fontWeight: FontWeight.bold, letterSpacing: 4),
        children: spans,
      ),
    );
  }

  // スタート画面のオーバーレイ
  Widget _buildOverlay(String title, String button) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.75),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _startButton(button),
              const SizedBox(height: 12),
              Text('${GameConfig.durationSeconds}秒間でできるだけ多く打とう！',
                  style: const TextStyle(color: Colors.white60, fontSize: 13)),
              const Text('表示された英単語をそのままキーボードで入力',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  // リザルト画面のオーバーレイ
  Widget _buildResultOverlay() {
    final wpm = calcWpm(_correctKeys, GameConfig.durationSeconds.toDouble());
    final acc = calcAccuracy(_correctKeys, _totalKeys);
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⌨ 結果',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _resultRow('スコア（文字数）', '$_correctKeys'),
              _resultRow('打ち切った単語', '$_wordsDone'),
              _resultRow('WPM', wpm.toStringAsFixed(1)),
              _resultRow('正確度', '${acc.toStringAsFixed(1)}%'),
              const SizedBox(height: 20),
              _startButton('Restart'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 160,
            child: Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 16)),
          ),
          SizedBox(
            width: 80,
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _startButton(String label) {
    return ElevatedButton(
      onPressed: _startGame,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      child: Text(label),
    );
  }
}
