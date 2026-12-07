import 'package:breaking_news/layout/news_app/news_layout.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// SharedPreferences key tracking whether the user finished onboarding.
const String onboardingDoneKey = 'onboarding_done';

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.stepLabel,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String stepLabel;
  final IconData icon;
  final String title;
  final String description;
}

/// Three-page Arabic RTL onboarding flow styled in the Dlwaqti identity.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.onFinished,
  });

  final VoidCallback? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      stepLabel: '01',
      icon: Icons.newspaper_rounded,
      title: 'أخبار مصر أولاً',
      description: 'تابع أحدث العناوين والأخبار المصرية لحظة بلحظة.',
    ),
    _OnboardingPageData(
      stepLabel: '02',
      icon: Icons.public_rounded,
      title: 'العالم العربي وما بعده',
      description: 'تغطية شاملة لأخبار العالم العربي وأبرز العناوين العالمية.',
    ),
    _OnboardingPageData(
      stepLabel: '03',
      icon: Icons.bookmark_added_outlined,
      title: 'احفظ وشارك',
      description: 'احفظ المقالات لقراءتها لاحقاً وشاركها مع من تحب بسهولة.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await CacheHelper.putBoolean(key: onboardingDoneKey, value: true);
    if (!mounted) return;
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const NewsScreen(),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'أخبار ',
                          style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                        ),
                        TextSpan(
                          text: 'دلوقتي',
                          style: DlwaqtiTextStyles.wordmark(
                            color: palette.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'تخطي',
                      style: DlwaqtiTextStyles.boldLabel(color: palette.muted),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 152,
                          height: 152,
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: palette.border,
                              width: 1.5,
                            ),
                            boxShadow: palette.softShadow,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: 14,
                                right: 16,
                                child: Text(
                                  page.stepLabel,
                                  style: DlwaqtiTextStyles.boldLabel(
                                    color: palette.amber,
                                  ),
                                ),
                              ),
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color:
                                      palette.primary.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  page.icon,
                                  size: 36,
                                  color: palette.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: DlwaqtiTextStyles.articleDetailTitle(
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          page.description,
                          textAlign: TextAlign.center,
                          style: DlwaqtiTextStyles.body(color: palette.muted),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? palette.primary : palette.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      child: Text(isLastPage ? 'ابدأ الآن' : 'التالي'),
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
}
