import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/enums.dart';
import '../state/direct_hire_controller.dart';
import '../state/seed_data.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _expCtrl = TextEditingController(text: '1-3 years');
  final _openingsCtrl = TextEditingController(text: '1');
  final _salaryMinCtrl = TextEditingController();
  final _salaryMaxCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _reqCtrl = TextEditingController();

  String _category = 'Engineering';
  WorkMode _workMode = WorkMode.onsite;
  JobType _jobType = JobType.fullTime;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _expCtrl.dispose();
    _openingsCtrl.dispose();
    _salaryMinCtrl.dispose();
    _salaryMaxCtrl.dispose();
    _skillsCtrl.dispose();
    _descCtrl.dispose();
    _reqCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final ctrl = DirectHireScope.of(context);
    final reqLines = _reqCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    await ctrl.createJob(
      title: _titleCtrl.text,
      description: _descCtrl.text,
      requirements: reqLines,
      skills: parseCommaList(_skillsCtrl.text),
      location: _locationCtrl.text,
      category: _category,
      workMode: _workMode,
      jobType: _jobType,
      salaryMin:
          ((double.tryParse(_salaryMinCtrl.text.trim()) ?? 0) * 100000).round(),
      salaryMax:
          ((double.tryParse(_salaryMaxCtrl.text.trim()) ?? 0) * 100000).round(),
      experienceLevel: _expCtrl.text,
      openings: int.tryParse(_openingsCtrl.text.trim()) ?? 1,
    );

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Job published and live for candidates!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        SeedData.jobCategories.where((c) => c != 'All').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Post a New Job')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Job Title',
                hintText: 'e.g. Flutter Developer, Sales Executive',
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Enter a job title'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<WorkMode>(
                    initialValue: _workMode,
                    decoration: const InputDecoration(labelText: 'Work Mode'),
                    items: WorkMode.values
                        .map(
                          (m) => DropdownMenuItem(value: m, child: Text(m.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _workMode = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<JobType>(
                    initialValue: _jobType,
                    decoration: const InputDecoration(labelText: 'Job Type'),
                    items: JobType.values
                        .map(
                          (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _jobType = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Location',
                hintText: 'e.g. Chandigarh / Remote (India)',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter location' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _salaryMinCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Min Salary (LPA)',
                      hintText: 'e.g. 6',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _salaryMaxCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Max Salary (LPA)',
                      hintText: 'e.g. 12',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Experience Level',
                      hintText: 'e.g. 1-3 years',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _openingsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Openings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _skillsCtrl,
              decoration: const InputDecoration(
                labelText: 'Skills (comma separated)',
                hintText: 'Flutter, Firebase, Dart, Sales',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Job Description',
                hintText: 'Describe the role, responsibilities, and team...',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 20)
                  ? 'Add a brief description (20+ chars)'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reqCtrl,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Requirements (one per line)',
                hintText: '2+ years experience\nGood communication skills',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _saving ? null : _publish,
              icon: const Icon(Icons.publish_rounded, size: 19),
              label: Text(_saving ? 'Publishing...' : 'Publish Job Posting'),
            ),
          ],
        ),
      ),
    );
  }
}
