import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_models.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../widgets/common_widgets.dart';
import 'chat_thread_screen.dart';

class SeekerApplicationsScreen extends StatefulWidget {
  const SeekerApplicationsScreen({super.key});

  @override
  State<SeekerApplicationsScreen> createState() =>
      _SeekerApplicationsScreenState();
}

class _SeekerApplicationsScreenState extends State<SeekerApplicationsScreen> {
  ApplicationStatus? _filterStatus;

  Future<void> _openChat(BuildContext context, JobApplication app) async {
    final ctrl = DirectHireScope.of(context);
    final thread = await ctrl.openOrCreateConversation(
      jobId: app.jobId,
      jobTitle: app.jobTitle,
      companyName: app.companyName,
      employerId: app.employerId,
      employerName: app.companyName,
      seekerId: app.seekerId,
      seekerName: app.seekerName,
    );
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatThreadScreen(thread: thread)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ctrl = DirectHireScope.of(context);
    final allApps = ctrl.myApplications;
    final filtered = _filterStatus == null
        ? allApps
        : allApps.where((a) => a.status == _filterStatus).toList();

    final filters = <ApplicationStatus?>[
      null,
      ApplicationStatus.submitted,
      ApplicationStatus.reviewing,
      ApplicationStatus.shortlisted,
      ApplicationStatus.interview,
      ApplicationStatus.hired,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Total Applied',
                  value: allApps.length.toString(),
                  icon: Icons.send_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricTile(
                  label: 'Shortlisted+',
                  value: allApps
                      .where(
                        (a) =>
                            a.status == ApplicationStatus.shortlisted ||
                            a.status == ApplicationStatus.interview ||
                            a.status == ApplicationStatus.hired,
                      )
                      .length
                      .toString(),
                  icon: Icons.star_outline_rounded,
                  useAccent: true,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final st = filters[index];
              final selected = st == _filterStatus;
              return ChoiceChip(
                label: Text(st?.label ?? 'All'),
                selected: selected,
                onSelected: (_) => setState(() => _filterStatus = st),
                showCheckmark: false,
                selectedColor: pal.primarySoft,
                backgroundColor: pal.surface,
                side: BorderSide(color: selected ? pal.primary : pal.border),
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? pal.primary : pal.textSecondary,
                ),
                visualDensity: VisualDensity.compact,
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyStateView(
                  icon: Icons.assignment_outlined,
                  title: 'No applications found',
                  subtitle:
                      'Apply directly to jobs from the Discover tab to track employer responses here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 11),
                  itemBuilder: (context, index) {
                    final app = filtered[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        app.jobTitle,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          color: pal.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        app.companyName,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: pal.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusPill.forApplication(context, app.status),
                              ],
                            ),
                            if (app.employerNote.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: pal.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Employer note: ${app.employerNote}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: pal.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(
                                  'Applied ${timeAgo(app.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: pal.textMuted,
                                  ),
                                ),
                                const Spacer(),
                                if (app.status == ApplicationStatus.submitted ||
                                    app.status == ApplicationStatus.reviewing)
                                  TextButton(
                                    onPressed: () => ctrl.updateApplicationStatus(
                                      applicationId: app.id,
                                      status: ApplicationStatus.withdrawn,
                                    ),
                                    child: Text(
                                      'Withdraw',
                                      style: TextStyle(color: pal.danger),
                                    ),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: () => _openChat(context, app),
                                  icon: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Chat'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
