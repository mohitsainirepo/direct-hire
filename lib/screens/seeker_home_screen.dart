import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../state/seed_data.dart';
import '../widgets/common_widgets.dart';
import 'job_detail_screen.dart';

class SeekerHomeScreen extends StatefulWidget {
  const SeekerHomeScreen({super.key});

  @override
  State<SeekerHomeScreen> createState() => _SeekerHomeScreenState();
}

class _SeekerHomeScreenState extends State<SeekerHomeScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  WorkMode? _selectedWorkMode;
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ctrl = DirectHireScope.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();

    final baseList = _savedOnly ? ctrl.savedJobs : ctrl.openJobs;
    final filtered = baseList.where((job) {
      if (_selectedCategory != 'All' && job.category != _selectedCategory) {
        return false;
      }
      if (_selectedWorkMode != null && job.workMode != _selectedWorkMode) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack = [
          job.title,
          job.companyName,
          job.location,
          job.category,
          ...job.skills,
        ].join(' ').toLowerCase();
        return haystack.contains(query);
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search jobs, skills, or companies',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: _savedOnly ? 'Show all jobs' : 'Saved jobs',
                style: IconButton.styleFrom(
                  backgroundColor:
                      _savedOnly ? pal.primarySoft : pal.surfaceSubtle,
                  foregroundColor:
                      _savedOnly ? pal.primary : pal.textSecondary,
                ),
                onPressed: () => setState(() => _savedOnly = !_savedOnly),
                icon: Icon(
                  _savedOnly
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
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
            itemCount: SeedData.jobCategories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = SeedData.jobCategories[index];
              final selected = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat),
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? pal.primary : pal.textSecondary,
                ),
                selectedColor: pal.primarySoft,
                backgroundColor: pal.surface,
                side: BorderSide(
                  color: selected ? pal.primary : pal.border,
                ),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  _savedOnly
                      ? '${filtered.length} saved jobs'
                      : '${filtered.length} direct openings',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: pal.textSecondary,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: WorkMode.values.map((mode) {
                    final active = _selectedWorkMode == mode;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(
                        () => _selectedWorkMode = active ? null : mode,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active ? pal.accentSoft : pal.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: active ? pal.accent : pal.border,
                          ),
                        ),
                        child: Text(
                          mode.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: active ? pal.accent : pal.textMuted,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(
                  icon: _savedOnly
                      ? Icons.bookmark_border_rounded
                      : Icons.work_off_outlined,
                  title: _savedOnly ? 'No saved jobs yet' : 'No matching jobs',
                  subtitle: _savedOnly
                      ? 'Bookmark roles you like so you can apply later.'
                      : 'Try clearing your search or switching category filters.',
                  actionLabel:
                      (_selectedCategory != 'All' ||
                              _selectedWorkMode != null ||
                              query.isNotEmpty ||
                              _savedOnly)
                          ? 'Reset Filters'
                          : null,
                  onAction: () => setState(() {
                    _searchCtrl.clear();
                    _selectedCategory = 'All';
                    _selectedWorkMode = null;
                    _savedOnly = false;
                  }),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 11),
                  itemBuilder: (context, index) {
                    final job = filtered[index];
                    return JobCard(
                      job: job,
                      isSaved: ctrl.isJobSaved(job.id),
                      hasApplied: ctrl.hasApplied(job.id),
                      onToggleSave: () => ctrl.toggleSaveJob(job.id),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => JobDetailScreen(job: job),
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
