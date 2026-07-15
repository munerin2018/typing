// =============================================================
// gauge_painter.dart
// 残り時間バーの描画担当（CustomPainter）。
//   ・全体の枠（背景）
//   ・残り時間の割合ぶんだけ色を塗る
// 残りが少なくなると色が黄→赤に変わり、焦りを演出します。
// ロジックは持たず「描くだけ」に徹しています。
// =============================================================

import 'package:flutter/material.dart';

class GaugePainter extends CustomPainter {
  final double ratio; // 残り時間の割合（0.0〜1.0）

  GaugePainter({required this.ratio});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);

    // 背景（空のバー）
    final bg = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(bg, Paint()..color = Colors.white24);

    // 残りぶんの幅（0未満にならないよう clamp）
    final w = (size.width * ratio).clamp(0.0, size.width);
    if (w <= 0) return;

    // 残り時間に応じて色を変える（多い=緑, 中=黄, 少ない=赤）
    final color = ratio > 0.5
        ? const Color(0xFF66BB6A)
        : ratio > 0.25
            ? const Color(0xFFFFCA28)
            : const Color(0xFFEF5350);

    final fg = RRect.fromRectAndRadius(
      Offset.zero & Size(w, size.height),
      radius,
    );
    canvas.drawRRect(fg, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) =>
      oldDelegate.ratio != ratio;
}
