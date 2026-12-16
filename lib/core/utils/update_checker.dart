import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:my_movie/l10n/app_localizations.dart';

/// Shows an "update available" dialog when Remote Config says so.
///
/// Firebase console → Remote Config parameters:
/// - `latest_version` (string, e.g. `1.1.2`): users on an older version see the popup.
/// - `update_url` (string, optional): store link; defaults to this app's Play Store page.
Future<void> checkForUpdate(GlobalKey<NavigatorState> navigatorKey) async {
  try {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setDefaults(const {'latest_version': '', 'update_url': ''});
    await rc.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval:
          kDebugMode ? Duration.zero : const Duration(hours: 1),
    ));
    await rc.fetchAndActivate();

    final info = await PackageInfo.fromPlatform();
    if (!isNewerVersion(rc.getString('latest_version'), info.version)) return;

    final customUrl = rc.getString('update_url');
    final url = Uri.parse(customUrl.isNotEmpty
        ? customUrl
        : 'https://play.google.com/store/apps/details?id=${info.packageName}');

    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    final loc = AppLocalizations.of(ctx);
    await showDialog<void>(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        title: Text(loc?.update_title ?? 'New update available'),
        content: Text(loc?.update_message ??
            'A new version of the app is available. Update now to get the latest features and fixes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(loc?.update_later ?? 'Later'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              launchUrl(url, mode: LaunchMode.externalApplication);
            },
            child: Text(loc?.update_now ?? 'Update'),
          ),
        ],
      ),
    );
  } catch (e) {
    // Never block or crash the app over an update check.
    debugPrint('checkForUpdate failed: $e');
  }
}

/// True if [latest] (e.g. "1.2.0") is a higher version than [current].
/// Build suffixes ("+3") are ignored; an empty [latest] is never newer.
bool isNewerVersion(String latest, String current) {
  List<int> parts(String v) => v
      .split('+')
      .first
      .split('.')
      .map((p) => int.tryParse(p.trim()) ?? 0)
      .toList();
  final a = parts(latest), b = parts(current);
  for (var i = 0; i < 3; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}
