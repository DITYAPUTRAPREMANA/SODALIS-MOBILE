import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:myapp/core/theme/app_colors.dart';
import 'package:myapp/core/theme/app_text_styles.dart';
import 'package:myapp/core/widgets/app_card.dart';

/// Label status berbentuk pil (Pending, Approved, Verified, ...).
class StatusChip extends StatelessWidget {
  const StatusChip(
    this.label, {
    super.key,
    required this.background,
    required this.foreground,
    this.icon,
    this.dot = false,
    this.fontSize = 11,
    this.border,
  });

  const StatusChip.pending(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.warningBg,
        foreground = AppColors.warningText,
        border = null;

  const StatusChip.success(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.successBg,
        foreground = AppColors.successText,
        border = null;

  const StatusChip.info(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.surfaceHigh,
        foreground = AppColors.primary,
        border = null;

  const StatusChip.neutral(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.surfaceHigh,
        foreground = AppColors.navy,
        border = null;

  const StatusChip.dark(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.successDark,
        foreground = AppColors.mint,
        border = null;

  const StatusChip.navy(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.navy,
        foreground = Colors.white,
        border = null;

  const StatusChip.danger(this.label, {super.key, this.icon, this.dot = false, this.fontSize = 11})
      : background = AppColors.errorBg,
        foreground = AppColors.error,
        border = null;

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final bool dot;
  final double fontSize;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: fontSize + 3, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar progres horizontal.
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.value,
    this.color = AppColors.success,
    this.background = AppColors.surfaceHigh,
    this.height = 8,
  });

  final double value;
  final Color color;
  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: background),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cincin progres (skor AI, persiapan akun).
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.value,
    required this.size,
    required this.child,
    this.strokeWidth = 12,
    this.color = AppColors.mint,
    this.track = const Color(0x33FFFFFF),
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color track;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(value.clamp(0.0, 1.0), strokeWidth, color, track),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.color, this.track);

  final double value;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, base..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Ikon di dalam lingkaran / kotak membulat.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.background = AppColors.surfaceHigh,
    this.foreground = AppColors.navy,
    this.size = 40,
    this.iconSize,
    this.radius,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;
  final double? iconSize;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radius == null ? null : BorderRadius.circular(radius!),
      ),
      child: Icon(icon, size: iconSize ?? size * 0.5, color: foreground),
    );
  }
}

/// Avatar berisi inisial ("B1", "AP", "UI").
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(
    this.text, {
    super.key,
    this.background = AppColors.navy,
    this.foreground = Colors.white,
    this.size = 46,
  });

  final String text;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

class InfoItem {
  const InfoItem(this.label, this.value, {this.valueColor, this.valueSize = 16});

  final String label;
  final String value;
  final Color? valueColor;
  final double valueSize;
}

/// Grid label/nilai di dalam kotak ungu muda (Loan Amount, Tenor, ...).
class InfoGrid extends StatelessWidget {
  const InfoGrid({
    super.key,
    required this.items,
    this.columns = 2,
    this.labelStyle = AppText.bodySm,
    this.separate = false,
  });

  final List<InfoItem> items;
  final int columns;
  final TextStyle labelStyle;

  /// true = setiap item di kotak sendiri (seperti di My Loans).
  final bool separate;

  Widget _cell(InfoItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.label, style: labelStyle),
        const SizedBox(height: 3),
        Text(
          item.value,
          style: AppText.value.copyWith(
            fontSize: item.valueSize,
            color: item.valueColor ?? AppColors.text,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final rowItems = items.sublist(i, math.min(i + columns, items.length));
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : (separate ? 8 : 12)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  if (j > 0) SizedBox(width: separate ? 8 : 12),
                  Expanded(
                    child: j < rowItems.length
                        ? (separate
                            ? AppTile(child: _cell(rowItems[j]))
                            : _cell(rowItems[j]))
                        : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    final content = Column(children: rows);
    return separate ? content : AppTile(child: content);
  }
}

/// Judul kecil kapital ("QUICK ACTIONS", "VERIFICATION MILESTONES").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing, this.color});

  final String text;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: AppText.label.copyWith(color: color),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Titik hijau + teks ("Live sync", "Awaiting input").
class LiveDot extends StatelessWidget {
  const LiveDot(this.text, {super.key, this.color = AppColors.success, this.textColor});

  final String text;
  final Color color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: textColor ?? AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Area tombol yang menempel di bawah layar.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      child: SafeArea(top: false, child: child),
    );
  }
}
