import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_models.dart';
import '../models/enums.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    required this.bgColor,
    this.icon,
  });

  final String label;
  final Color color;
  final Color bgColor;
  final IconData? icon;

  factory StatusPill.forApplication(BuildContext context, ApplicationStatus status) {
    final pal = context.palette;
    return switch (status) {
      ApplicationStatus.submitted => StatusPill(
          label: status.label,
          color: pal.primary,
          bgColor: pal.primarySoft,
        ),
      ApplicationStatus.reviewing => StatusPill(
          label: status.label,
          color: pal.warning,
          bgColor: pal.warningSoft,
        ),
      ApplicationStatus.shortlisted => StatusPill(
          label: status.label,
          color: pal.accent,
          bgColor: pal.accentSoft,
          icon: Icons.star_rounded,
        ),
      ApplicationStatus.interview => StatusPill(
          label: status.label,
          color: pal.primary,
          bgColor: pal.primarySoft,
          icon: Icons.event_available_rounded,
        ),
      ApplicationStatus.hired => StatusPill(
          label: status.label,
          color: pal.success,
          bgColor: pal.successSoft,
          icon: Icons.check_circle_rounded,
        ),
      ApplicationStatus.rejected => StatusPill(
          label: status.label,
          color: pal.danger,
          bgColor: pal.dangerSoft,
        ),
      ApplicationStatus.withdrawn => StatusPill(
          label: status.label,
          color: pal.textMuted,
          bgColor: pal.surfaceSubtle,
        ),
    };
  }

  factory StatusPill.forJob(BuildContext context, JobStatus status) {
    final pal = context.palette;
    return switch (status) {
      JobStatus.open => StatusPill(
          label: status.label,
          color: pal.success,
          bgColor: pal.successSoft,
        ),
      JobStatus.paused => StatusPill(
          label: status.label,
          color: pal.warning,
          bgColor: pal.warningSoft,
        ),
      JobStatus.pendingReview => StatusPill(
          label: status.label,
          color: pal.warning,
          bgColor: pal.warningSoft,
        ),
      JobStatus.closed || JobStatus.rejected => StatusPill(
          label: status.label,
          color: pal.danger,
          bgColor: pal.dangerSoft,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class CompanyAvatar extends StatelessWidget {
  const CompanyAvatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.useAccent = false,
  });

  final String initials;
  final double size;
  final bool useAccent;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: useAccent ? pal.accentSoft : pal.primarySoft,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: (useAccent ? pal.accent : pal.primary).withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: useAccent ? pal.accent : pal.primary,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: pal.surfaceSubtle,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: pal.textSecondary),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: pal.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    this.isSaved = false,
    this.onToggleSave,
    this.hasApplied = false,
    this.showEmployerMeta = false,
  });

  final JobPost job;
  final VoidCallback onTap;
  final bool isSaved;
  final VoidCallback? onToggleSave;
  final bool hasApplied;
  final bool showEmployerMeta;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CompanyAvatar(
                    initials: job.companyInitials,
                    useAccent: job.featured,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                job.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: pal.textPrimary,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            if (showEmployerMeta)
                              StatusPill.forJob(context, job.status)
                            else if (onToggleSave != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: onToggleSave,
                                icon: Icon(
                                  isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: isSaved ? pal.primary : pal.textMuted,
                                  size: 21,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                job.companyName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: pal.textSecondary,
                                ),
                              ),
                            ),
                            if (job.companyVerified) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: pal.accent,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  InfoChip(
                    icon: Icons.location_on_outlined,
                    label: job.location,
                  ),
                  InfoChip(
                    icon: Icons.work_outline_rounded,
                    label: job.workMode.label,
                  ),
                  InfoChip(label: job.jobType.label),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.salaryLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: pal.primary,
                      ),
                    ),
                  ),
                  if (hasApplied)
                    StatusPill(
                      label: 'Applied',
                      color: pal.success,
                      bgColor: pal.successSoft,
                      icon: Icons.check_rounded,
                    )
                  else if (showEmployerMeta)
                    Text(
                      '${job.applicantsCount} applicants',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: pal.accent,
                      ),
                    )
                  else
                    Text(
                      timeAgo(job.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: pal.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.useAccent = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool useAccent;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final fg = useAccent ? pal.accent : pal.primary;
    final bg = useAccent ? pal.accentSoft : pal.primarySoft;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: fg, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: pal.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: pal.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: pal.surfaceSubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: pal.textMuted),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: pal.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: pal.textSecondary,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      color: pal.warningSoft,
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 15, color: pal.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Demo Mode · Connect Firebase to sync live across devices',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: pal.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
