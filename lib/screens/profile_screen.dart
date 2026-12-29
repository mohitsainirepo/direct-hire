import 'package:material_ui/material_ui.dart';

import '../core/services/app_updater_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../widgets/common_widgets.dart';
import '../widgets/update_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppVersionInfo _version = const AppVersionInfo(versionName: '1.0.0', versionCode: 1);
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final v = await AppUpdaterService.getInstalledVersion();
    if (mounted) setState(() => _version = v);
  }

  Future<void> _checkForUpdates() async {
    setState(() => _checkingUpdate = true);
    final ctrl = DirectHireScope.of(context);
    final result = await ctrl.checkForUpdates();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);

    if (result.hasUpdate && result.manifest != null && result.current != null) {
      await showUpdateDialog(
        context,
        current: result.current!,
        manifest: result.manifest!,
      );
      return;
    }

    final message = result.error ??
        'You are on the latest version (${_version.displayLabel}).';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showEditProfile() async {
    final ctrl = DirectHireScope.of(context);
    final user = ctrl.currentUser!;
    final isEmployer = user.role == UserRole.employer;

    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final locCtrl = TextEditingController(
      text: isEmployer ? user.companyLocation : user.location,
    );
    final headlineCtrl = TextEditingController(
      text: isEmployer ? user.companyName : user.headline,
    );
    final extraCtrl = TextEditingController(
      text: isEmployer ? user.companyIndustry : user.skills.join(', '),
    );
    final resumeCtrl = TextEditingController(
      text: isEmployer ? user.companyWebsite : user.resumeUrl,
    );
    final bioCtrl = TextEditingController(
      text: isEmployer ? user.companyDescription : user.bio,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEmployer ? 'Edit Company Profile' : 'Edit Candidate Profile',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: isEmployer ? 'Contact Name' : 'Full Name',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: headlineCtrl,
                decoration: InputDecoration(
                  labelText: isEmployer ? 'Company Name' : 'Professional Headline',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: locCtrl,
                decoration: const InputDecoration(labelText: 'City / Location'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: extraCtrl,
                decoration: InputDecoration(
                  labelText:
                      isEmployer ? 'Industry' : 'Skills (comma separated)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: resumeCtrl,
                decoration: InputDecoration(
                  labelText: isEmployer ? 'Company Website' : 'Resume URL',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: isEmployer ? 'About Company' : 'Short Bio',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final updated = isEmployer
                      ? user.copyWith(
                          name: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          companyName: headlineCtrl.text.trim(),
                          companyLocation: locCtrl.text.trim(),
                          companyIndustry: extraCtrl.text.trim(),
                          companyWebsite: resumeCtrl.text.trim(),
                          companyDescription: bioCtrl.text.trim(),
                        )
                      : user.copyWith(
                          name: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          headline: headlineCtrl.text.trim(),
                          location: locCtrl.text.trim(),
                          skills: parseCommaList(extraCtrl.text),
                          resumeUrl: resumeCtrl.text.trim(),
                          bio: bioCtrl.text.trim(),
                        );
                  await ctrl.updateProfile(updated);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    locCtrl.dispose();
    headlineCtrl.dispose();
    extraCtrl.dispose();
    resumeCtrl.dispose();
    bioCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ctrl = DirectHireScope.of(context);
    final user = ctrl.currentUser!;
    final isEmployer = user.role == UserRole.employer;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CompanyAvatar(
                  initials: user.initials,
                  size: 56,
                  useAccent: isEmployer,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              isEmployer && user.companyName.isNotEmpty
                                  ? user.companyName
                                  : user.name,
                              style: TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w900,
                                color: pal.textPrimary,
                              ),
                            ),
                          ),
                          if (user.verified) ...[
                            const SizedBox(width: 5),
                            Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: pal.accent,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.displaySubtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: pal.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      StatusPill(
                        label: user.role.label,
                        color: isEmployer ? pal.accent : pal.primary,
                        bgColor: isEmployer ? pal.accentSoft : pal.primarySoft,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Profile',
                  onPressed: _showEditProfile,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ),
        ),
        if (!isEmployer && user.skills.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Skills',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: pal.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: user.skills.map((s) => InfoChip(label: s)).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  ctrl.themeMode == ThemeMode.dark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: pal.primary,
                ),
                title: const Text('Dark Mode'),
                trailing: Switch(
                  value: ctrl.themeMode == ThemeMode.dark,
                  onChanged: (_) => ctrl.toggleThemeMode(),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.system_update_rounded, color: pal.accent),
                title: const Text('Check for App Updates'),
                subtitle: Text('Installed ${_version.displayLabel}'),
                trailing: _checkingUpdate
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: _checkingUpdate ? null : _checkForUpdates,
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  ctrl.isLiveFirebase
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_off_rounded,
                  color: ctrl.isLiveFirebase ? pal.success : pal.warning,
                ),
                title: Text(
                  ctrl.isLiveFirebase ? 'Firebase Connected' : 'Local Demo Mode',
                ),
                subtitle: Text(
                  ctrl.isLiveFirebase
                      ? 'Synced live with Firestore & ready for React Admin'
                      : 'Add google-services.json to enable live cloud sync',
                ),
              ),
              if (!ctrl.isLiveFirebase) ...[
                const Divider(),
                ListTile(
                  leading: Icon(Icons.swap_horiz_rounded, color: pal.primary),
                  title: Text(
                    isEmployer
                        ? 'Switch Preview to Job Seeker'
                        : 'Switch Preview to Employer',
                  ),
                  subtitle: const Text('Test both sides of DirectHire'),
                  onTap: ctrl.switchDemoRole,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: ctrl.signOut,
          icon: Icon(Icons.logout_rounded, color: pal.danger, size: 18),
          label: Text('Sign Out', style: TextStyle(color: pal.danger)),
        ),
      ],
    );
  }
}
