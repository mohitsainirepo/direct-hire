/// Central configuration for the DirectHire in-app APK updater.
///
/// Follows the exact same pattern as `sahib-stock`:
/// checks a public `releases` branch `version.json` manifest on GitHub by
/// default, and supports overriding via:
/// `--dart-define=DIRECTHIRE_UPDATE_URL=https://your-host.com/version.json`
/// (including GitHub Releases API `/repos/<owner>/<repo>/releases/latest`
/// or a URL managed from your upcoming React Admin Panel).
class AppUpdateConfig {
  AppUpdateConfig._();

  static const String manifestUrl = String.fromEnvironment(
    'DIRECTHIRE_UPDATE_URL',
    defaultValue:
        'https://raw.githubusercontent.com/mohitsainirepo/direct-hire/releases/version.json',
  );

  static bool get isConfigured => manifestUrl.trim().isNotEmpty;
}
