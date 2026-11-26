import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../marketing_tokens.dart';

const _contactEmail = 'info@frshnearby.com';

/// The address of one of the plain pages kept in the website's `web` folder.
Uri landingPageUri(String page, String languageCode) {
  final origin =
      kIsWeb ? Uri.base : Uri.parse('https://frshnearby.com/');
  final uri = origin.resolve('/$page');
  // The privacy policy exists in three languages and opens in the reader's.
  return page == 'privacy.html'
      ? uri.replace(queryParameters: {'lang': languageCode})
      : uri;
}

class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: LandingColors.line, height: 1),
        const SizedBox(height: 26),
        Image.asset(
          'assets/images/logo/frshnearby.png',
          height: 34,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.landingFooterTagline,
          style: const TextStyle(
            color: LandingColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 20,
          runSpacing: 4,
          children: [
            for (final (label, page) in [
              (l10n.landingFooterPrivacy, 'privacy.html'),
              (l10n.landingFooterTerms, 'terms.html'),
              (l10n.landingFooterSupport, 'support.html'),
            ])
              _FooterLink(
                label: label,
                onTap:
                    () => launchUrl(
                      landingPageUri(page, language),
                      webOnlyWindowName: '_self',
                    ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => launchUrl(Uri.parse('mailto:$_contactEmail')),
            child: const Text(
              _contactEmail,
              style: TextStyle(
                color: LandingColors.muted,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: LandingColors.line,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.landingFooterCopyright,
          style: TextStyle(
            color: LandingColors.muted.withValues(alpha: 0.7),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: LandingColors.muted,
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 40),
      alignment: Alignment.centerLeft,
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.underline,
        decorationColor: LandingColors.line,
      ),
    ),
  );
}
