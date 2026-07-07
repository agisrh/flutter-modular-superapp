import 'package:flutter/material.dart';
import 'package:kalogkit/kalogkit.dart';
import 'package:go_router/go_router.dart';

class EssPage extends StatelessWidget {
  const EssPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Employee Self Service',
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
            // Header Welcome Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [KalogkitColors.primaryMain, KalogkitColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: KalogkitColors.primaryMain.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo Kalogers,',
                    style: KalogkitTypography.h5.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kelola absensi, cuti, dan administrasi kerja Anda di sini.',
                    style: KalogkitTypography.body2.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Section Title
            Text(
              'Layanan Kepegawaian',
              style: KalogkitTypography.h5.copyWith(color: KalogkitColors.grey900),
            ),
            const SizedBox(height: 16),

            // Grid menu of HRIS actions
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                _buildMenuCard(
                  icon: SolarLinearIcons.calendarAdd,
                  title: 'Presensi Harian',
                  subtitle: 'Check-in & out stasiun',
                  color: KalogkitColors.primaryMain,
                ),
                _buildMenuCard(
                  icon: SolarLinearIcons.calendarAdd,
                  title: 'Ajukan Cuti',
                  subtitle: 'Form cuti & izin dinas',
                  color: KalogkitColors.secondaryMain,
                ),
                _buildMenuCard(
                  icon: SolarLinearIcons.archive,
                  title: 'Riwayat Kerja',
                  subtitle: 'Log aktivitas & shift',
                  color: KalogkitColors.infoMain,
                ),
                _buildMenuCard(
                  icon: SolarLinearIcons.shieldKeyhole,
                  title: 'Persetujuan',
                  subtitle: 'Kelola persetujuan tim',
                  color: KalogkitColors.successMain,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: KalogkitTypography.subtitle2.copyWith(color: KalogkitColors.grey900),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: KalogkitTypography.caption.copyWith(color: KalogkitColors.grey500),
          ),
        ],
      ),
    );
  }
}
