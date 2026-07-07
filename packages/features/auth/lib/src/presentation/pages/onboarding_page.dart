import 'package:flutter/material.dart';
import 'package:kalogkit/kalogkit.dart';
import '../widgets/onboarding_data.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import 'package:core_storage/core_storage.dart';
import '../widgets/onboarding_illustration_frame.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OnboardingData(
        title: 'Satu Platform,\nSeluruh Aktivitas',
        subtitle:
            'Mulai dari presensi di lokasi kerja, pengelolaan tugas harian, hingga koordinasi tim kini terintegrasi dalam satu platform untuk efisiensi kerja Anda.',
        illustration: const OnboardingIllustrationPresensi(),
      ),
      OnboardingData(
        title: 'Kemudahan Layanan\nAdministrasi Kerja',
        subtitle:
            'Ajukan cuti, tinjau persetujuan dinas jalan, hingga akses dokumen internal kapan saja langsung dari perangkat Anda melalui proses yang lebih praktis.',
        illustration: const OnboardingIllustrationApproval(),
      ),
      OnboardingData(
        title: 'Pantau Performa\nSecara Real-Time',
        subtitle:
            'Dapatkan visualisasi data volume angkutan, pergerakan distribusi, serta kinerja operasional tim secara instan demi mendukung keputusan terbaik.',
        illustration: const OnboardingIllustrationDashboard(),
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              KalogkitColors.primaryLighter,
              Colors.white,
            ],
            stops: [0.0, 0.45],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemCount: pages.length,
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: KalogkitTypography.h2.copyWith(
                              fontSize: 28,
                              color: KalogkitColors.grey900,
                              height: 1.25,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            page.subtitle,
                            textAlign: TextAlign.center,
                            style: KalogkitTypography.body1.copyWith(
                              fontSize: 15,
                              color: KalogkitColors.grey600,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: page.illustration,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Page Indicator Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        pages.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentIndex == index
                                ? KalogkitColors.secondaryMain
                                : KalogkitColors.grey300,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Skip Button
                    GestureDetector(
                      onTap: () {
                        GetIt.instance<AppStorage>().hasSeenOnboarding = true;
                        context.go('/login');
                      },
                      child: Text(
                        'Lewati',
                        style: KalogkitTypography.subtitle1.copyWith(
                          color: KalogkitColors.grey900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Next / Get Started Button
                    KalogkitButton(
                      label: _currentIndex == pages.length - 1 ? 'Mulai' : 'Selanjutnya',
                      color: KalogkitButtonColor.secondary,
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                      height: 50,
                      elevation: 0,
                      fullWidth: true,
                      onPressed: () {
                        if (_currentIndex < pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          GetIt.instance<AppStorage>().hasSeenOnboarding = true;
                          context.go('/login');
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
