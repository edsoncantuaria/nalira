import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';

/// The edition rule: a thick headline rule over a thin one, with the
/// marker tab. This is Verla's form — it appears on the landing, on my
/// edition and on mobile.
class EditionRule extends StatelessWidget {
  const EditionRule({super.key, this.dark = false, this.marker});

  final bool dark;
  final String? marker;

  @override
  Widget build(BuildContext context) {
    final thick = dark ? VerlaColors.creme : VerlaColors.tinta;
    final thin = dark ? VerlaColors.mostardaViva : VerlaColors.acento;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: dark ? 5 : 3, color: thick),
        const SizedBox(height: 3),
        Container(height: 1.5, color: thin),
        if (marker != null) ...[
          const SizedBox(height: 8),
          MarkerTab(label: marker!, dark: dark),
        ],
      ],
    );
  }
}

/// The marker tab that labels my edition, a section or a state.
class MarkerTab extends StatelessWidget {
  const MarkerTab({super.key, required this.label, this.dark = false, this.icon});

  final String label;
  final bool dark;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IntrinsicWidth(
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: dark ? VerlaColors.mostardaViva : Colors.transparent,
        border: dark ? null : Border.all(color: VerlaColors.linha),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!dark) ...[
            Container(width: 3, height: 14, color: VerlaColors.acento),
            const SizedBox(width: 7),
          ],
          if (icon != null) ...[
            Icon(icon, size: 14,
                color: dark ? VerlaColors.campoProfundo : VerlaColors.acento),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: dark ? VerlaColors.campoProfundo : VerlaColors.tinta,
            ),
            ),
          ),
        ],
      ),
      ),
      ),
    );
  }
}

class VerlaField extends StatelessWidget {
  const VerlaField({
    super.key,
    required this.controller,
    required this.label,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool obscure;
  final TextInputType? keyboardType;
  final List<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      onSubmitted: onSubmitted,
      style: const TextStyle(fontSize: 15.5, color: VerlaColors.tinta),
      decoration: InputDecoration(labelText: label),
    );
  }
}

/// Own toast: a marker bar over the content, never the platform snackbar.
void showToast(BuildContext context, String message, {bool error = false}) {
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: error ? VerlaColors.erro : const Color(0xFF1F2226),
            borderRadius: BorderRadius.circular(7),
            border: const Border(
              left: BorderSide(color: VerlaColors.mostardaViva, width: 5),
            ),
          ),
          child: Row(
            children: [
              Icon(error ? Icons.error_outline : Icons.check_circle_outline,
                  color: VerlaColors.creme, size: 19),
              const SizedBox(width: 10),
              Expanded(
                child: Text(message,
                    style: const TextStyle(
                        color: VerlaColors.creme,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future<void>.delayed(const Duration(seconds: 4), entry.remove);
}

/// Own confirmation modal with the edition rule on top.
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
    barrierColor: VerlaColors.campoProfundo.withValues(alpha: 0.55),
    builder: (context) => Dialog(
      backgroundColor: VerlaColors.superficie,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EditionRule(),
              const SizedBox(height: 16),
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
                            backgroundColor: VerlaColors.erro)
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
    backgroundColor: VerlaColors.superficie,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EditionRule(),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      minTileHeight: 52,
                      leading: option.icon == null
                          ? null
                          : Icon(option.icon, color: VerlaColors.acento),
                      title: Text(option.label,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15.5)),
                      trailing: option.value == current
                          ? const Icon(Icons.check, color: VerlaColors.acento)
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

/// Photo with a dignified empty state: the initial letter on the marker.
class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar({
    super.key,
    required this.photo,
    required this.name,
    this.size = 44,
    this.radius = 7,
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
            color: const Color(0xFF2A2D31),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Text(
            name.isEmpty ? 'V' : name.characters.first.toUpperCase(),
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: size * 0.42,
            ),
          ),
        );
    if (photo.isEmpty) return fallback();
    final image = photo.startsWith('data:')
        ? Image.memory(base64Decode(photo.split(',').last),
            width: size, height: size, fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback())
        : Image.network(photo,
            width: size, height: size, fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback());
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
      source: ImageSource.gallery, maxWidth: 512, maxHeight: 512,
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
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14.5)),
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
