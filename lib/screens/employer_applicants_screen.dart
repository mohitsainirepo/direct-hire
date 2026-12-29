import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_models.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../widgets/common_widgets.dart';
import 'chat_thread_screen.dart';

class EmployerApplicantsScreen extends StatefulWidget {
  const EmployerApplicantsScreen({super.key, this.filterJobId});

  final String? filterJobId;

  @override
  State<EmployerApplicantsScreen> createState() =>
      _EmployerApplicantsScreenState();
}

class _EmployerApplicantsScreenState extends State<EmployerApplicantsScreen> {
  ApplicationStatus? _filterStatus;

  Future<void> _openChat(BuildContext context, JobApplication app) async {
    final ctrl = DirectHireScope.of(context);
    final user = ctrl.currentUser!;
    final thread = await ctrl.openOrCreateConversation(
      jobId: app.jobId,
      jobTitle: app.jobTitle,
      companyName: app.companyName,
      employerId: user.uid,
      employerName:
          user.companyName.isNotEmpty ? user.companyName : user.name,
      seekerId: app.seekerId,
      seekerName: app.seekerName,
    );
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatThreadScreen(thread: thread)),
    );
  }

  Future<void> _reviewCandidate(
    BuildContext context,
    JobApplication app,
  ) async {
    final ctrl = DirectHireScope.of(context);
    final noteCtrl = TextEditingController(text: app.employerNote);
    ApplicationStatus selected = app.status;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final pal = ctx.palette;
          final statuses = [
            ApplicationStatus.reviewing,
            ApplicationStatus.shortlisted,
            ApplicationStatus.interview,
            ApplicationStatus.hired,
            ApplicationStatus.rejected,
          ];
          return Padding(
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
                    app.seekerName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: pal.textPrimary,
                    ),
                  ),
                  Text(
                    '${app.jobTitle} · ${app.seekerExperienceYears} yrs exp',
                    style: TextStyle(fontSize: 13, color: pal.textSecondary),
                  ),
                  if (app.seekerPhone.isNotEmpty || app.seekerEmail.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      [
                        if (app.seekerPhone.isNotEmpty) app.seekerPhone,
                        if (app.seekerEmail.isNotEmpty) app.seekerEmail,
                      ].join('  ·  '),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: pal.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (app.resumeUrl.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Resume: ${app.resumeUrl}',
                      style: TextStyle(
                        fontSize: 12,
                        color: pal.textMuted,
                      ),
                    ),
                  ],
                  if (app.coverLetter.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: pal.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        app.coverLetter,
                        style: TextStyle(
                          fontSize: 13,
                          color: pal.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Update Status',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: pal.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: statuses.map((st) {
                      final active = selected == st;
                      return ChoiceChip(
                        label: Text(st.label),
                        selected: active,
                        onSelected: (_) => setSheetState(() => selected = st),
                        showCheckmark: false,
                        selectedColor: pal.primarySoft,
                        side: BorderSide(
                          color: active ? pal.primary : pal.border,
                        ),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: active ? pal.primary : pal.textSecondary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Note for Candidate (optional)',
                      hintText: 'e.g. Call scheduled for Friday at 3 PM',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openChat(context, app);
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                        label: const Text('Chat'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            await ctrl.updateApplicationStatus(
                              applicationId: app.id,
                              status: selected,
                              employerNote: noteCtrl.text,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Save Update'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ctrl = DirectHireScope.of(context);
    final source = widget.filterJobId != null
        ? ctrl.applicationsForJob(widget.filterJobId!)
        : ctrl.receivedApplications;

    final filtered = _filterStatus == null
        ? source
        : source.where((a) => a.status == _filterStatus).toList();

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
        const SizedBox(height: 10),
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
                label: Text(st?.label ?? 'All (${source.length})'),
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
                  icon: Icons.people_outline_rounded,
                  title: 'No applicants yet',
                  subtitle:
                      'Candidates who apply to your job posts will appear here instantly.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 11),
                  itemBuilder: (context, index) {
                    final app = filtered[index];
                    final initials = app.seekerName
                        .trim()
                        .split(RegExp(r'\s+'))
                        .take(2)
                        .map((w) => w.isNotEmpty ? w[0] : '')
                        .join()
                        .toUpperCase();

                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _reviewCandidate(context, app),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CompanyAvatar(
                                    initials: initials.isEmpty ? 'JS' : initials,
                                    size: 42,
                                    useAccent: true,
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          app.seekerName,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: pal.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          app.seekerHeadline.isNotEmpty
                                              ? app.seekerHeadline
                                              : app.jobTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: pal.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusPill.forApplication(context, app.status),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  InfoChip(
                                    icon: Icons.work_outline_rounded,
                                    label: app.jobTitle,
                                  ),
                                  if (app.seekerLocation.isNotEmpty)
                                    InfoChip(
                                      icon: Icons.location_on_outlined,
                                      label: app.seekerLocation,
                                    ),
                                  InfoChip(
                                    label: '${app.seekerExperienceYears} yrs exp',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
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
                                  TextButton.icon(
                                    onPressed: () => _openChat(context, app),
                                    icon: const Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Message'),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
