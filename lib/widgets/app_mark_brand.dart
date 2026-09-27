import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppMarkLogo extends StatelessWidget {
  final double size;
  final bool showBadge;

  const AppMarkLogo({
    super.key,
    this.size = 40,
    this.showBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.royalBlue, AppColors.skyBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalBlue.withValues(alpha: 0.35),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.55, size * 0.55),
          painter: _OrigamiPlanePainter(),
        ),
      ),
    );
  }
}

class _OrigamiPlanePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    // Origami paper plane
    path.moveTo(size.width * 0.05, size.height * 0.95);
    path.lineTo(size.width * 0.95, size.height * 0.05);
    path.lineTo(size.width * 0.45, size.height * 0.95);
    path.lineTo(size.width * 0.35, size.height * 0.65);
    path.close();

    canvas.drawPath(path, paint);

    final shadePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final foldPath = Path();
    foldPath.moveTo(size.width * 0.35, size.height * 0.65);
    foldPath.lineTo(size.width * 0.95, size.height * 0.05);
    foldPath.lineTo(size.width * 0.45, size.height * 0.95);
    foldPath.close();

    canvas.drawPath(foldPath, shadePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppMarkHeaderBrand extends StatelessWidget {
  final bool isDark;
  final double logoSize;

  const AppMarkHeaderBrand({
    super.key,
    this.isDark = false,
    this.logoSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppMarkLogo(size: logoSize),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'AppMark',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: logoSize * 0.52,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                ),
              ),
              Text(
                'Market Your App',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: logoSize * 0.28,
                  fontWeight: FontWeight.w500,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

