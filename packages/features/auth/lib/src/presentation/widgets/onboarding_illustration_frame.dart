import 'package:flutter/material.dart';
import 'package:kalogkit/kalogkit.dart';

// ===========================================================================
// SLIDE 1: PRESENSI & HRIS ILLUSTRATION
// ===========================================================================
class OnboardingIllustrationPresensi extends StatelessWidget {
  const OnboardingIllustrationPresensi({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Drop shadow
          Positioned(
            bottom: 30,
            child: Container(
              width: 140,
              height: 16,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.1),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          
          // Sparkles
          Positioned(
            left: 55,
            top: 100,
            child: CustomPaint(
              size: const Size(20, 20),
              painter: SparklePainter(color: KalogkitColors.primaryLight),
            ),
          ),
          Positioned(
            right: 58,
            top: 140,
            child: CustomPaint(
              size: const Size(18, 18),
              painter: SparklePainter(color: KalogkitColors.primaryLight),
            ),
          ),

          // Central Smartphone (Tilted)
          Transform.rotate(
            angle: -0.12,
            child: Container(
              width: 135,
              height: 230,
              decoration: BoxDecoration(
                color: KalogkitColors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: KalogkitColors.primaryMain,
                  width: 4.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(4, 12),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Notch
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 45,
                      height: 12,
                      decoration: BoxDecoration(
                        color: KalogkitColors.primaryMain,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  
                  // Screen content (Map Pin + GPS Grid mockup)
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            KalogkitColors.primaryLighter,
                            Colors.white,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: KalogkitColors.primaryMain,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: KalogkitColors.primaryMain.withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.pin_drop_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // FLOATING BADGES
          // Kiri: Lokomotif Kereta (Orange)
          Positioned(
            left: 36,
            bottom: 100,
            child: Transform.rotate(
              angle: -0.15,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KalogkitColors.secondaryMain,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.train_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          
          // Kanan Atas: BeenHere/Map Checked (Green)
          Positioned(
            right: 48,
            top: 70,
            child: Transform.rotate(
              angle: 0.12,
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: KalogkitColors.successMain,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.beenhere_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          
          // Kanan Bawah: Calendar (Blue)
          Positioned(
            right: 42,
            bottom: 75,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: KalogkitColors.infoMain,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// SLIDE 2: APPROVAL & WORKFLOW ILLUSTRATION
// ===========================================================================
class OnboardingIllustrationApproval extends StatelessWidget {
  const OnboardingIllustrationApproval({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Drop shadow
          Positioned(
            bottom: 30,
            child: Container(
              width: 170,
              height: 16,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.08),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),

          // Sparkles
          Positioned(
            left: 45,
            top: 70,
            child: CustomPaint(
              size: const Size(18, 18),
              painter: SparklePainter(color: KalogkitColors.primaryLight),
            ),
          ),
          Positioned(
            right: 50,
            bottom: 70,
            child: CustomPaint(
              size: const Size(20, 20),
              painter: SparklePainter(color: KalogkitColors.primaryLight),
            ),
          ),

          // Central Approval Document Sheet (Card Layout instead of Phone!)
          Container(
            width: 160,
            height: 210,
            decoration: BoxDecoration(
              color: KalogkitColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: KalogkitColors.primaryMain,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: KalogkitColors.primaryMain.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header of document
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 70,
                      height: 12,
                      decoration: BoxDecoration(
                        color: KalogkitColors.primaryMain,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const Icon(
                      Icons.assignment_turned_in_rounded,
                      color: KalogkitColors.primaryMain,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Checklist items inside document
                _buildDocumentLine(width: 85),
                const SizedBox(height: 12),
                _buildDocumentLine(width: 65),
                const SizedBox(height: 12),
                _buildDocumentLine(width: 90),
                const Spacer(),
                // Stamp/Signature Area
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    width: 45,
                    height: 30,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: KalogkitColors.secondaryMain.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.done_all_rounded,
                        color: KalogkitColors.secondaryMain,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // FLOATING BADGES
          // Kiri: Cargo/Container Box (Orange)
          Positioned(
            left: 30,
            bottom: 90,
            child: Transform.rotate(
              angle: -0.1,
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: KalogkitColors.secondaryMain,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // Kanan Atas: Signature pen (Success - Green)
          Positioned(
            right: 40,
            top: 60,
            child: Transform.rotate(
              angle: 0.15,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KalogkitColors.successMain,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.draw_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // Kanan Bawah: Bell Notif (Info - Blue)
          Positioned(
            right: 36,
            bottom: 85,
            child: Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: KalogkitColors.infoMain,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentLine({required double width}) {
    return Row(
      children: [
        const Icon(Icons.check_box_rounded, color: KalogkitColors.successMain, size: 16),
        const SizedBox(width: 8),
        Container(
          width: width,
          height: 8,
          decoration: BoxDecoration(
            color: KalogkitColors.grey200,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// SLIDE 3: DASHBOARD STATISTIK ILLUSTRATION
// ===========================================================================
class OnboardingIllustrationDashboard extends StatelessWidget {
  const OnboardingIllustrationDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Drop shadow
          Positioned(
            bottom: 30,
            child: Container(
              width: 180,
              height: 16,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.06),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),

          // Sparkles
          Positioned(
            left: 50,
            top: 130,
            child: CustomPaint(
              size: const Size(16, 16),
              painter: SparklePainter(color: KalogkitColors.primaryLight),
            ),
          ),
          Positioned(
            right: 48,
            top: 80,
            child: CustomPaint(
              size: const Size(20, 20),
              painter: SparklePainter(color: KalogkitColors.primaryLight),
            ),
          ),

          // Central Analytics Growth Card (Graph Board Layout instead of Phone!)
          Container(
            width: 180,
            height: 200,
            decoration: BoxDecoration(
              color: KalogkitColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: KalogkitColors.primaryMain,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: KalogkitColors.primaryMain.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 50,
                      height: 10,
                      decoration: BoxDecoration(
                        color: KalogkitColors.grey200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Icon(
                      Icons.trending_up_rounded,
                      color: KalogkitColors.successMain,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Tiny total metric
                Container(
                  width: 90,
                  height: 16,
                  decoration: BoxDecoration(
                    color: KalogkitColors.primaryLighter,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Spacer(),
                // Custom drawn Analytics Line Chart representation
                CustomPaint(
                  size: const Size(140, 80),
                  painter: DashboardChartPainter(),
                ),
              ],
            ),
          ),

          // FLOATING BADGES
          // Kiri: Gerbong Kereta Kargo (Orange)
          Positioned(
            left: 20,
            bottom: 100,
            child: Transform.rotate(
              angle: -0.15,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KalogkitColors.secondaryMain,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.directions_railway_filled_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // Kanan Atas: Speedometer/OTP (Success - Green)
          Positioned(
            right: 28,
            top: 70,
            child: Transform.rotate(
              angle: 0.12,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KalogkitColors.successMain,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.speed_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // Kanan Bawah: Weight scale/Tonase (Info - Blue)
          Positioned(
            right: 24,
            bottom: 85,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: KalogkitColors.infoMain,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.scale_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = KalogkitColors.secondaryMain
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          KalogkitColors.secondaryMain.withValues(alpha: 0.25),
          KalogkitColors.secondaryMain.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(0, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.2, size.height * 0.8, size.width * 0.4, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.2, size.width * 0.75, size.height * 0.35)
      ..lineTo(size.width, size.height * 0.1);

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===========================================================================
// LOGIN ILLUSTRATION
// ===========================================================================
class LoginIllustration extends StatelessWidget {
  const LoginIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Drop shadow
          Positioned(
            bottom: 15,
            child: Container(
              width: 90,
              height: 10,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.1),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          
          // Sparkles
          Positioned(
            left: 20,
            top: 40,
            child: CustomPaint(
              size: const Size(14, 14),
              painter: SparklePainter(color: KalogkitColors.secondaryLight),
            ),
          ),
          Positioned(
            right: 25,
            top: 80,
            child: CustomPaint(
              size: const Size(12, 12),
              painter: SparklePainter(color: KalogkitColors.secondaryLight),
            ),
          ),

          // Central Smartphone (Tilted)
          Transform.rotate(
            angle: -0.10,
            child: Container(
              width: 85,
              height: 145,
              decoration: BoxDecoration(
                color: KalogkitColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: KalogkitColors.primaryMain,
                  width: 3.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(2, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Notch
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      margin: const EdgeInsets.only(top: 3),
                      width: 26,
                      height: 6,
                      decoration: BoxDecoration(
                        color: KalogkitColors.primaryMain,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  
                  // Screen content (Shield lock)
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            KalogkitColors.primaryLighter,
                            Colors.white,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: KalogkitColors.primaryMain,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: KalogkitColors.primaryMain.withValues(alpha: 0.2),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.lock_person_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // FLOATING BADGES
          // Kiri: Key (Orange)
          Positioned(
            left: 20,
            bottom: 45,
            child: Transform.rotate(
              angle: -0.12,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: KalogkitColors.secondaryMain,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2.5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.key_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          
          // Kanan Atas: Verified (Green)
          Positioned(
            right: 26,
            top: 30,
            child: Transform.rotate(
              angle: 0.1,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: KalogkitColors.successMain,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2.5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          
          // Kanan Bawah: Bio Scan / Face ID (Blue)
          Positioned(
            right: 22,
            bottom: 35,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: KalogkitColors.infoMain,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2.5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.fingerprint_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// SPARKLE PAINTER
// ===========================================================================
class SparklePainter extends CustomPainter {
  final Color color;
  SparklePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
      
    final path = Path();
    final w = size.width;
    final h = size.height;
    
    path.moveTo(w / 2, 0);
    path.quadraticBezierTo(w / 2, h / 2, w, h / 2);
    path.quadraticBezierTo(w / 2, h / 2, w / 2, h);
    path.quadraticBezierTo(w / 2, h / 2, 0, h / 2);
    path.quadraticBezierTo(w / 2, h / 2, w / 2, 0);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
