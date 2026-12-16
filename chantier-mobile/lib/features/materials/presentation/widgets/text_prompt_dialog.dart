import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Boite de dialogue : un texte libre obligatoire (renvoi d'une depense corrigee, annulation
/// d'une restitution). Le controleur est possede par l'etat du dialogue lui-meme (jamais par
/// l'appelant) : sa destruction suit le vrai demontage de l'element, jamais une attente fixe,
/// pour ne pas courir apres l'animation de fermeture.
Future<String?> showTextPromptDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String confirmLabel,
  int? maxLength,
}) => showDialog<String>(
  context: context,
  builder: (dialogContext) => _TextPromptDialog(
    title: title,
    hint: hint,
    confirmLabel: confirmLabel,
    maxLength: maxLength,
  ),
);

class _TextPromptDialog extends StatefulWidget {
  const _TextPromptDialog({
    required this.title,
    required this.hint,
    required this.confirmLabel,
    this.maxLength,
  });

  final String title;
  final String hint;
  final String confirmLabel;
  final int? maxLength;

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        maxLength: widget.maxLength,
        decoration: InputDecoration(hintText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isEmpty) return;
            Navigator.of(context).pop(text);
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
