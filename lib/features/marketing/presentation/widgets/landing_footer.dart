import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../marketing_tokens.dart';

const _contactEmail = 'info@frshnearby.com';

/// Opens a section of the home page. The extra value changes on every tap, so
/// the page scrolls there again even when the address already names the section.
void openLandingSection(BuildContext context, String section) => context.go(
  '${AppRoutes.home}?section=$section',
  extra: DateTime.now().microsecondsSinceEpoch,
);

/// The Terms and Conditions are a plain page in the website's `web` folder.
Uri landingTermsUri() =>
    (kIsWeb ? Uri.base : Uri.parse('https://frshnearby.com/')).resolve(
      '/terms.html',
    );

class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key, this.compact = false});

  final bool compact;

  /// Narrower than this, the two lists of links go under the logo block.
  static const _threeColumnWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = compact ? 8.0 : 24.0;

    final brand = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: LandingColors.paper,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Image.asset(
            'assets/images/logo/frshnearby.png',
            height: compact ? 30 : 42,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: spacing),
        Text(
          l10n.landingFooterTagline,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: LandingColors.paper,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        SizedBox(height: spacing),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _SocialLink(
              label: 'LinkedIn',
              url: String.fromEnvironment(
                'LINKEDIN_URL',
                defaultValue:
                    'https://www.linkedin.com/company/frsh-nearby/posts/?feedView=all',
              ),
              icon: Text(
                'in',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: LandingColors.paper,
                ),
              ),
            ),
            _SocialLink(
              label: 'Instagram',
              url: const String.fromEnvironment(
                'INSTAGRAM_URL',
                defaultValue:
                    'https://www.instagram.com/frshnearby?stkn=MWQwMmx4YWtkNmwxMg==',
              ),
              icon: SvgPicture.string(
                '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="5" fill="none" stroke="#F7F8F1" stroke-width="2"/><circle cx="12" cy="12" r="4" fill="none" stroke="#F7F8F1" stroke-width="2"/><circle cx="17.5" cy="6.5" r="1" fill="#F7F8F1"/></svg>',
                width: 24,
                height: 24,
              ),
            ),
            const _SocialLink(
              label: 'Facebook',
              url: String.fromEnvironment(
                'FACEBOOK_URL',
                defaultValue:
                    'https://www.facebook.com/profile.php?id=61591776766599',
              ),
              icon: Icon(Icons.facebook, color: LandingColors.paper, size: 26),
            ),
          ],
        ),
        SizedBox(height: compact ? 0 : spacing),
        TextButton(
          onPressed: () => launchUrl(Uri.parse('mailto:$_contactEmail')),
          style: TextButton.styleFrom(foregroundColor: LandingColors.paper),
          child: const Text(_contactEmail),
        ),
      ],
    );

    final sections = _FooterColumn(
      children: [
        for (final (label, section) in [
          (l10n.landingMissionTitle, 'mission'),
          (l10n.landingApplicationTitle, 'application'),
          (l10n.landingNavAbout, 'about'),
          (l10n.landingNavInterested, 'interested'),
        ])
          _FooterLink(
            label: label,
            onTap: () => openLandingSection(context, section),
          ),
      ],
    );

    final help = _FooterColumn(
      children: [
        _FooterLink(
          label: l10n.supportPrivacyTitle,
          onTap: () => context.push(AppRoutes.privacyPolicy),
        ),
        _FooterLink(
          label: l10n.landingNavSupport,
          onTap: () => context.push(AppRoutes.support),
        ),
        _FooterLink(
          label: l10n.supportTermsTitle,
          onTap: () => launchUrl(landingTermsUri(), webOnlyWindowName: '_self'),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      color: LandingColors.deepGreen,
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: compact ? 18 : 48,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1124),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth >= _threeColumnWidth
                  ? Row(
                      // The two lists of links start on the same line.
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: brand,
                          ),
                        ),
                        Expanded(child: Center(child: sections)),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: help,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        brand,
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Center(child: sections)),
                            const SizedBox(width: 12),
                            Expanded(child: Center(child: help)),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: compact ? 14 : spacing),
          Text(
            l10n.landingFooterCopyright,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LandingColors.paper.withValues(alpha: 0.75),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialLink extends StatelessWidget {
  const _SocialLink({
    required this.label,
    required this.url,
    required this.icon,
  });

  final String label;
  final String url;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    final enabled = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    return IconButton(
      tooltip: label,
      onPressed: enabled
          ? () => launchUrl(uri, mode: LaunchMode.externalApplication)
          : null,
      icon: Opacity(opacity: enabled ? 1 : 0.5, child: icon),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  );
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: LandingColors.paper,
      alignment: Alignment.centerLeft,
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}
