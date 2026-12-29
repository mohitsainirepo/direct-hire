import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/app_models.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../widgets/common_widgets.dart';
import 'employer_applicants_screen.dart';
import 'job_detail_screen.dart';
import 'post_job_screen.dart';

class EmployerHomeScreen extends StatelessWidget {
  const EmployerHomeScreen({super.key});

  void _showJobActions(BuildContext context, JobPost job) {
    final ctrl = DirectHireScope.of(context);
    final pal = context.palette;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  job.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text('${job.applicantsCount} applicants · ${job.status.label}'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.people_outline_rounded, color: pal.primary),
                title: const Text('Review Applicants'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text('Applicants · ${job.title}')),
                        body: EmployerApplicantsScreen(filterJobId: job.id),
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: const Text('Preview Job Listing'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => JobDetailScreen(job: job)),
                  );
                },
              ),
              if (job.status == JobStatus.open)
                ListTile(
                  leading: Icon(Icons.pause_circle_outline_rounded, color: pal.warning),
                  title: const Text('Pause Listing'),
                  onTap: () {
                    ctrl.updateJobStatus(job.id, JobStatus.paused);
                    Navigator.pop(ctx);
                  },
                )
              else
                ListTile(
                  leading: Icon(Icons.play_circle_outline_rounded, color: pal.success),
                  title: const Text('Reopen Listing'),
                  onTap: () {
                    ctrl.updateJobStatus(job.id, JobStatus.open);
                    Navigator.pop(ctx);
                  },
                ),
              if (job.status != JobStatus.closed)
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Mark as Closed'),
                  onTap: () {
                    ctrl.updateJobStatus(job.id, JobStatus.closed);
                    Navigator.pop(ctx);
                  },
                ),
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: pal.danger),
                title: Text('Delete Job', style: TextStyle(color: pal.danger)),
                onTap: () {
                  ctrl.deleteJob(job.id);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ctrl = DirectHireScope.of(context);
    final jobs = ctrl.myPostedJobs;
    final apps = ctrl.receivedApplications;
    final openCount = jobs.where((j) => j.status == JobStatus.open).length;
    final shortlistedCount = apps
        .where(
          (a) =>
              a.status == ApplicationStatus.shortlisted ||
              a.status == ApplicationStatus.interview ||
              a.status == ApplicationStatus.hired,
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Active Jobs',
                value: openCount.toString(),
                icon: Icons.work_outline_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricTile(
                label: 'Total Applicants',
                value: apps.length.toString(),
                icon: Icons.groups_outlined,
                useAccent: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Shortlisted+',
                value: shortlistedCount.toString(),
                icon: Icons.star_outline_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricTile(
                label: 'Unread Chats',
                value: ctrl.totalUnreadMessages.toString(),
                icon: Icons.mark_chat_unread_outlined,
                useAccent: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              'Your Job Posts (${jobs.length})',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: pal.textPrimary,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PostJobScreen()),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Post Job'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (jobs.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: EmptyStateView(
                icon: Icons.post_add_rounded,
                title: 'Post your first job',
                subtitle:
                    'Publish directly to job seekers and review applicants in real time.',
                actionLabel: 'Post a Job',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PostJobScreen()),
                ),
              ),
            ),
          )
        else
          ...jobs.map(
            (job) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: JobCard(
                job: job,
                showEmployerMeta: true,
                onTap: () => _showJobActions(context, job),
              ),
            ),
          ),
      ],
    );
  }
}
