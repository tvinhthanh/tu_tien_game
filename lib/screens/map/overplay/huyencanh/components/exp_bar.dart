import 'dart:math' as MathHelper;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'dart:ui' as ui;

class ExpBarComponent extends PositionComponent with HasGameRef {
  // ===== Bar config =====
  final double barWidth;
  final double barHeight;

  // progress hoặc fraction
  double progress; // 0..1
  int? current;
  int? maxValue;
  bool showFraction;
  bool showPercent;

  // Track & border
  final Color backgroundColor;
  final Color? borderColor;
  final double borderWidth;

  // Fill
  final Gradient? fillGradient;
  final Color fillColor;

  // Text styles (fraction)
  final TextStyle currentStyle; // 650
  final TextStyle sepStyle; // " / "
  final TextStyle maxStyle; // 800
  final TextStyle percentStyle; // khi showPercent=true
  final bool autoTextContrast;

  // ===== Right badges =====
  final List<String> rightIconKeys; // ví dụ: ["clock","speed"]
  final double rightBadgeSize;
  final double rightGap; // gap giữa bar và badge đầu
  final double rightBetween; // gap giữa các badge
  final Color rightBadgeBg;
  final Color rightBadgeBorder;

  // ===== Rate line (dòng tốc độ) =====
  final bool showRateLine;
  final String ratePillIconKey; // key trong GetMiniIcon
  int rateItemCount; // số trong pill
  num baseRate; // 1
  num bonusRate; // 0.10
  final String unit; // "EXP/s"
  final double rateTopGap; // khoảng cách từ bar xuống dòng dưới

  // màu text rate line
  final Color rateLabelColor; // xám mờ
  final Color rateValueColor; // trắng
  final Color rateBonusPositiveColor; // xanh ngọc
  final Color rateBonusNegativeColor; // đỏ
  final Color rateUnitColor; // xám mờ
  final double rateFontSize;
  final double rateGapBetween; // gap giữa các mảnh text
  final double rateGapAfterPill; // gap sau pill

  // Animation progress
  double _animFrom = 0, _animTo = 0, _animDur = 0, _animT = 0;
  bool _animating = false;

  // Mini icon atlas
  ui.Image? _miniAtlas;

  // children nội bộ cho rate line
  _IconPill? _pill;
  final List<TextComponent> _rateTexts = [];

  ExpBarComponent({
    // Bar
    required this.barWidth,
    required this.barHeight,
    required this.progress,
    this.current,
    this.maxValue,
    this.showFraction = false,
    this.showPercent = true,

    this.backgroundColor = const Color(0xFF2B2B2B),
    this.borderColor = const Color(0x40FFFFFF),
    this.borderWidth = 1.0,

    this.fillGradient = const LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFFFFE082), Color(0xFFFFD54F), Color(0xFFFFC107)],
    ),
    this.fillColor = const Color(0xFFFFD54F),

    this.currentStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: Color(0xFF66E6C4),
      height: 1.0,
    ),
    this.sepStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: Color(0xCC000000),
      height: 1.0,
    ),
    this.maxStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: Color(0xCC000000),
      height: 1.0,
    ),
    this.percentStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: Colors.black87,
      height: 1.0,
    ),
    this.autoTextContrast = true,

    // Right badges
    this.rightIconKeys = const [],
    this.rightBadgeSize = 24,
    this.rightGap = 12,
    this.rightBetween = 6,
    this.rightBadgeBg = const Color(0xFF2B2B2B),
    this.rightBadgeBorder = const Color(0x40FFFFFF),

    // Rate line
    this.showRateLine = true,
    this.ratePillIconKey = 'apple', // đặt key theo atlas của bạn
    this.rateItemCount = 0,
    this.baseRate = 1,
    this.bonusRate = 0.10,
    this.unit = 'EXP/s',
    this.rateTopGap = 8,
    this.rateLabelColor = const Color(0x993C3C43),
    this.rateValueColor = const Color(0xE6FFFFFF),
    this.rateBonusPositiveColor = const Color(0xFF2EE6B8),
    this.rateBonusNegativeColor = const Color(0xFFFF5252),
    this.rateUnitColor = const Color(0x993C3C43),
    this.rateFontSize = 14,
    this.rateGapBetween = 4,
    this.rateGapAfterPill = 8,

    Vector2? position,
  }) : super(position: position ?? Vector2.zero()) {
    if (current != null && maxValue != null && maxValue! > 0) {
      progress = (current! / maxValue!).clamp(0.0, 1.0);
    } else {
      progress = progress.clamp(0.0, 1.0);
    }
    // set size tổng, còn chiều cao sẽ finalize ở onLoad (vì còn dòng rate)
    final rightBlockWidth = rightIconKeys.isEmpty
        ? 0
        : rightGap +
              rightBadgeSize * rightIconKeys.length +
              rightBetween * (rightIconKeys.length - 1);
    size = Vector2(barWidth + rightBlockWidth, barHeight);
  }

  // ===== API cập nhật =====
  void setProgress(double value, {double duration = 0.0}) {
    final target = value.clamp(0.0, 1.0);
    if (duration <= 0) {
      progress = target;
      _animating = false;
      return;
    }
    _animFrom = progress;
    _animTo = target;
    _animDur = duration;
    _animT = 0;
    _animating = true;
  }

  void setFraction({
    required int current,
    required int max,
    double duration = 0.0,
  }) {
    this.current = current;
    this.maxValue = max;
    showFraction = true;
    final p = max > 0 ? current / max : 0.0;
    setProgress(p, duration: duration);
  }

  void setRate({int? itemCount, num? base, num? bonus}) {
    if (itemCount != null) rateItemCount = itemCount;
    if (base != null) baseRate = base;
    if (bonus != null) bonusRate = bonus;
    _rebuildRateLine();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (rightIconKeys.isNotEmpty || showRateLine) {
      _miniAtlas = await gameRef.images.load('items/IconMini.png');
    }
    // badges phải
    if (rightIconKeys.isNotEmpty) _buildRightBadges();
    // dòng rate
    if (showRateLine) _buildRateLine();

    // cập nhật chiều cao tổng khi có dòng rate
    if (showRateLine) {
      final rateHeight = (_pill?.size.y ?? 0);
      size = Vector2(size.x, barHeight + rateTopGap + rateHeight);
    }
  }

  // ===== Build UI con =====
  void _buildRightBadges() {
    final startX = barWidth + rightGap;
    final y = (barHeight - rightBadgeSize) / 2;
    double x = startX;

    for (final key in rightIconKeys) {
      final sprite = _createIconSprite(_miniAtlas!, key);
      if (sprite == null) continue;
      add(
        _RightBadge(
            sprite: sprite,
            badgeSize: rightBadgeSize,
            bg: rightBadgeBg,
            border: rightBadgeBorder,
          )
          ..anchor = Anchor.topLeft
          ..position = Vector2(x, y),
      );
      x += rightBadgeSize + rightBetween;
    }
  }

  void _buildRateLine() {
    // pill
    final pillSprite = _createIconSprite(_miniAtlas!, ratePillIconKey);
    _pill?.removeFromParent();
    _rateTexts.forEach((t) => t.removeFromParent());
    _rateTexts.clear();

    _pill =
        _IconPill(
            sprite: pillSprite,
            count: rateItemCount,
            height: 20,
            bgColor: const Color(0xFF2B2B2B),
            textColor: const Color(0xCCFFFFFF),
          )
          ..anchor = Anchor.topLeft
          ..position = Vector2(0, barHeight + rateTopGap);
    add(_pill!);

    // text segments
    final y = barHeight + rateTopGap + 1.0;
    double x = _pill!.size.x + rateGapAfterPill;

    x = _addRateText('Tốc độ tu luyện: ', rateLabelColor, x, y);
    x = _addRateText(_fmtVi(baseRate, frac: 0), rateValueColor, x, y);

    x = _addRateText(' ', rateValueColor, x, y);
    final isPos = bonusRate >= 0;
    final sign = isPos ? '+' : '−';
    final bonusColor = isPos ? rateBonusPositiveColor : rateBonusNegativeColor;
    x = _addRateText(
      '($sign${_fmtVi(bonusRate.abs(), frac: 2)})',
      bonusColor,
      x,
      y,
    );

    x = _addRateText(' ', rateValueColor, x, y);
    x = _addRateText(unit, rateUnitColor, x, y);
  }

  double _addRateText(String text, Color color, double startX, double startY) {
    final tc = TextComponent(
      text: text,
      anchor: Anchor.topLeft,
      position: Vector2(startX, startY),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: rateFontSize,
          fontWeight: FontWeight.w600,
          color: color,
          height: 1.0,
          letterSpacing: 0.2,
        ),
      ),
    );
    add(tc);
    _rateTexts.add(tc);

    final w = _measureWidth(tc.textRenderer.style, text);
    return startX + w + rateGapBetween;
  }

  void _rebuildRateLine() {
    if (!showRateLine) return;
    _buildRateLine();
  }

  // ===== Lifecycle render/update =====
  @override
  void update(double dt) {
    super.update(dt);
    if (_animating) {
      _animT += dt;
      final t = (_animT / _animDur).clamp(0.0, 1.0);
      final eased = t < 0.5
          ? 4 * t * t * t
          : 1 - MathHelper.pow(-2 * t + 2, 3) / 2;
      progress = _animFrom + eased * (_animTo - _animFrom);
      if (_animT >= _animDur) {
        progress = _animTo;
        _animating = false;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Vẽ thanh (badges & rate line là children)
    final w = barWidth, h = barHeight;
    final radius = Radius.circular(h / 2);
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    final bgRRect = RRect.fromRectAndRadius(bgRect, radius);

    // === Track (nền) ===
    final trackPaint = Paint()..color = backgroundColor;
    canvas.drawRRect(bgRRect, trackPaint);

    // Viền + glow nhẹ
    if (borderColor != null && borderWidth > 0) {
      canvas.drawRRect(
        bgRRect,
        Paint()
          ..color = borderColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth,
      );
    }
    canvas.drawRRect(
      bgRRect,
      Paint()
        ..color = Colors.white.withOpacity(0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6),
    );

    // === Fill (tiến độ) ===
    final clamped = progress.clamp(0.0, 1.0);
    final fillW = (w * clamped).clamp(0.0, w);

    if (fillW > 0) {
      // Với width nhỏ hơn chiều cao, vẫn bo tròn đẹp ở hai đầu
      final fillRect = Rect.fromLTWH(0, 0, fillW, h);
      final effectiveRadius = Radius.circular(h / 2);
      final fillRRect = RRect.fromRectAndRadius(fillRect, effectiveRadius);

      // Clip trong phạm vi rounded-rect để không tràn mép
      canvas.save();
      canvas.clipRRect(fillRRect);

      // Paint fill: ưu tiên gradient; nếu không có, dùng fillColor
      final fillPaint = Paint();
      if (fillGradient != null) {
        fillPaint.shader = fillGradient!.createShader(fillRect);
        // Đảm bảo alpha đầy đủ (tránh trường hợp shader bị “mất” trên vài backend)
        fillPaint.color = Colors.white;
      } else {
        fillPaint.color = fillColor;
      }
      canvas.drawRRect(fillRRect, fillPaint);

      // Highlight dọc (tạo chiều sâu)
      final hiPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x33FFFFFF), Color(0x00000000)],
        ).createShader(fillRect);
      canvas.drawRRect(fillRRect, hiPaint);

      // Glow nhẹ ở đầu tiến độ (leading edge) cho “đã mắt”
      // Chỉ vẽ khi còn không gian (tránh vẽ khi full 100%)
      if (fillW < w - 1) {
        final edgeX = fillW;
        final glowRect = Rect.fromLTWH(edgeX - h, 0, h, h);
        final glowPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.centerRight,
            radius: 0.9,
            colors: [
              Colors.white.withOpacity(0.35),
              Colors.white.withOpacity(0.0),
            ],
            stops: const [0.0, 1.0],
          ).createShader(glowRect);
        canvas.drawRect(glowRect, glowPaint);
      }

      canvas.restore();
    }

    // === Text ở giữa ===
    if (showFraction && current != null && maxValue != null) {
      final tCurr = TextPaint(style: currentStyle);
      final tSep = TextPaint(style: sepStyle);
      final tMax = TextPaint(style: maxStyle);

      final sCurr = '${current!}';
      final sSep = ' / ';
      final sMax = '${maxValue!}';

      final wCurr = _measureWidth(tCurr.style, sCurr);
      final wSep = _measureWidth(tSep.style, sSep);
      final wMax = _measureWidth(tMax.style, sMax);
      final total = wCurr + wSep + wMax;

      double x = (w - total) / 2;
      final cy = h / 2;

      tCurr.render(canvas, sCurr, Vector2(x, cy), anchor: Anchor.centerLeft);
      x += wCurr;
      tSep.render(canvas, sSep, Vector2(x, cy), anchor: Anchor.centerLeft);
      x += wSep;
      tMax.render(canvas, sMax, Vector2(x, cy), anchor: Anchor.centerLeft);
    } else if (showPercent) {
      var style = percentStyle;
      if (autoTextContrast) {
        Color ref = fillColor;
        if (fillGradient is LinearGradient) {
          final g = fillGradient as LinearGradient;
          ref = _mixColor(g.colors.first, g.colors.last, 0.5);
        }
        final useLight = _luminance(ref) < 0.5;
        style = style.copyWith(color: useLight ? Colors.white : Colors.black87);
      }
      final tp = TextPaint(style: style);
      tp.render(
        canvas,
        '${(clamped * 100).toStringAsFixed(0)}%',
        Vector2(w / 2, h / 2),
        anchor: Anchor.center,
      );
    }
  }

  // ===== Helpers =====
  Sprite? _createIconSprite(ui.Image image, String iconKey) {
    final coords = GetMiniIcon.getCoords(iconKey);
    if (coords == null) return null;
    const tileWidth = 284.0; // 1420 / 5
    const tileHeight = 300.0; // 900 / 3
    final srcX = (coords.item1 - 1) * tileWidth;
    final srcY = (coords.item2 - 1) * tileHeight;
    return Sprite(
      image,
      srcPosition: Vector2(srcX, srcY),
      srcSize: Vector2(tileWidth, tileHeight),
    );
  }

  double _measureWidth(TextStyle style, String s) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp.width;
  }

  double _luminance(Color c) {
    double ch(int v) {
      final x = v / 255.0;
      return x <= 0.03928
          ? x / 12.92
          : MathHelper.pow((x + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = ch(c.red), g = ch(c.green), b = ch(c.blue);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  Color _mixColor(Color a, Color b, double t) {
    t = t.clamp(0.0, 1.0);
    return Color.fromARGB(
      (a.alpha + (b.alpha - a.alpha) * t).round(),
      (a.red + (b.red - a.red) * t).round(),
      (a.green + (b.green - a.green) * t).round(),
      (a.blue + (b.blue - a.blue) * t).round(),
    );
  }

  // Helper to format Vietnamese numbers with thousands separator and fraction digits
  String _fmtVi(num value, {int frac = 0}) {
    String s = value.toStringAsFixed(frac);
    List<String> parts = s.split('.');
    String intPart = parts[0];
    String fracPart = parts.length > 1 ? parts[1] : '';
    final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    intPart = intPart.replaceAllMapped(reg, (match) => '.');
    if (frac > 0) {
      return '$intPart,$fracPart';
    }
    return intPart;
  }
}

// ===== Badge tròn bên phải =====
class _RightBadge extends PositionComponent {
  final Sprite sprite;
  final double badgeSize;
  final Color bg;
  final Color border;

  _RightBadge({
    required this.sprite,
    required this.badgeSize,
    required this.bg,
    required this.border,
  });

  @override
  Future<void> onLoad() async {
    size = Vector2.all(badgeSize);
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.y / 2));
    canvas.drawRRect(rrect, Paint()..color = bg);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    const pad = 5.0;
    final iconRect = Rect.fromLTWH(
      pad,
      pad,
      size.x - pad * 2,
      size.y - pad * 2,
    );
    sprite.renderRect(canvas, iconRect);
  }
}

// ===== Pill icon + count for rate line =====
class _IconPill extends PositionComponent {
  final Sprite? sprite;
  final int count;
  final double height;
  final Color bgColor;
  final Color textColor;
  final double gap;

  _IconPill({
    required this.sprite,
    required this.count,
    this.height = 20,
    this.bgColor = const Color(0xFF2B2B2B),
    this.textColor = const Color(0xCCFFFFFF),
    this.gap = 6.0,
  });

  @override
  Future<void> onLoad() async {
    final textStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: textColor,
      height: 1.0,
    );
    final wText = _measure(textStyle, count.toString());
    final iconSize = height - 8; // padding 4*2
    final horizontalPadding = 8.0;
    final w = horizontalPadding * 2 + iconSize + gap + wText;
    size = Vector2(w, height);
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.y / 2));
    canvas.drawRRect(rrect, Paint()..color = bgColor);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0x40FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final iconSize = size.y - 8;
    final iconRect = Rect.fromLTWH(8, 4, iconSize, iconSize);
    sprite?.renderRect(canvas, iconRect);

    final tp = TextPaint(
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textColor,
        height: 1.0,
      ),
    );
    tp.render(
      canvas,
      count.toString(),
      Vector2(iconRect.right + gap, size.y / 2),
      anchor: Anchor.centerLeft,
    );
  }

  double _measure(TextStyle style, String s) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp.width;
  }
}
