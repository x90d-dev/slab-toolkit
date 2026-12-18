import 'package:flutter/material.dart';
import '../core/theme.dart';

class ArchitecturalGrid extends StatelessWidget {
  final Widget child;
  const ArchitecturalGrid({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BlueprintPainter(),
      child: child,
    );
  }
}

class _BlueprintPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = const Color(0xFFEBE8E0)
      ..strokeWidth = 0.6;
    final majorPaint = Paint()
      ..color = const Color(0xFFDFDCD2)
      ..strokeWidth = 0.9;

    const double step = 32;
    for (double x = 0; x <= size.width; x += step) {
      final isMajor = (x / step).round() % 4 == 0;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), isMajor ? majorPaint : minorPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      final isMajor = (y / step).round() % 4 == 0;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), isMajor ? majorPaint : minorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SlabSurfaceCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool strongBorder;
  final Color? color;

  const SlabSurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.strongBorder = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? SlabColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: strongBorder ? SlabColors.hairlineStrong : SlabColors.hairline,
          width: strongBorder ? 1.3 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: const Color(0x14141414),
        highlightColor: const Color(0x0A141414),
        child: box,
      ),
    );
  }
}

class SlabTag extends StatelessWidget {
  final String label;
  final bool active;
  final IconData? icon;

  const SlabTag({
    super.key,
    required this.label,
    this.active = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: active ? SlabColors.ink : SlabColors.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: active ? SlabColors.ink : SlabColors.hairline,
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: active ? SlabColors.surface : SlabColors.ink),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: SlabTheme.mono(
              size: 9.5,
              weight: FontWeight.w700,
              color: active ? SlabColors.surface : SlabColors.ink,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class SlabChipOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SlabChipOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? SlabColors.ink : SlabColors.canvas,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? SlabColors.ink : SlabColors.hairline,
          ),
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SlabTheme.mono(
              size: 11,
              weight: FontWeight.w700,
              color: selected ? SlabColors.surface : SlabColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

void showSlabToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: SlabColors.ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      content: Text(message, style: SlabTheme.mono(size: 11, color: SlabColors.surface)),
    ),
  );
}
