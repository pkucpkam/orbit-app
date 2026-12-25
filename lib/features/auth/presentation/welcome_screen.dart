import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/features/auth/presentation/auth_sheet.dart';

typedef _Slide = ({
  IconData icon,
  double progress,
  String title,
  String description,
});

const List<_Slide> _slides = <_Slide>[
  (
    icon: Icons.bolt_rounded,
    progress: 0.25,
    title: AppStrings.welcomeSlide1Title,
    description: AppStrings.welcomeSlide1Description,
  ),
  (
    icon: Icons.pie_chart_outline_rounded,
    progress: 0.5,
    title: AppStrings.welcomeSlide2Title,
    description: AppStrings.welcomeSlide2Description,
  ),
  (
    icon: Icons.savings_outlined,
    progress: 0.75,
    title: AppStrings.welcomeSlide3Title,
    description: AppStrings.welcomeSlide3Description,
  ),
];

/// Màn đầu tiên khi chưa đăng nhập: ba slide giới thiệu và nút bắt đầu.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _currentSlide = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const SizedBox(height: AppTokens.space24),
            const Text(AppStrings.appName, style: AppTextStyles.screenTitle),
            Expanded(
              child: PageView.builder(
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentSlide = index),
                itemBuilder: (context, index) => _SlideView(_slides[index]),
              ),
            ),
            PageDots(count: _slides.length, current: _currentSlide),
            Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: PillButton(
                label: AppStrings.getStarted,
                fullWidth: true,
                onPressed: () => showAppSheet<void>(context, const AuthSheet()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView(this.slide);

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space32),
        child: Column(
          children: <Widget>[
            OrbitProgressRing(
              progress: slide.progress,
              size: 180.0,
              strokeWidth: 9.0,
              child: Icon(slide.icon, size: 64.0, color: AppTokens.inkBlack),
            ),
            const SizedBox(height: AppTokens.space48),
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: AppTextStyles.screenTitle,
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              slide.description,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(fontSize: 15.0),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dãy chấm chỉ vị trí trang.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            width: index == current ? 24.0 : 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              color: index == current
                  ? AppTokens.signalOrange
                  : AppTokens.dustTaupe,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            ),
          ),
      ],
    );
  }
}
