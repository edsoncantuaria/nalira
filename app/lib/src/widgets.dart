import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';

/// The section marker: a 6px editorial-red square with a small-caps label.
/// No double rule, no newspaper filete.
class EditionRule extends StatelessWidget {
  const EditionRule({super.key, this.marker, this.onField = false});

  final String? marker;
  final bool onField;

  @override
  Widget build(BuildContext context) {
    if (marker == null)
      return Container(
        height: 1,
        color: onField ? NaliraColors.indigoLinha : NaliraColors.linha,
      );
    return MarkerTab(label: marker!, onField: onField);
  }
}

/// The plain label that names my edition, a section or a state: a small
/// red square followed by small caps in the interface font.
class MarkerTab extends StatelessWidget {
  const MarkerTab({
    super.key,
    required this.label,
    this.icon,
    this.onField = false,
    this.color,
  });

  final String label;
  final IconData? icon;
  final bool onField;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final mark = color ?? (onField ? NaliraColors.acento : NaliraColors.acento);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: mark,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
        const SizedBox(width: 8),
        if (icon != null) ...[
          Icon(
            icon,
            size: 15,
            color: onField
                ? NaliraColors.indigoTexto
                : NaliraColors.tintaSecundaria,
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Mulish',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
              color: onField
                  ? NaliraColors.indigoTexto
                  : NaliraColors.tintaSecundaria,
            ),
          ),
        ),
      ],
    );
  }
}

/// Small-caps label over the indigo column (sources/pastas navigation).
class ColumnLabel extends StatelessWidget {
  const ColumnLabel({
    super.key,
    required this.label,
    this.icon,
    this.action,
    this.actionLabel,
    this.onAction,
  });

  final String label;
  final IconData? icon;
  final IconData? action;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: MarkerTab(label: label, icon: icon, onField: true),
        ),
        if (action != null && onAction != null)
          IconButton(
            tooltip: actionLabel ?? '',
            visualDensity: VisualDensity.compact,
            icon: Icon(action, size: 16, color: NaliraColors.indigoTexto),
            onPressed: onAction,
          ),
      ],
    );
  }
}

class NaliraField extends StatelessWidget {
  const NaliraField({
    super.key,
    required this.controller,
    required this.label,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.onSubmitted,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final bool obscure;
  final TextInputType? keyboardType;
  final List<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        fontFamily: 'Mulish',
        fontSize: 14,
        color: NaliraColors.tinta,
      ),
      decoration: InputDecoration(labelText: label, errorText: errorText),
    );
  }
}

/// Own toast: a plain surface with the red marker bar on the left and an
/// optional action (undo). Never the platform snackbar.
void showToast(
  BuildContext context,
  String message, {
  bool error = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16,
      right: 16,
      bottom: 96,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            color: NaliraColors.tinta,
            borderRadius: BorderRadius.circular(6),
            border: Border(
              left: BorderSide(
                color: error ? NaliraColors.erro : NaliraColors.acento,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                error ? Icons.error_outline : Icons.check_circle_outline,
                color: error
                    ? const Color(0xFFF2A493)
                    : const Color(0xFFE7C9C1),
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: NaliraColors.leitura,
                    fontFamily: 'Mulish',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFF2A493),
                    minimumSize: const Size(0, 36),
                  ),
                  onPressed: () {
                    entry.remove();
                    onAction();
                  },
                  child: Text(actionLabel),
                ),
                const SizedBox(width: 4),
              ],
            ],
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future<void>.delayed(const Duration(seconds: 5), () {
    if (entry.mounted) entry.remove();
  });
}

/// Own confirmation modal.
Future<bool> confirmModal(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: NaliraColors.leitura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MarkerTab(label: l10n.naliraConfirm, icon: Icons.help_outline),
              const SizedBox(height: 14),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(body, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: destructive
                        ? FilledButton.styleFrom(
                            backgroundColor: NaliraColors.erro,
                          )
                        : null,
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(confirmLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Own option picker sheet (hour, installments, provider, language).
Future<T?> pickOption<T>(
  BuildContext context, {
  required String title,
  required List<({T value, String label, IconData? icon})> options,
  T? current,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: NaliraColors.leitura,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      minTileHeight: 44,
                      leading: option.icon == null
                          ? null
                          : Icon(
                              option.icon,
                              color: NaliraColors.tintaSecundaria,
                              size: 20,
                            ),
                      title: Text(
                        option.label,
                        style: const TextStyle(
                          fontFamily: 'Mulish',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      trailing: option.value == current
                          ? const Icon(Icons.check, color: NaliraColors.acento)
                          : null,
                      onTap: () => Navigator.pop(context, option.value),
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

/// Photo with a dignified empty state: the initial letter on the tint.
class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar({
    super.key,
    required this.photo,
    required this.name,
    this.size = 44,
    this.radius = 6,
  });

  final String photo;
  final String name;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: NaliraColors.indigo.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        name.isEmpty ? 'V' : name.characters.first.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Lora',
          color: NaliraColors.indigo,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.42,
        ),
      ),
    );
    if (photo.isEmpty) return fallback();
    final image = photo.startsWith('data:')
        ? Image.memory(
            base64Decode(photo.split(',').last),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback(),
          )
        : Image.network(
            photo,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback(),
          );
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}

/// Own photo field: preview, change and remove, in the product identity.
class PhotoField extends StatelessWidget {
  const PhotoField({
    super.key,
    required this.photo,
    required this.name,
    required this.label,
    required this.onChanged,
  });

  final String photo;
  final String name;
  final String label;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 82,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final mime = file.name.toLowerCase().endsWith('.png')
        ? 'image/png'
        : 'image/jpeg';
    onChanged('data:$mime;base64,${base64Encode(bytes)}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        PhotoAvatar(photo: photo, name: name, size: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Mulish',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _pick(context),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: Text(l10n.changePhoto),
                  ),
                  if (photo.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => onChanged(''),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(l10n.removePhoto),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
