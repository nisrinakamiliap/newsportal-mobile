import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Logo NewsPortal dengan dukungan kontras tinggi Putih-Merah untuk header merah Bold Modern
/// maupun varian Gelap-Merah untuk latar terang.
class NewsPortalLogo extends StatelessWidget {
  const NewsPortalLogo({
    super.key,
    this.fontSize = 20,
    this.iconSize = 25,
    this.showIcon = true,
    this.badge,
    this.onRedHeader = true,
  });

  /// Konstruktor khusus di atas latar terang/putih.
  const NewsPortalLogo.onLight({
    super.key,
    this.fontSize = 20,
    this.iconSize = 25,
    this.showIcon = true,
    this.badge,
  }) : onRedHeader = false;

  final double fontSize;
  final double iconSize;
  final bool showIcon;
  final String? badge;
  final bool onRedHeader;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon) ...[
          NewsPortalMark(
            size: iconSize,
            inverted: onRedHeader,
          ),
          SizedBox(width: iconSize * 0.34),
        ],
        Flexible(
          child: onRedHeader
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'News',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.55,
                                height: 1.05,
                              ),
                            ),
                            TextSpan(
                              text: 'Portal',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: fontSize,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.45,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'News',
                        style: TextStyle(
                          color: AppColors.dark,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.55,
                          height: 1.05,
                        ),
                      ),
                      TextSpan(
                        text: 'Portal',
                        style: TextStyle(
                          color: AppColors.primaryRed,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.55,
                          height: 1.05,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
        if (badge != null && badge!.isNotEmpty) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: onRedHeader ? Colors.white : AppColors.primaryRed,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badge!.toUpperCase(),
              style: TextStyle(
                color: onRedHeader ? AppColors.primaryRed : Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Lambang monogram "N" geometris Putih-Merah kontras tinggi.
class NewsPortalMark extends StatelessWidget {
  const NewsPortalMark({
    super.key,
    this.size = 25,
    this.inverted = false,
  });

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BoldNewsroomMarkPainter(inverted: inverted),
      ),
    );
  }
}

class _BoldNewsroomMarkPainter extends CustomPainter {
  const _BoldNewsroomMarkPainter({required this.inverted});

  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Saat di atas header merah (inverted = true): kotak putih bersih dengan monogram merah #E50914.
    // Saat di atas latar putih (inverted = false): kotak merah #E50914 dengan monogram putih.
    final bgPaint = Paint()
      ..color = inverted ? Colors.white : AppColors.primaryRed
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(w * 0.20),
      ),
      bgPaint,
    );

    final fgPaint = Paint()
      ..color = inverted ? AppColors.primaryRed : Colors.white
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(w * 0.21, h * 0.78)
      ..lineTo(w * 0.21, h * 0.22)
      ..lineTo(w * 0.37, h * 0.22)
      ..lineTo(w * 0.63, h * 0.60)
      ..lineTo(w * 0.63, h * 0.22)
      ..lineTo(w * 0.79, h * 0.22)
      ..lineTo(w * 0.79, h * 0.78)
      ..lineTo(w * 0.63, h * 0.78)
      ..lineTo(w * 0.37, h * 0.40)
      ..lineTo(w * 0.37, h * 0.78)
      ..close();

    canvas.drawPath(path, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _BoldNewsroomMarkPainter oldDelegate) =>
      oldDelegate.inverted != inverted;
}
