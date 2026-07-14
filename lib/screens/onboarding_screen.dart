import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/noa_theme.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  bool _agreedToTerms = false;

  static const _pages = [
    _PageData(
      icon: Icons.waving_hand_rounded,
      iconColor: NoaColors.primary,
      title: 'Meet Noa',
      subtitle:
          'Your AI-powered financial wellness assistant — built to help you understand your money, grow your career, and improve your quality of life.',
    ),
    _PageData(
      icon: Icons.auto_awesome_rounded,
      iconColor: NoaColors.primaryLight,
      title: 'What Noa Can Do',
      subtitle:
          'Break down your paycheck, explain your benefits, spot savings opportunities, coach your career growth, and manage your calendar and email — all in one conversation.',
    ),
    _PageData(
      icon: Icons.shield_rounded,
      iconColor: NoaColors.success,
      title: 'Your Data, Your Control',
      subtitle:
          'Noa uses AI to process your questions. Your conversations are sent to our AI provider for processing. Noa never stores your financial credentials and you can delete your data anytime from Settings.',
    ),
  ];

  void _next() {
    if (_currentPage < _pages.length) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    widget.onComplete();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = _pages.length + 1; // +1 for disclaimer page

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: NoaSpacing.md, top: NoaSpacing.sm),
                child: _currentPage < _pages.length
                    ? TextButton(
                        onPressed: () {
                          _controller.animateToPage(
                            _pages.length,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: Text(
                          'Skip',
                          style: NoaTypography.body.copyWith(
                            color: NoaColors.textTertiary,
                          ),
                        ),
                      )
                    : const SizedBox(height: NoaSpacing.xxl),
              ),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: totalPages,
                onPageChanged: (page) => setState(() => _currentPage = page),
                itemBuilder: (context, index) {
                  if (index < _pages.length) {
                    return _buildInfoPage(_pages[index]);
                  }
                  return _buildDisclaimerPage();
                },
              ),
            ),
            // Dots + button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NoaSpacing.lg, 0, NoaSpacing.lg, NoaSpacing.lg,
              ),
              child: Column(
                children: [
                  // Page dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(totalPages, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: NoaSpacing.xs),
                        width: i == _currentPage ? NoaSpacing.lg : NoaSpacing.sm,
                        height: NoaSpacing.sm,
                        decoration: BoxDecoration(
                          color: i == _currentPage
                              ? NoaColors.primary
                              : NoaColors.border,
                          borderRadius: NoaRadius.fullAll,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: NoaSpacing.lg),
                  // CTA button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _currentPage == _pages.length
                          ? (_agreedToTerms ? _complete : null)
                          : _next,
                      child: Text(
                        _currentPage == _pages.length
                            ? 'Get Started'
                            : 'Continue',
                      ),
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

  Widget _buildInfoPage(_PageData page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NoaSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: page.iconColor.withValues(alpha: 0.1),
              borderRadius: NoaRadius.lgAll,
            ),
            child: Icon(page.icon, size: 40, color: page.iconColor),
          ),
          const SizedBox(height: NoaSpacing.xl),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: NoaTypography.heading.copyWith(fontSize: 26),
          ),
          const SizedBox(height: NoaSpacing.md),
          Text(
            page.subtitle,
            textAlign: TextAlign.center,
            style: NoaTypography.body.copyWith(
              fontSize: 16,
              color: NoaColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NoaSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: NoaColors.warningSurface,
              borderRadius: NoaRadius.lgAll,
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              size: 40,
              color: NoaColors.warning,
            ),
          ),
          const SizedBox(height: NoaSpacing.xl),
          Text(
            'Important Disclaimer',
            textAlign: TextAlign.center,
            style: NoaTypography.heading.copyWith(fontSize: 26),
          ),
          const SizedBox(height: NoaSpacing.md),
          Container(
            padding: const EdgeInsets.all(NoaSpacing.md),
            decoration: BoxDecoration(
              color: NoaColors.surfaceMuted,
              borderRadius: NoaRadius.mdAll,
              border: Border.all(color: NoaColors.border),
            ),
            child: Text(
              'Noa provides general financial wellness information and education. '
              'Noa is not a licensed financial advisor, tax professional, or legal counsel. '
              'Do not make financial decisions based solely on Noa\'s responses.\n\n'
              'For investment decisions, tax strategies, or legal matters, please consult a qualified professional.',
              style: NoaTypography.caption.copyWith(
                fontSize: 14,
                color: NoaColors.textBody,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: NoaSpacing.lg),
          Semantics(
            label: 'I understand this is not financial advice',
            child: InkWell(
              onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
              borderRadius: NoaRadius.smAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: NoaSpacing.sm),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: NoaSpacing.lg,
                      height: NoaSpacing.lg,
                      decoration: BoxDecoration(
                        color: _agreedToTerms
                            ? NoaColors.primary
                            : NoaColors.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _agreedToTerms
                              ? NoaColors.primary
                              : NoaColors.disabled,
                          width: 2,
                        ),
                      ),
                      child: _agreedToTerms
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: NoaSpacing.md * 0.75),
                    Expanded(
                      child: Text(
                        'I understand that Noa is not a financial advisor and does not provide professional financial advice.',
                        style: NoaTypography.caption.copyWith(
                          fontSize: 14,
                          color: NoaColors.textBody,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageData {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _PageData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });
}
