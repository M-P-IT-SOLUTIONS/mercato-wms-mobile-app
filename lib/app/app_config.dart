/// Placeholder prefix: set the company's own GS1 prefix in production.
const defaultSsccCompanyPrefix = '0000000';

/// Startup configuration, set with `--dart-define`:
///
/// ```
/// flutter run --dart-define=OM_BASE_URL=http://10.0.2.2:3000
/// ```
///
/// The server address can also be typed on the login screen.
class AppConfig {
  const AppConfig({
    required this.defaultBaseUrl,
    required this.pushPath,
    required this.pullPath,
    this.periodicSync = const Duration(seconds: 60),
    this.ssccCompanyPrefix = defaultSsccCompanyPrefix,
  });

  factory AppConfig.fromEnvironment() => const AppConfig(
    // 10.0.2.2 = the host machine as seen from the Android emulator.
    defaultBaseUrl: String.fromEnvironment(
      'OM_BASE_URL',
      defaultValue: 'http://10.0.2.2:3000',
    ),
    pushPath: String.fromEnvironment(
      'OM_PUSH_PATH',
      defaultValue: '/api/mobile_sync/push',
    ),
    pullPath: String.fromEnvironment(
      'OM_PULL_PATH',
      defaultValue: '/api/mobile_sync/pull',
    ),
    ssccCompanyPrefix: String.fromEnvironment(
      'SSCC_COMPANY_PREFIX',
      defaultValue: defaultSsccCompanyPrefix,
    ),
  );

  final String defaultBaseUrl;
  final String pushPath;
  final String pullPath;

  /// 7-digit GS1 company prefix of the SSCC-18 numbers generated when
  /// packing (`--dart-define=SSCC_COMPANY_PREFIX=...`).
  final String ssccCompanyPrefix;

  /// How often the app syncs while it is open (besides the event triggers).
  final Duration periodicSync;
}
