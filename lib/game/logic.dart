// =============================================================
// logic.dart
// タイピングゲームの計算部分（純粋なロジック）。
//   ・入力文字がお題の次の文字と一致するか
//   ・WPM（1分あたりの語数）／正確度の計算
//   ・お題単語の抽選
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

// 入力された1文字 key が、お題 target の pos 文字目と一致するか。
//   pos が単語の長さ以上なら（もう打ち終わっている）false を返す。
bool matchesNext(String target, int pos, String key) {
  if (pos < 0 || pos >= target.length) return false;
  return target[pos] == key;
}

// WPM（Words Per Minute）を計算する。
// タイピングの慣例で「5文字＝1語」として数える。
//   correctChars … 正しく打てた文字数
//   seconds      … 経過秒数
// 経過秒が 0 以下のときは 0 を返す（0除算を避ける）。
double calcWpm(int correctChars, double seconds) {
  if (seconds <= 0) return 0;
  final minutes = seconds / 60.0;
  return (correctChars / 5.0) / minutes;
}

// 正確度（%）を計算する。
//   correct … 正しく打てたキー数
//   total   … 打ったキーの総数
// total が 0 のときは 100% とみなす（まだ打っていない状態）。
double calcAccuracy(int correct, int total) {
  if (total <= 0) return 100;
  return correct / total * 100.0;
}

// お題単語を1つ抽選する（リストからランダムに選ぶ）。
String pickWord(List<String> words, Random random) {
  return words[random.nextInt(words.length)];
}
