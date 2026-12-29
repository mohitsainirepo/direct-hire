import 'package:direct_hire/app.dart';
import 'package:direct_hire/core/config/firebase_bootstrap.dart';
import 'package:direct_hire/core/services/app_updater_service.dart';
import 'package:direct_hire/models/app_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppUpdaterService', () {
    test('compares semver versions accurately', () {
      expect(AppUpdaterService.compareSemver('1.2.0', '1.1.9'), greaterThan(0));
      expect(AppUpdaterService.compareSemver('1.2.10', '1.2.2'), greaterThan(0));
      expect(AppUpdaterService.compareSemver('1.0.0', '1.0.0'), 0);
      expect(AppUpdaterService.compareSemver('1.0.0', '1.0.1'), lessThan(0));
    });

    test('detects updates via versionCode first, then semver', () {
      const current = AppVersionInfo(versionName: '1.0.0', versionCode: 1);
      const newerCode = UpdateManifest(
        versionName: '1.0.0',
        versionCode: 2,
        apkUrl: 'https://example.com/app.apk',
        changelog: 'Bug fixes',
        forceUpdate: false,
      );
      const sameVersion = UpdateManifest(
        versionName: '1.0.0',
        versionCode: 1,
        apkUrl: 'https://example.com/app.apk',
        changelog: '',
        forceUpdate: false,
      );
      expect(
        AppUpdaterService.isUpdateAvailable(current: current, remote: newerCode),
        isTrue,
      );
      expect(
        AppUpdaterService.isUpdateAvailable(current: current, remote: sameVersion),
        isFalse,
      );
    });

    test('parses custom version.json manifest and GitHub Releases API payload', () {
      final custom = UpdateManifest.tryParseJson({
        'versionCode': 3,
        'versionName': 'v1.2.0',
        'apkUrl': 'https://example.com/direct-hire.apk',
        'changelog': 'Direct chat improvements',
        'forceUpdate': true,
      });
      expect(custom, isNotNull);
      expect(custom!.versionCode, 3);
      expect(custom.versionName, '1.2.0');
      expect(custom.forceUpdate, isTrue);

      final gh = UpdateManifest.tryParseJson({
        'tag_name': 'v1.3.0+4',
        'body': '[FORCE] Mandatory security update',
        'assets': [
          {
            'name': 'direct-hire-release.apk',
            'browser_download_url': 'https://github.com/o/r/releases/download/v1.3.0/app.apk',
          },
        ],
      });
      expect(gh, isNotNull);
      expect(gh!.versionCode, 4);
      expect(gh.versionName, '1.3.0');
      expect(gh.forceUpdate, isTrue);
      expect(gh.changelog, 'Mandatory security update');
    });

    test('builds manifest from Firestore RemoteAppConfig', () {
      const cfg = RemoteAppConfig(
        latestVersionName: '1.5.0',
        latestVersionCode: 6,
        apkUrl: 'https://example.com/v1.5.apk',
        changelog: 'Pushed from React Admin Panel',
        forceUpdate: true,
      );
      final manifest = UpdateManifest.fromRemoteConfig(cfg);
      expect(manifest, isNotNull);
      expect(manifest!.versionCode, 6);
      expect(manifest.forceUpdate, isTrue);
    });
  });

  group('JobPost', () {
    test('formats INR salaries cleanly', () {
      final job = JobPost(
        id: '1',
        employerId: 'e1',
        companyName: 'NexusTech',
        title: 'Flutter Dev',
        description: 'Build apps',
        location: 'Mohali',
        category: 'Engineering',
        salaryMin: 750000,
        salaryMax: 1200000,
        createdAt: DateTime.now(),
      );
      expect(job.salaryLabel, '₹7.5L – ₹12L / yr');
    });
  });

  testWidgets('App boots cleanly into AuthScreen and switches Demo roles', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FirebaseBootstrap.skipFirebaseForTests = true;

    await tester.pumpWidget(const DirectHireApp());
    await tester.pumpAndSettle();
    expect(find.text('DirectHire'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Job Seeker'), findsOneWidget);
    expect(find.text('Employer'), findsOneWidget);

    // Enter Job Seeker demo mode
    await tester.tap(find.text('Job Seeker'));
    await tester.pumpAndSettle();
    expect(find.text('Discover Jobs'), findsOneWidget);
    expect(find.text('Senior Flutter Developer'), findsOneWidget);
  });
}
