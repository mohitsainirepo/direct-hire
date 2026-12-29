import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../widgets/common_widgets.dart';
import '../widgets/update_dialog.dart';
import 'employer_applicants_screen.dart';
import 'employer_home_screen.dart';
import 'messages_list_screen.dart';
import 'post_job_screen.dart';
import 'profile_screen.dart';
import 'seeker_applications_screen.dart';
import 'seeker_home_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  bool _checkedStartupUpdate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checkedStartupUpdate) {
      _checkedStartupUpdate = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkStartupUpdate());
    }
  }

  Future<void> _checkStartupUpdate({bool showUpToDateToast = false}) async {
    if (!mounted) return;
    final ctrl = DirectHireScope.of(context);
    final result = await ctrl.checkForUpdates();
    if (!mounted) return;

    if (result.hasUpdate && result.manifest != null && result.current != null) {
      await showUpdateDialog(
        context,
        current: result.current!,
        manifest: result.manifest!,
      );
      return;
    }
    if (showUpToDateToast) {
      final msg = result.error ??
          (result.current != null
              ? 'DirectHire is up to date (${result.current!.displayLabel}).'
              : 'DirectHire is up to date.');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ctrl = DirectHireScope.of(context);
    final user = ctrl.currentUser!;
    final isEmployer = user.role == UserRole.employer;
    final unread = ctrl.totalUnreadMessages;
    final remote = ctrl.remoteConfig;

    final screens = isEmployer
        ? const [
            EmployerHomeScreen(),
            EmployerApplicantsScreen(),
            MessagesListScreen(),
            ProfileScreen(),
          ]
        : const [
            SeekerHomeScreen(),
            SeekerApplicationsScreen(),
            MessagesListScreen(),
            ProfileScreen(),
          ];

    final titles = isEmployer
        ? const ['Employer Hub', 'Applicants', 'Messages', 'Company Profile']
        : const ['Discover Jobs', 'My Applications', 'Messages', 'Profile'];

    final safeIndex = _tabIndex.clamp(0, screens.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isEmployer ? pal.accent : pal.primary,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.handshake_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
            const SizedBox(width: 9),
            Text(titles[safeIndex]),
          ],
        ),
        actions: [
          if (!ctrl.isLiveFirebase)
            IconButton(
              tooltip: isEmployer
                  ? 'Switch to Job Seeker preview'
                  : 'Switch to Employer preview',
              onPressed: () {
                ctrl.switchDemoRole();
                setState(() => _tabIndex = 0);
              },
              icon: const Icon(Icons.swap_horiz_rounded),
            ),
          IconButton(
            tooltip: 'Check for updates',
            onPressed: () => _checkStartupUpdate(showUpToDateToast: true),
            icon: Badge(
              isLabelVisible: ctrl.latestUpdateResult?.hasUpdate == true,
              child: const Icon(Icons.system_update_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!ctrl.isLiveFirebase) const DemoModeBanner(),
          if (remote != null && remote.maintenanceMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: pal.dangerSoft,
              child: Text(
                remote.maintenanceMessage.isNotEmpty
                    ? remote.maintenanceMessage
                    : 'Scheduled maintenance is in progress.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: pal.danger,
                ),
              ),
            ),
          Expanded(child: screens[safeIndex]),
        ],
      ),
      floatingActionButton: isEmployer && safeIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: pal.primary,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PostJobScreen()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Post Job',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: isEmployer
            ? [
                const NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Jobs',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded),
                  label: 'Applicants',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.chat_bubble_outline_rounded),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.chat_bubble_rounded),
                  ),
                  label: 'Messages',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.business_outlined),
                  selectedIcon: Icon(Icons.business_rounded),
                  label: 'Profile',
                ),
              ]
            : [
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Jobs',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment_rounded),
                  label: 'Applied',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.chat_bubble_outline_rounded),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.chat_bubble_rounded),
                  ),
                  label: 'Messages',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
      ),
    );
  }
}
