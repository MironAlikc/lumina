import 'package:url_launcher/url_launcher.dart';

/// Public pages the stores require: shown on the paywall and in Settings.
///
/// The pages themselves live in `legal/` at the project root; publish them
/// (e.g. GitHub Pages) and keep these addresses in sync, or override at
/// build time with --dart-define.
class LegalLinks {
  const LegalLinks._();

  static const privacy = String.fromEnvironment(
    'LUMINA_PRIVACY_URL',
    defaultValue: 'https://mironalikc.github.io/lumina-legal/privacy.html',
  );

  static const terms = String.fromEnvironment(
    'LUMINA_TERMS_URL',
    defaultValue: 'https://mironalikc.github.io/lumina-legal/terms.html',
  );

  static const supportEmail = 'mirpixel.studio@gmail.com';

  /// Opens a pre-filled email to support; false if no mail app is set up.
  static Future<bool> email({
    required String subject,
    required String body,
  }) async {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      // Uri.queryParameters would encode spaces as '+', which mail apps
      // show literally; encode by hand instead.
      query: 'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent(body)}',
    );
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  /// Opens [url] in the browser; returns false if it could not be opened.
  static Future<bool> open(String url) async {
    try {
      return await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
