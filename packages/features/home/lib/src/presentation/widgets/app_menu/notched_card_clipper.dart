import 'package:flutter/material.dart';

/// Clips a rounded rectangle with a concave top-left notch and outer fillets
/// so a floating icon badge sits inside the cutout with an even border gap.
class NotchedCardClipper extends CustomClipper<Path> {
  const NotchedCardClipper({
    required this.notchWidth,
    required this.notchHeight,
    required this.notchInnerRadius,
    required this.notchFilletRadius,
    required this.cardRadius,
  });

  final double notchWidth;
  final double notchHeight;
  final double notchInnerRadius;
  final double notchFilletRadius;
  final double cardRadius;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final nw = notchWidth;
    final nh = notchHeight;
    final nr = notchInnerRadius;
    final fr = notchFilletRadius;
    final cr = cardRadius;

    return Path()
      ..moveTo(0, nh + fr)
      ..arcToPoint(
        Offset(fr, nh),
        radius: Radius.circular(fr),
        clockwise: true,
      )
      ..lineTo(nw - nr, nh)
      ..arcToPoint(
        Offset(nw, nh - nr),
        radius: Radius.circular(nr),
        clockwise: false,
      )
      ..lineTo(nw, fr)
      ..arcToPoint(
        Offset(nw + fr, 0),
        radius: Radius.circular(fr),
        clockwise: true,
      )
      ..lineTo(w - cr, 0)
      ..arcToPoint(
        Offset(w, cr),
        radius: Radius.circular(cr),
        clockwise: true,
      )
      ..lineTo(w, h - cr)
      ..arcToPoint(
        Offset(w - cr, h),
        radius: Radius.circular(cr),
        clockwise: true,
      )
      ..lineTo(cr, h)
      ..arcToPoint(
        Offset(0, h - cr),
        radius: Radius.circular(cr),
        clockwise: true,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant NotchedCardClipper oldClipper) {
    return notchWidth != oldClipper.notchWidth ||
        notchHeight != oldClipper.notchHeight ||
        notchInnerRadius != oldClipper.notchInnerRadius ||
        notchFilletRadius != oldClipper.notchFilletRadius ||
        cardRadius != oldClipper.cardRadius;
  }
}

