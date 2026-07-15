// =============================================================
// models.dart
// タイピングゲームのデータと固定値。
//   ・正誤判定／WPM／正確度の計算は logic.dart
//   ・画面（タイマー・入力・UI）は game_screen.dart
//   ・残り時間バーの描画は gauge_painter.dart
// に分けています。
// =============================================================

// ゲームの進行状態
//   ready    … 開始前（スタート画面）
//   playing  … プレイ中
//   finished … 制限時間終了（リザルト画面）
enum GameState { ready, playing, finished }

// ゲーム全体の設定値
class GameConfig {
  static const int durationSeconds = 60; // 制限時間（秒）
}

// お題に使う英単語のリスト（すべて小文字の英字のみ）。
// キーボードで素直に打てる、よく使う単語を集めています。
const List<String> wordList = [
  'apple',
  'banana',
  'orange',
  'computer',
  'keyboard',
  'flutter',
  'program',
  'developer',
  'language',
  'function',
  'variable',
  'window',
  'system',
  'network',
  'machine',
  'science',
  'picture',
  'mountain',
  'morning',
  'evening',
  'garden',
  'animal',
  'planet',
  'rocket',
  'guitar',
  'camera',
  'pencil',
  'travel',
  'island',
  'sunshine',
];
