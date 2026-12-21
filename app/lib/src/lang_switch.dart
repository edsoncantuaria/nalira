import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';
import 'widgets.dart';

/// Language choice with the flag of each language: a compact button
/// (flag + code) opening my own sheet with the three options.
class LangSwitch extends StatelessWidget {
  const LangSwitch({
    super.key,
    required this.localeCode,
    required this.label,
    required this.onChanged,
    this.onField = false,
  });

  final String localeCode;
  final String label;
  final Future<void> Function(String code) onChanged;
  final bool onField;

  static const _options = [
    (
      code: 'pt-BR',
      short: 'PT',
      name: 'Português',
      aria: 'Português (Brasil)',
      asset: 'assets/flags/br.svg',
    ),
    (
      code: 'en',
      short: 'EN',
      name: 'English',
      aria: 'English (United States)',
      asset: 'assets/flags/us.svg',
    ),
    (
      code: 'es',
      short: 'ES',
      name: 'Español',
      aria: 'Español (España)',
      asset: 'assets/flags/es.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _options.firstWhere(
      (o) => o.code == localeCode,
      orElse: () => _options.first,
    );
    return Semantics(
      button: true,
      label: '$label: ${current.aria}',
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          foregroundColor: onField ? NaliraColors.leitura : NaliraColors.tinta,
          side: BorderSide(
              color: onField
                  ? NaliraColors.leitura.withValues(alpha: 0.5)
                  : const Color(0xFFC9D1D9)),
        ),
        onPressed: () async {
          final picked = await showModalBottomSheet<String>(
            context: context,
            backgroundColor: NaliraColors.superficie,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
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
                    Text(
                      label,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final option in _options)
                      ListTile(
                        minTileHeight: 44,
                        contentPadding: EdgeInsets.zero,
                        leading: FlagIcon(asset: option.asset),
                        title: Text(
                          option.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          option.short,
                          style: const TextStyle(
                            color: NaliraColors.tintaSecundaria,
                            fontSize: 12,
                          ),
                        ),
                        trailing: option.code == localeCode
                            ? const Icon(Icons.check, color: NaliraColors.acento)
                            : null,
                        selected: option.code == localeCode,
                        onTap: () => Navigator.pop(context, option.code),
                      ),
                  ],
                ),
              ),
            ),
          );
          if (picked != null) await onChanged(picked);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FlagIcon(asset: current.asset),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                current.short,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.expand_more,
              size: 16,
              color: onField ? NaliraColors.leitura : NaliraColors.tintaSecundaria,
            ),
          ],
        ),
      ),
    );
  }
}

/// One flag at selector size: 20x15, thin neutral border, 2px radius.
class FlagIcon extends StatelessWidget {
  const FlagIcon({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFC9D1D9)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SvgPicture.asset(
          asset,
          width: 20,
          height: 15,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
