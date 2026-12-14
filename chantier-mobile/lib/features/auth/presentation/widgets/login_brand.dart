import 'dart:math' as math;

import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/theme/app_theme.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Marque de l'ecran de connexion, sur fond noir : logo, nom et devise du metier.
/// [expanded] : panneau lateral (tablette, telephone couche) ; sinon bandeau compact.
class LoginBrand extends StatelessWidget {
  const LoginBrand({this.expanded = false, super.key});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = Text(
      l10n.appName.toUpperCase(),
      style: (expanded ? text.displaySmall : text.headlineSmall)?.copyWith(
        color: AppColors.onPrimary,
        fontWeight: FontWeight.w800,
      ),
    );
    final motto = Text(
      l10n.loginMotto,
      style: (expanded ? text.titleLarge : text.bodyMedium)?.copyWith(
        color: expanded ? AppColors.onPrimary : AppColors.primaryContainer,
      ),
    );

    if (!expanded) {
      return ColoredBox(
        color: AppColors.primary,
        child: Padding(
          padding: const EdgeInsets.all(
            AppSizes.screenPadding,
          ).copyWith(top: 4),
          child: Row(
            children: [
              const _LogoTile(size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, motto],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight,
            minWidth: constraints.maxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LogoTile(
                      size: math.min(
                        constraints.maxWidth * 0.55,
                        constraints.maxHeight * 0.34,
                      ),
                    ),
                    const SizedBox(height: 16),
                    name,
                  ],
                ),
                Padding(padding: const EdgeInsets.only(top: 24), child: motto),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo pose sur une pastille blanche : lisible sur le noir.
class _LogoTile extends StatelessWidget {
  const _LogoTile({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.06),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.radius),
    ),
    child: Image.asset('assets/logo-512.png', excludeFromSemantics: true),
  );
}

/// Metre ruban gradue (decor) entre la marque et le formulaire : il se deroule une fois.
/// Les graduations sont tournees vers le formulaire.
class TapeMeasure extends StatelessWidget {
  const TapeMeasure({this.axis = Axis.horizontal, super.key});

  final Axis axis;

  static const double _thickness = 28;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: axis == Axis.horizontal ? double.infinity : 36,
        height: axis == Axis.horizontal ? _thickness : double.infinity,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: still ? Duration.zero : const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) => CustomPaint(
            painter: _TapePainter(
              axis: axis,
              direction: Directionality.of(context),
              progress: progress,
            ),
          ),
        ),
      ),
    );
  }
}

class _TapePainter extends CustomPainter {
  const _TapePainter({
    required this.axis,
    required this.direction,
    required this.progress,
  });

  final Axis axis;
  final TextDirection direction;
  final double progress;

  static const double _step = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final horizontal = axis == Axis.horizontal;
    final rtl = direction == TextDirection.rtl;
    final length = horizontal ? size.width : size.height;
    final visible = length * progress;

    // Horizontal : depart du cote « debut » de la lecture. Vertical : depart en haut.
    canvas.clipRect(
      horizontal
          ? Rect.fromLTWH(
              rtl ? size.width - visible : 0,
              0,
              visible,
              size.height,
            )
          : Rect.fromLTWH(0, 0, size.width, visible),
    );
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.accent);

    final ink = Paint()..color = AppColors.onAccent;
    for (var i = 0; i * _step < length; i++) {
      final major = i % 5 == 0;
      final tick = major ? 12.0 : 6.0;
      final width = major ? 2.0 : 1.0;
      final at = i * _step;
      final Rect rect;
      if (horizontal) {
        final x = rtl ? size.width - at - width : at;
        rect = Rect.fromLTWH(x, size.height - tick, width, tick);
      } else {
        rect = Rect.fromLTWH(rtl ? 0 : size.width - tick, at, tick, width);
      }
      canvas.drawRect(rect, ink);
      if (major) _paintNumber(canvas, size, at, i ~/ 5 * 10);
    }
  }

  void _paintNumber(Canvas canvas, Size size, double at, int value) {
    final number = TextPainter(
      text: TextSpan(
        text: '$value',
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 11,
          height: 1,
          fontWeight: FontWeight.w700,
          color: AppColors.onAccent,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final rtl = direction == TextDirection.rtl;
    final Offset offset;
    if (axis == Axis.horizontal) {
      offset = Offset(rtl ? size.width - at - 4 - number.width : at + 4, 3);
    } else {
      offset = Offset(rtl ? size.width - number.width - 4 : 4, at + 4);
    }
    number
      ..paint(canvas, offset)
      ..dispose();
  }

  @override
  bool shouldRepaint(_TapePainter old) =>
      old.axis != axis ||
      old.direction != direction ||
      old.progress != progress;
}
