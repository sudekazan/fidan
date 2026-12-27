import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/router.dart';
import '../../core/settings/settings.dart';
import '../../core/layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import 'onboarding.dart';
import 'onboarding_scene.dart';

/// İlk açılıştaki 3 tanıtım sayfası (EK D 1). Kayıt ya da izin istenmez.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pages = 3;
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await markOnboardingDone(ref.read(sharedPreferencesProvider));
    Analytics.send(Signal.onboardingCompleted);
    if (mounted) context.go(AppRoutes.focus);
  }

  void _next() {
    if (_page == _pages - 1) {
      _finish();
      return;
    }
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);
    if (duration == Duration.zero) {
      _controller.jumpToPage(_page + 1);
    } else {
      _controller.nextPage(duration: duration, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final titles = [l.onboardingTitle1, l.onboardingTitle2, l.onboardingTitle3];
    final bodies = [l.onboardingBody1, l.onboardingBody2, l.onboardingBody3];
    final last = _page == _pages - 1;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s,
                  AppSpacing.s,
                  0,
                ),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(l.onboardingSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _Page(
                  index: i,
                  active: i == _page,
                  title: titles[i],
                  body: bodies[i],
                ),
              ),
            ),
            Semantics(
              label: l.onboardingPage(_page + 1, _pages),
              excludeSemantics: true,
              child: _Dots(count: _pages, active: _page),
            ),
            Padding(
              padding: context.pagePadding(
                top: AppSpacing.xl,
                bottom: AppSpacing.l,
                fullScreen: true,
              ),
              child: FilledButton(
                onPressed: _next,
                child: Text(last ? l.onboardingStart : l.onboardingNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.index,
    required this.active,
    required this.title,
    required this.body,
  });

  final int index;
  final bool active;
  final String title;
  final String body;

  static const _textWidth = 420.0;
  static const _minScene = 120.0;

  /// Metin sığsın diye resme kalan yükseklik. Yazı büyükse resim küçülür;
  /// o da yetmezse sayfa kayar.
  double _sceneHeight(BuildContext context, BoxConstraints box) {
    final width = math.min(box.maxWidth - 2 * AppSpacing.screen, _textWidth);
    double heightOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textAlign: TextAlign.center,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: width);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final text =
        heightOf(title, AppTypography.display) +
        heightOf(body, AppTypography.bodyLarge) +
        AppSpacing.xxl +
        AppSpacing.m;
    // Son satır sayfa noktalarına yapışmasın.
    final left = box.maxHeight - text - AppSpacing.l;
    return math.max(_minScene, math.min(left, box.maxHeight * 0.62));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 350,
                  maxHeight: _sceneHeight(context, box),
                ),
                child: ExcludeSemantics(
                  child: OnboardingScene(page: index, active: active),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _textWidth),
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppTypography.display.copyWith(color: c.text),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyLarge.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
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

// Sayfa noktaları: etkin olan 22×8 yeşil hap.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: duration,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == active ? c.primary : c.line,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
