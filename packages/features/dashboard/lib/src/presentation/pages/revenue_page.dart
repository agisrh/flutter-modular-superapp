import 'package:flutter/material.dart';
import 'package:kalogkit/kalogkit.dart';
import 'package:go_router/go_router.dart';

class RevenuePage extends StatelessWidget {
  const RevenuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            KalogkitColors.primaryLight,
            //  Color(0xFFE8E2FF), // Light purple/lavender
            KalogkitColors.grey50,
          ],
          stops: [0.0, 0.6],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Revenue',
            style: KalogkitTypography.h6.copyWith(
              color: KalogkitColors.grey900,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(SolarLinearIcons.altArrowLeft, size: 24),
            color: KalogkitColors.grey900,
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                  height: 32), // Increased spacing so gradient is more visible above the cards
              // Horizontal Scroll Section
              SizedBox(
                height: 240, // Height to fit the card
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  children: [
                    _buildHorizontalCard(
                      title: 'PROGRAM 2026',
                      value: 'Rp 490.076',
                      targetText: 'Target: Rp 2.466.817 Jt',
                      badgeText: '10,9% YoY',
                      isUp: false,
                      progress: 0.199,
                      progressText: '19,9%',
                      icon: SolarLinearIcons.rocket,
                      iconColor: const Color(0xFF9D65C9), // Purple
                    ),
                    const SizedBox(width: 16),
                    _buildHorizontalCard(
                      title: 'REALISASI S/D HARI INI',
                      value: 'Rp 490.076',
                      targetText: 'Target: Rp 1.256.894 Jt',
                      badgeText: '24,4% YoY (vs Q3)',
                      isUp: false,
                      progress: 0.39,
                      progressText: '39,0%',
                      icon: SolarLinearIcons.chart,
                      iconColor: const Color(0xFF45A58A), // Green
                    ),
                    const SizedBox(width: 16),
                    _buildHorizontalCard(
                      title: 'REALISASI BULAN INI',
                      value: 'Rp 15.899',
                      targetText: 'Target: Rp 211.479 Jt',
                      badgeText: '16,1% MoM',
                      isUp: false,
                      progress: 0.075,
                      progressText: '7,5%',
                      icon: SolarLinearIcons.calendar,
                      iconColor: const Color(0xFF5B71C8), // Blue
                    ),
                    const SizedBox(width: 16),
                    _buildHorizontalCard(
                      title: 'REALISASI HARI INI',
                      value: 'Rp 0',
                      targetText: 'Target: Rp 6.822 Jt',
                      badgeText: null,
                      isUp: true,
                      progress: 0.0,
                      progressText: '0,0%',
                      icon: SolarLinearIcons.wallet,
                      iconColor: const Color(0xFFF2B04E), // Yellow
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Placeholder for remaining content to keep page balanced
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Realisasi Lini Bisnis',
                  style: KalogkitTypography.h6.copyWith(
                    color: KalogkitColors.grey900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildGridCard(
                            title: 'Previous close',
                            value: '59',
                            statusText: 'Greed',
                            statusColor: const Color(0xFF22C55E), // Custom green matching the image
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildGridCard(
                            title: '1 week ago',
                            value: '47',
                            statusText: 'Neutral',
                            statusColor: const Color(0xFF637381), // Grey
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGridCard(
                            title: '1 month ago',
                            value: '32',
                            statusText: 'Fear',
                            statusColor: const Color(0xFFFF5630), // Red
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildGridCard(
                            title: '6 months ago',
                            value: '31',
                            statusText: 'Fear',
                            statusColor: const Color(0xFFFF5630), // Red
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGridCard(
                            title: '1 year ago',
                            value: '85',
                            statusText: 'Extreme Greed',
                            statusColor: const Color(0xFF22C55E), // Green
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildGridCard(
                            title: 'All time',
                            value: '92',
                            statusText: 'Extreme Greed',
                            statusColor: const Color(0xFF22C55E), // Green
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalCard({
    required String title,
    required String value,
    required String targetText,
    required String? badgeText,
    required bool isUp,
    required double progress,
    required String progressText,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      width: 320, // Fixed width for horizontal scrolling
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: KalogkitColors.grey900.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: KalogkitTypography.subtitle2.copyWith(
                    color: KalogkitColors.grey600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Main Value + Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: KalogkitTypography.h4.copyWith(
                  color: KalogkitColors.grey900,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                        color: isUp ? KalogkitColors.successMain : KalogkitColors.errorMain,
                        size: 20,
                      ),
                      Text(
                        badgeText,
                        style: KalogkitTypography.caption.copyWith(
                          color: isUp ? KalogkitColors.successMain : KalogkitColors.errorMain,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),

          // Compared To text
          Text(
            targetText,
            style: KalogkitTypography.caption.copyWith(
              color: KalogkitColors.grey500,
            ),
          ),

          const Spacer(),

          // Bottom Progress Box (Light Background)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: KalogkitColors.grey100, // Light background for inner box
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pencapaian',
                      style: KalogkitTypography.caption.copyWith(
                        color: KalogkitColors.grey800,
                      ),
                    ),
                    Text(
                      progressText,
                      style: KalogkitTypography.subtitle2.copyWith(
                        color: KalogkitColors.grey900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: KalogkitColors.grey300,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(iconColor), // Match line color to icon
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCard({
    required String title,
    required String value,
    required String statusText,
    required Color statusColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KalogkitColors.grey200),
        boxShadow: [
          BoxShadow(
            color: KalogkitColors.grey900.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: KalogkitTypography.caption.copyWith(
              color: KalogkitColors.grey500,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: KalogkitTypography.h4.copyWith(
              color: KalogkitColors.grey900,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  border: Border.all(color: statusColor, width: 2.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                statusText,
                style: KalogkitTypography.caption.copyWith(
                  color: KalogkitColors.grey900,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
