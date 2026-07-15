// ロジック（logic.dart）の自動テストです。
// Flutter に依存しない純粋関数なので、計算が正しいかを直接確認できます。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:typing/game/logic.dart';
import 'package:typing/game/models.dart';

void main() {
  group('正誤判定', () {
    test('次の文字と一致すれば true', () {
      expect(matchesNext('apple', 0, 'a'), isTrue);
      expect(matchesNext('apple', 1, 'p'), isTrue);
    });

    test('違う文字なら false', () {
      expect(matchesNext('apple', 0, 'b'), isFalse);
    });

    test('打ち終わった位置（範囲外）は false', () {
      expect(matchesNext('apple', 5, 'a'), isFalse);
      expect(matchesNext('apple', -1, 'a'), isFalse);
    });
  });

  group('WPM計算', () {
    test('5文字を60秒で打つと1WPM', () {
      expect(calcWpm(5, 60), closeTo(1.0, 1e-9));
    });

    test('50文字を60秒なら10WPM', () {
      expect(calcWpm(50, 60), closeTo(10.0, 1e-9));
    });

    test('経過0秒は0WPM（0除算を避ける）', () {
      expect(calcWpm(10, 0), 0);
    });
  });

  group('正確度計算', () {
    test('全部正解なら100%', () {
      expect(calcAccuracy(10, 10), closeTo(100, 1e-9));
    });

    test('半分正解なら50%', () {
      expect(calcAccuracy(5, 10), closeTo(50, 1e-9));
    });

    test('まだ打っていない（total=0）は100%', () {
      expect(calcAccuracy(0, 0), 100);
    });
  });

  group('お題抽選', () {
    test('リストの中から選ばれる', () {
      final r = Random(1);
      for (int i = 0; i < 20; i++) {
        final w = pickWord(wordList, r);
        expect(wordList.contains(w), isTrue);
      }
    });
  });
}
