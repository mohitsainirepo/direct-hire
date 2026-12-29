enum UserRole {
  jobSeeker('job_seeker', 'Job Seeker'),
  employer('employer', 'Employer'),
  staff('staff', 'Staff'),
  admin('admin', 'Admin');

  const UserRole(this.value, this.label);
  final String value;
  final String label;

  bool get isAdminOrStaff => this == UserRole.admin || this == UserRole.staff;

  static UserRole fromValue(String? value) {
    return UserRole.values.firstWhere(
      (r) => r.value == value,
      orElse: () => UserRole.jobSeeker,
    );
  }
}

enum AccountStatus {
  active('active', 'Active'),
  pending('pending', 'Pending Review'),
  suspended('suspended', 'Suspended');

  const AccountStatus(this.value, this.label);
  final String value;
  final String label;

  static AccountStatus fromValue(String? value) {
    return AccountStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => AccountStatus.active,
    );
  }
}

enum WorkMode {
  onsite('onsite', 'On-site'),
  hybrid('hybrid', 'Hybrid'),
  remote('remote', 'Remote');

  const WorkMode(this.value, this.label);
  final String value;
  final String label;

  static WorkMode fromValue(String? value) {
    return WorkMode.values.firstWhere(
      (m) => m.value == value,
      orElse: () => WorkMode.onsite,
    );
  }
}

enum JobType {
  fullTime('full_time', 'Full-time'),
  partTime('part_time', 'Part-time'),
  contract('contract', 'Contract'),
  internship('internship', 'Internship');

  const JobType(this.value, this.label);
  final String value;
  final String label;

  static JobType fromValue(String? value) {
    return JobType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => JobType.fullTime,
    );
  }
}

enum JobStatus {
  open('open', 'Open'),
  paused('paused', 'Paused'),
  closed('closed', 'Closed'),
  pendingReview('pending_review', 'Pending Review'),
  rejected('rejected', 'Rejected');

  const JobStatus(this.value, this.label);
  final String value;
  final String label;

  static JobStatus fromValue(String? value) {
    return JobStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => JobStatus.open,
    );
  }
}

enum ApplicationStatus {
  submitted('submitted', 'Applied'),
  reviewing('reviewing', 'Reviewing'),
  shortlisted('shortlisted', 'Shortlisted'),
  interview('interview', 'Interview'),
  hired('hired', 'Hired'),
  rejected('rejected', 'Rejected'),
  withdrawn('withdrawn', 'Withdrawn');

  const ApplicationStatus(this.value, this.label);
  final String value;
  final String label;

  static ApplicationStatus fromValue(String? value) {
    return ApplicationStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => ApplicationStatus.submitted,
    );
  }
}
