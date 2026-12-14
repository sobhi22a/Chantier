import 'dart:async';

import 'package:chantier_mobile/core/l10n/locale_cubit.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Petit choix de la langue sur le fond noir de la connexion (CA-001.8, CA-014.1 : 2 gestes).
/// La pastille visible fait 40 dp ; la zone tactile en fait 56 (gants).
class LoginLanguageMenu extends StatelessWidget {
  const LoginLanguageMenu({super.key});

  static const double _tapHeight = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final current = context.watch<LocaleCubit>().state.languageCode;
    final languages = {
      LocaleCubit.french: l10n.languageFrench,
      LocaleCubit.arabic: l10n.languageArabic,
    };
    final radius = BorderRadius.circular(AppSizes.radius);

    return MenuAnchor(
      menuChildren: [
        for (final language in languages.entries)
          MenuItemButton(
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(176, _tapHeight),
              textStyle: text.bodyLarge,
            ),
            // La coche double la position : l'information ne tient pas a la couleur.
            leadingIcon: Opacity(
              opacity: language.key == current ? 1 : 0,
              child: const Icon(Icons.check),
            ),
            onPressed: () => unawaited(
              context.read<LocaleCubit>().setLanguage(language.key),
            ),
            child: Text(language.value),
          ),
      ],
      builder: (context, menu, _) => Tooltip(
        message: l10n.languageLabel,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => menu.isOpen ? menu.close() : menu.open(),
            borderRadius: radius,
            focusColor: AppColors.onPrimary.withValues(alpha: 0.24),
            splashColor: AppColors.onPrimary.withValues(alpha: 0.16),
            child: SizedBox(
              height: _tapHeight,
              child: Center(
                widthFactor: 1,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.steel,
                      width: AppSizes.borderWidth,
                    ),
                    borderRadius: radius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.language,
                        size: 20,
                        color: AppColors.onPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        languages[current] ?? l10n.languageFrench,
                        style: text.labelMedium?.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.onPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
