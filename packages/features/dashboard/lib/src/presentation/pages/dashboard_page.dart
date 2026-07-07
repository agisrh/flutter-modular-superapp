import 'package:flutter/material.dart';
import 'package:kalogkit/kalogkit.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Dashboard Manajemen',
          style: KalogkitTypography.h5.copyWith(color: KalogkitColors.white),
        ),
        backgroundColor: KalogkitColors.primaryMain,
        foregroundColor: KalogkitColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(SolarLinearIcons.altArrowLeft),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row of summary indicators
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Volume',
                    value: '12.4K Ton',
                    icon: SolarLinearIcons.scale,
                    color: KalogkitColors.primaryMain,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Tingkat OTP',
                    value: '96.2%',
                    icon: SolarLinearIcons.clockCircle,
                    color: KalogkitColors.successMain,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Line Chart Section
            Text(
              'Tren Angkutan Logistik (Mingguan)',
              style: KalogkitTypography.h5.copyWith(color: KalogkitColors.grey900),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: KalogkitColors.grey200),
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.grey900.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Volume Angkutan (Ton)',
                        style: KalogkitTypography.subtitle2.copyWith(color: KalogkitColors.grey900),
                      ),
                      Text(
                        '+14.2% Bln Ini',
                        style: KalogkitTypography.caption.copyWith(
                          color: KalogkitColors.successMain,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Large Custom Paint Chart
                  SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: LargeDashboardChartPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KalogkitColors.grey200),
        boxShadow: [
          BoxShadow(
            color: KalogkitColors.grey900.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: KalogkitTypography.caption.copyWith(color: KalogkitColors.grey500),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: KalogkitTypography.h4.copyWith(color: KalogkitColors.grey900),
          ),
        ],
      ),
    );
  }
}

class LargeDashboardChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = KalogkitColors.secondaryMain
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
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
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.15, size.height * 0.75, size.width * 0.3, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.15, size.width * 0.6, size.height * 0.35)
      ..quadraticBezierTo(size.width * 0.75, size.height * 0.55, size.width * 0.85, size.height * 0.2)
      ..lineTo(size.width, size.height * 0.05);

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
