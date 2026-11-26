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

    final explore = _FooterColumn(
      title: l10n.landingFooterExplore,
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
      title: l10n.landingFooterHelp,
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
      // With the inset inside the columns, text sits 18 from a phone's edge.
      padding: EdgeInsets.fromLTRB(
        10,
        compact ? 36 : 56,
        10,
        compact ? 20 : 32,
      ),
      child: Center(
        child: ConstrainedBox(
          // The same width as the page content above.
          constraints: const BoxConstraints(maxWidth: 1140),
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (constraints.maxWidth >= _threeColumnWidth)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(flex: 5, child: _FooterBrand()),
                      Expanded(flex: 3, child: explore),
                      const SizedBox(width: 16),
                      Expanded(flex: 3, child: help),
                    ],
                  )
                else ...[
                  const _FooterBrand(),
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: explore),
                      const SizedBox(width: 8),
                      Expanded(child: help),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                Divider(
                  height: 1,
                  indent: _inset,
                  endIndent: _inset,
                  color: LandingColors.paper.withValues(alpha: 0.18),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _inset),
                  child: Text(
                    l10n.landingFooterCopyright,
                    style: TextStyle(color: _softPaper, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The space between a column's edge and its text. Links keep it inside their
/// hover and focus area, and everything else lines up with their text.
const _inset = 8.0;

final _softPaper = LandingColors.paper.withValues(alpha: 0.75);

/// Logo, tagline, contact address and social media.
class _FooterBrand extends StatelessWidget {
  const _FooterBrand();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: LandingColors.paper,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Image.asset(
                  'assets/images/logo/frshnearby.png',
                  height: 36,
                  fit: BoxFit.contain,
                  semanticLabel: 'FRSH nearby',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.landingFooterTagline,
                style: const TextStyle(
                  color: LandingColors.paper,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        _FooterLink(
          label: _contactEmail,
          onTap: () => launchUrl(Uri.parse('mailto:$_contactEmail')),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: _inset),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _SocialLink(
                label: 'LinkedIn',
                url: String.fromEnvironment(
                  'LINKEDIN_URL',
                  defaultValue:
                      'https://www.linkedin.com/company/frsh-nearby/posts/?feedView=all',
                ),
                icon: Text(
                  'in',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: LandingColors.paper,
                  ),
                ),
              ),
              _InstagramLink(),
              _SocialLink(
                label: 'Facebook',
                url: String.fromEnvironment(
                  'FACEBOOK_URL',
                  defaultValue:
                      'https://www.facebook.com/profile.php?id=61591776766599',
                ),
                icon: Icon(
                  Icons.facebook,
                  color: LandingColors.paper,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InstagramLink extends StatelessWidget {
  const _InstagramLink();

  @override
  Widget build(BuildContext context) => _SocialLink(
    label: 'Instagram',
    url: const String.fromEnvironment(
      'INSTAGRAM_URL',
      defaultValue:
          'https://www.instagram.com/frshnearby?stkn=MWQwMmx4YWtkNmwxMg==',
    ),
    icon: SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="5" fill="none" stroke="#F7F8F1" stroke-width="2"/><circle cx="12" cy="12" r="4" fill="none" stroke="#F7F8F1" stroke-width="2"/><circle cx="17.5" cy="6.5" r="1" fill="#F7F8F1"/></svg>',
      width: 22,
      height: 22,
    ),
  );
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
      style: IconButton.styleFrom(
        fixedSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide(color: LandingColors.paper.withValues(alpha: 0.3)),
        hoverColor: LandingColors.paper.withValues(alpha: 0.14),
        focusColor: LandingColors.paper.withValues(alpha: 0.24),
      ),
      icon: Opacity(opacity: enabled ? 1 : 0.5, child: icon),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(_inset, 0, _inset, 8),
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              color: _softPaper,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
      ...children,
    ],
  );
}

/// A text link without an underline: it brightens and gets a soft background
/// under the pointer or keyboard focus.
class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)
            ? Colors.white
            : LandingColors.paper.withValues(alpha: 0.88),
      ),
      overlayColor: WidgetStatePropertyAll(
        LandingColors.paper.withValues(alpha: 0.1),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: _inset, vertical: 8),
      ),
      alignment: Alignment.centerLeft,
      visualDensity: VisualDensity.standard,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      // Built on the theme's style so that the site's font is kept.
      textStyle: WidgetStatePropertyAll(
        Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
      ),
    ),
    child: Text(label),
  );
}
