import 'package:material_ui/material_ui.dart';

import '../core/config/app_update_config.dart';
import '../core/services/app_updater_service.dart';
import '../core/theme/app_theme.dart';

Future<void> showUpdateDialog(
  BuildContext context, {
  required AppVersionInfo current,
  required UpdateManifest manifest,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !manifest.forceUpdate,
    builder: (context) => UpdateDialog(current: current, manifest: manifest),
  );
}

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({
    super.key,
    required this.current,
    required this.manifest,
  });

  final AppVersionInfo current;
  final UpdateManifest manifest;

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _isDownloading = false;
  bool _needsPermission = false;
  double _progress = 0;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _downloadedPath;
  String? _error;

  String _formatMb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  Future<void> _startDownloadAndInstall() async {
    setState(() {
      _error = null;
      _needsPermission = false;
      _isDownloading = true;
      _progress = 0;
      _receivedBytes = 0;
      _totalBytes = 0;
    });

    try {
      final path = await AppUpdaterService.downloadApk(
        url: widget.manifest.apkUrl,
        onProgress: (progress, received, total) {
          if (!mounted) return;
          setState(() {
            _progress = progress;
            _receivedBytes = received;
            _totalBytes = total;
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _downloadedPath = path;
      });

      await _triggerInstall(path);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _error = 'Download failed: $e';
      });
    }
  }

  Future<void> _triggerInstall(String path) async {
    final canInstall = await AppUpdaterService.canInstallPackages();
    if (!mounted) return;

    if (!canInstall) {
      setState(() => _needsPermission = true);
      return;
    }

    try {
      await AppUpdaterService.installApk(path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not launch installer: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final manifest = widget.manifest;
    final canDismiss = !manifest.forceUpdate && !_isDownloading;

    return PopScope(
      canPop: canDismiss,
      child: AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: pal.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.system_update_rounded,
                color: pal.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Update Available',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: pal.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: pal.border),
                ),
                child: Text(
                  '${widget.current.displayLabel}  →  v${manifest.versionName}'
                  '${manifest.versionCode > 0 ? ' (${manifest.versionCode})' : ''}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: pal.primary,
                  ),
                ),
              ),
              if (manifest.forceUpdate) ...[
                const SizedBox(height: 8),
                Text(
                  'This is a required update to continue using DirectHire.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: pal.warning,
                  ),
                ),
              ],
              if (manifest.changelog.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  "What's new:",
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: pal.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  manifest.changelog,
                  style: TextStyle(
                    fontSize: 13,
                    color: pal.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
              if (_isDownloading) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _totalBytes > 0 ? _progress : null,
                    minHeight: 8,
                    color: pal.primary,
                    backgroundColor: pal.primarySoft,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _totalBytes > 0
                      ? 'Downloading ${(_progress * 100).round()}% · ${_formatMb(_receivedBytes)} / ${_formatMb(_totalBytes)}'
                      : 'Downloading... ${_formatMb(_receivedBytes)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: pal.textSecondary,
                  ),
                ),
              ],
              if (_needsPermission) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: pal.warningSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Android requires permission to install updates from DirectHire. '
                    'Tap "Allow Permission", enable the toggle, then return and tap "Install Now".',
                    style: TextStyle(
                      fontSize: 12,
                      color: pal.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: pal.danger,
                  ),
                ),
              ],
              if (!AppUpdateConfig.isConfigured) ...[
                const SizedBox(height: 8),
                Text(
                  'Configure AppUpdateConfig.manifestUrl to enable live updates.',
                  style: TextStyle(fontSize: 11, color: pal.textMuted),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (canDismiss)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
          if (_needsPermission) ...[
            OutlinedButton(
              onPressed: () => AppUpdaterService.openInstallSettings(),
              child: const Text('Allow Permission'),
            ),
            if (_downloadedPath != null)
              FilledButton(
                onPressed: () => _triggerInstall(_downloadedPath!),
                child: const Text('Install Now'),
              ),
          ] else if (_downloadedPath != null && !_isDownloading)
            FilledButton.icon(
              onPressed: () => _triggerInstall(_downloadedPath!),
              icon: const Icon(Icons.install_mobile_rounded, size: 18),
              label: const Text('Install Update'),
            )
          else
            FilledButton.icon(
              onPressed: _isDownloading ? null : _startDownloadAndInstall,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(_isDownloading ? 'Downloading...' : 'Update Now'),
            ),
        ],
      ),
    );
  }
}
