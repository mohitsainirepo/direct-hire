import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_models.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../widgets/common_widgets.dart';
import 'chat_thread_screen.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({
    super.key,
    required this.job,
  });

  final JobPost job;

  Future<void> _showApplySheet(BuildContext context) async {
    final ctrl = DirectHireScope.of(context);
    final user = ctrl.currentUser!;
    final coverCtrl = TextEditingController();
    final resumeCtrl = TextEditingController(text: user.resumeUrl);
    final phoneCtrl = TextEditingController(text: user.phone);
    bool submitting = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final pal = sheetCtx.palette;
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Apply to ${job.companyName}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: pal.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetCtx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    Text(
                      job.title,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: pal.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number for Direct Call',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: resumeCtrl,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Resume / Portfolio URL (optional)',
                        hintText: 'https://drive.google.com/...',
                        prefixIcon: Icon(Icons.link_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: coverCtrl,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Short Note to Employer',
                        hintText:
                            'Share your relevant experience and why you are a great fit...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        error!,
                        style: TextStyle(
                          color: pal.danger,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: submitting
                          ? null
                          : () async {
                              setSheetState(() {
                                submitting = true;
                                error = null;
                              });
                              final res = await ctrl.applyToJob(
                                job: job,
                                coverLetter: coverCtrl.text,
                                resumeUrl: resumeCtrl.text,
                                phone: phoneCtrl.text,
                              );
                              if (!sheetCtx.mounted) return;
                              if (res != null) {
                                setSheetState(() {
                                  submitting = false;
                                  error = res;
                                });
                                return;
                              }
                              Navigator.pop(sheetCtx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Application sent directly to employer!',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        submitting ? 'Submitting...' : 'Submit Application',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    coverCtrl.dispose();
    resumeCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _openDirectChat(BuildContext context) async {
    final ctrl = DirectHireScope.of(context);
    final user = ctrl.currentUser!;
    final thread = await ctrl.openOrCreateConversation(
      jobId: job.id,
      jobTitle: job.title,
      companyName: job.companyName,
      employerId: job.employerId,
      employerName: job.companyName,
      seekerId: user.uid,
      seekerName: user.name,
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
    final user = ctrl.currentUser;
    final isEmployerOwner = user?.uid == job.employerId;
    final isSaved = ctrl.isJobSaved(job.id);
    final existingApp = ctrl.myApplicationForJob(job.id);
    final hasApplied = existingApp != null &&
        existingApp.status != ApplicationStatus.withdrawn;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
        actions: [
          if (!isEmployerOwner && user?.role == UserRole.jobSeeker)
            IconButton(
              tooltip: isSaved ? 'Remove bookmark' : 'Save job',
              onPressed: () => ctrl.toggleSaveJob(job.id),
              icon: Icon(
                isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: isSaved ? pal.primary : pal.textSecondary,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CompanyAvatar(
                          initials: job.companyInitials,
                          size: 54,
                          useAccent: job.featured,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                job.title,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                  color: pal.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      job.companyName,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: pal.textSecondary,
                                      ),
                                    ),
                                  ),
                                  if (job.companyVerified) ...[
                                    const SizedBox(width: 5),
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 16,
                                      color: pal.accent,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Posted ${timeAgo(job.createdAt)} · ${job.applicantsCount} applicants',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: pal.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        InfoChip(
                          icon: Icons.location_on_outlined,
                          label: job.location,
                        ),
                        InfoChip(
                          icon: Icons.work_outline_rounded,
                          label: job.workMode.label,
                        ),
                        InfoChip(
                          icon: Icons.schedule_rounded,
                          label: job.jobType.label,
                        ),
                        InfoChip(
                          icon: Icons.trending_up_rounded,
                          label: job.experienceLevel,
                        ),
                        InfoChip(
                          icon: Icons.groups_outlined,
                          label:
                              '${job.openings} ${job.openings == 1 ? 'opening' : 'openings'}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: pal.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            color: pal.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Compensation',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: pal.textSecondary,
                                ),
                              ),
                              Text(
                                job.salaryLabel,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: pal.primary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          StatusPill.forJob(context, job.status),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasApplied) ...[
              const SizedBox(height: 12),
              Card(
                color: pal.successSoft,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: pal.success,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You applied ${timeAgo(existingApp.createdAt)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: pal.success,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              'Status: ${existingApp.status.label}',
                              style: TextStyle(
                                color: pal.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About the Role',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      job.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: pal.textSecondary,
                        height: 1.55,
                      ),
                    ),
                    if (job.requirements.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Requirements',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...job.requirements.map(
                        (req) => Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: pal.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  req,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: pal.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (job.skills.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Skills',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: job.skills
                            .map((s) => InfoChip(label: s))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: user?.role == UserRole.jobSeeker
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: pal.surface,
                  border: Border(top: BorderSide(color: pal.border)),
                ),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _openDirectChat(context),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                      label: const Text('Message'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: hasApplied || job.status != JobStatus.open
                            ? null
                            : () => _showApplySheet(context),
                        icon: Icon(
                          hasApplied
                              ? Icons.check_circle_rounded
                              : Icons.bolt_rounded,
                          size: 18,
                        ),
                        label: Text(
                          hasApplied
                              ? 'Already Applied'
                              : job.status != JobStatus.open
                                  ? 'Closed'
                                  : 'Apply Directly',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
