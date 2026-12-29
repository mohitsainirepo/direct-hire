import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

DateTime _parseDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return DateTime.now();
}

List<String> _parseStringList(dynamic value) {
  if (value is List) {
    return value
        .map((e) => e?.toString().trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.status = AccountStatus.active,
    this.phone = '',
    this.headline = '',
    this.location = '',
    this.bio = '',
    this.skills = const [],
    this.experienceYears = 0,
    this.expectedSalary = '',
    this.resumeUrl = '',
    this.openToWork = true,
    this.companyName = '',
    this.companyIndustry = '',
    this.companySize = '',
    this.companyWebsite = '',
    this.companyLocation = '',
    this.companyDescription = '',
    this.verified = false,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final AccountStatus status;
  final String phone;
  final String headline;
  final String location;
  final String bio;
  final List<String> skills;
  final int experienceYears;
  final String expectedSalary;
  final String resumeUrl;
  final bool openToWork;

  // Employer / company fields
  final String companyName;
  final String companyIndustry;
  final String companySize;
  final String companyWebsite;
  final String companyLocation;
  final String companyDescription;
  final bool verified;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get displaySubtitle {
    if (role == UserRole.employer) {
      final parts = [
        if (companyName.isNotEmpty) companyName,
        if (companyLocation.isNotEmpty) companyLocation,
      ];
      return parts.isEmpty ? 'Employer Account' : parts.join(' • ');
    }
    if (headline.isNotEmpty) return headline;
    if (location.isNotEmpty) return location;
    return role.label;
  }

  String get initials {
    final source = role == UserRole.employer && companyName.isNotEmpty
        ? companyName
        : name;
    final words = source.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return 'DH';
    if (words.length == 1) {
      return words.first.substring(0, words.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? phone,
    String? headline,
    String? location,
    String? bio,
    List<String>? skills,
    int? experienceYears,
    String? expectedSalary,
    String? resumeUrl,
    bool? openToWork,
    String? companyName,
    String? companyIndustry,
    String? companySize,
    String? companyWebsite,
    String? companyLocation,
    String? companyDescription,
    bool? verified,
    AccountStatus? status,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      name: name ?? this.name,
      role: role,
      status: status ?? this.status,
      phone: phone ?? this.phone,
      headline: headline ?? this.headline,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      experienceYears: experienceYears ?? this.experienceYears,
      expectedSalary: expectedSalary ?? this.expectedSalary,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      openToWork: openToWork ?? this.openToWork,
      companyName: companyName ?? this.companyName,
      companyIndustry: companyIndustry ?? this.companyIndustry,
      companySize: companySize ?? this.companySize,
      companyWebsite: companyWebsite ?? this.companyWebsite,
      companyLocation: companyLocation ?? this.companyLocation,
      companyDescription: companyDescription ?? this.companyDescription,
      verified: verified ?? this.verified,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role.value,
      'status': status.value,
      'phone': phone,
      'headline': headline,
      'location': location,
      'bio': bio,
      'skills': skills,
      'experienceYears': experienceYears,
      'expectedSalary': expectedSalary,
      'resumeUrl': resumeUrl,
      'openToWork': openToWork,
      'companyName': companyName,
      'companyIndustry': companyIndustry,
      'companySize': companySize,
      'companyWebsite': companyWebsite,
      'companyLocation': companyLocation,
      'companyDescription': companyDescription,
      'verified': verified,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, {String? id}) {
    return UserProfile(
      uid: (id ?? map['uid'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      role: UserRole.fromValue(map['role']?.toString()),
      status: AccountStatus.fromValue(map['status']?.toString()),
      phone: (map['phone'] ?? '').toString(),
      headline: (map['headline'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      bio: (map['bio'] ?? '').toString(),
      skills: _parseStringList(map['skills']),
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 0,
      expectedSalary: (map['expectedSalary'] ?? '').toString(),
      resumeUrl: (map['resumeUrl'] ?? '').toString(),
      openToWork: map['openToWork'] != false,
      companyName: (map['companyName'] ?? '').toString(),
      companyIndustry: (map['companyIndustry'] ?? '').toString(),
      companySize: (map['companySize'] ?? '').toString(),
      companyWebsite: (map['companyWebsite'] ?? '').toString(),
      companyLocation: (map['companyLocation'] ?? '').toString(),
      companyDescription: (map['companyDescription'] ?? '').toString(),
      verified: map['verified'] == true,
      createdAt: map['createdAt'] != null ? _parseDate(map['createdAt']) : null,
      updatedAt: map['updatedAt'] != null ? _parseDate(map['updatedAt']) : null,
    );
  }
}

class JobPost {
  const JobPost({
    required this.id,
    required this.employerId,
    required this.companyName,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    this.companyVerified = false,
    this.requirements = const [],
    this.skills = const [],
    this.workMode = WorkMode.onsite,
    this.jobType = JobType.fullTime,
    this.salaryMin = 0,
    this.salaryMax = 0,
    this.salaryCurrency = 'INR',
    this.experienceLevel = '1-3 years',
    this.openings = 1,
    this.status = JobStatus.open,
    this.featured = false,
    this.applicantsCount = 0,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String employerId;
  final String companyName;
  final bool companyVerified;
  final String title;
  final String description;
  final List<String> requirements;
  final List<String> skills;
  final String location;
  final String category;
  final WorkMode workMode;
  final JobType jobType;
  final int salaryMin; // annual in currency units (e.g. 600000 for 6 LPA)
  final int salaryMax;
  final String salaryCurrency;
  final String experienceLevel;
  final int openings;
  final JobStatus status;
  final bool featured;
  final int applicantsCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  String get salaryLabel {
    if (salaryMin <= 0 && salaryMax <= 0) return 'Salary undisclosed';
    if (salaryCurrency == 'INR') {
      String fmtInr(int v) {
        if (v >= 100000) {
          final lpa = v / 100000;
          return lpa == lpa.roundToDouble()
              ? '₹${lpa.round()}L'
              : '₹${lpa.toStringAsFixed(1)}L';
        }
        return '₹${(v / 1000).round()}K';
      }

      if (salaryMin > 0 && salaryMax > 0) {
        return '${fmtInr(salaryMin)} – ${fmtInr(salaryMax)} / yr';
      }
      if (salaryMin > 0) return 'From ${fmtInr(salaryMin)} / yr';
      return 'Up to ${fmtInr(salaryMax)} / yr';
    }
    return '$salaryCurrency $salaryMin – $salaryMax / yr';
  }

  String get companyInitials {
    final words = companyName.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return 'CO';
    if (words.length == 1) {
      return words.first.substring(0, words.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  JobPost copyWith({
    String? title,
    String? description,
    List<String>? requirements,
    List<String>? skills,
    String? location,
    String? category,
    WorkMode? workMode,
    JobType? jobType,
    int? salaryMin,
    int? salaryMax,
    String? experienceLevel,
    int? openings,
    JobStatus? status,
    bool? featured,
    int? applicantsCount,
    DateTime? updatedAt,
  }) {
    return JobPost(
      id: id,
      employerId: employerId,
      companyName: companyName,
      companyVerified: companyVerified,
      title: title ?? this.title,
      description: description ?? this.description,
      requirements: requirements ?? this.requirements,
      skills: skills ?? this.skills,
      location: location ?? this.location,
      category: category ?? this.category,
      workMode: workMode ?? this.workMode,
      jobType: jobType ?? this.jobType,
      salaryMin: salaryMin ?? this.salaryMin,
      salaryMax: salaryMax ?? this.salaryMax,
      salaryCurrency: salaryCurrency,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      openings: openings ?? this.openings,
      status: status ?? this.status,
      featured: featured ?? this.featured,
      applicantsCount: applicantsCount ?? this.applicantsCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return {
      'id': id,
      'employerId': employerId,
      'companyName': companyName,
      'companyVerified': companyVerified,
      'title': title,
      'description': description,
      'requirements': requirements,
      'skills': skills,
      'location': location,
      'category': category,
      'workMode': workMode.value,
      'jobType': jobType.value,
      'salaryMin': salaryMin,
      'salaryMax': salaryMax,
      'salaryCurrency': salaryCurrency,
      'experienceLevel': experienceLevel,
      'openings': openings,
      'status': status.value,
      'featured': featured,
      'applicantsCount': applicantsCount,
      'createdAt': forCreate ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory JobPost.fromMap(Map<String, dynamic> map, {String? id}) {
    return JobPost(
      id: (id ?? map['id'] ?? '').toString(),
      employerId: (map['employerId'] ?? '').toString(),
      companyName: (map['companyName'] ?? 'Company').toString(),
      companyVerified: map['companyVerified'] == true,
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      requirements: _parseStringList(map['requirements']),
      skills: _parseStringList(map['skills']),
      location: (map['location'] ?? '').toString(),
      category: (map['category'] ?? 'General').toString(),
      workMode: WorkMode.fromValue(map['workMode']?.toString()),
      jobType: JobType.fromValue(map['jobType']?.toString()),
      salaryMin: (map['salaryMin'] as num?)?.toInt() ?? 0,
      salaryMax: (map['salaryMax'] as num?)?.toInt() ?? 0,
      salaryCurrency: (map['salaryCurrency'] ?? 'INR').toString(),
      experienceLevel: (map['experienceLevel'] ?? '1-3 years').toString(),
      openings: (map['openings'] as num?)?.toInt() ?? 1,
      status: JobStatus.fromValue(map['status']?.toString()),
      featured: map['featured'] == true,
      applicantsCount: (map['applicantsCount'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseDate(map['updatedAt']) : null,
    );
  }
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.employerId,
    required this.seekerId,
    required this.seekerName,
    required this.seekerEmail,
    this.seekerPhone = '',
    this.seekerHeadline = '',
    this.seekerLocation = '',
    this.seekerSkills = const [],
    this.seekerExperienceYears = 0,
    this.resumeUrl = '',
    this.coverLetter = '',
    this.status = ApplicationStatus.submitted,
    this.employerNote = '',
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String employerId;
  final String seekerId;
  final String seekerName;
  final String seekerEmail;
  final String seekerPhone;
  final String seekerHeadline;
  final String seekerLocation;
  final List<String> seekerSkills;
  final int seekerExperienceYears;
  final String resumeUrl;
  final String coverLetter;
  final ApplicationStatus status;
  final String employerNote;
  final DateTime createdAt;
  final DateTime? updatedAt;

  JobApplication copyWith({
    ApplicationStatus? status,
    String? employerNote,
    DateTime? updatedAt,
  }) {
    return JobApplication(
      id: id,
      jobId: jobId,
      jobTitle: jobTitle,
      companyName: companyName,
      employerId: employerId,
      seekerId: seekerId,
      seekerName: seekerName,
      seekerEmail: seekerEmail,
      seekerPhone: seekerPhone,
      seekerHeadline: seekerHeadline,
      seekerLocation: seekerLocation,
      seekerSkills: seekerSkills,
      seekerExperienceYears: seekerExperienceYears,
      resumeUrl: resumeUrl,
      coverLetter: coverLetter,
      status: status ?? this.status,
      employerNote: employerNote ?? this.employerNote,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return {
      'id': id,
      'jobId': jobId,
      'jobTitle': jobTitle,
      'companyName': companyName,
      'employerId': employerId,
      'seekerId': seekerId,
      'seekerName': seekerName,
      'seekerEmail': seekerEmail,
      'seekerPhone': seekerPhone,
      'seekerHeadline': seekerHeadline,
      'seekerLocation': seekerLocation,
      'seekerSkills': seekerSkills,
      'seekerExperienceYears': seekerExperienceYears,
      'resumeUrl': resumeUrl,
      'coverLetter': coverLetter,
      'status': status.value,
      'employerNote': employerNote,
      'createdAt': forCreate ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory JobApplication.fromMap(Map<String, dynamic> map, {String? id}) {
    return JobApplication(
      id: (id ?? map['id'] ?? '').toString(),
      jobId: (map['jobId'] ?? '').toString(),
      jobTitle: (map['jobTitle'] ?? '').toString(),
      companyName: (map['companyName'] ?? '').toString(),
      employerId: (map['employerId'] ?? '').toString(),
      seekerId: (map['seekerId'] ?? '').toString(),
      seekerName: (map['seekerName'] ?? '').toString(),
      seekerEmail: (map['seekerEmail'] ?? '').toString(),
      seekerPhone: (map['seekerPhone'] ?? '').toString(),
      seekerHeadline: (map['seekerHeadline'] ?? '').toString(),
      seekerLocation: (map['seekerLocation'] ?? '').toString(),
      seekerSkills: _parseStringList(map['seekerSkills']),
      seekerExperienceYears: (map['seekerExperienceYears'] as num?)?.toInt() ?? 0,
      resumeUrl: (map['resumeUrl'] ?? '').toString(),
      coverLetter: (map['coverLetter'] ?? '').toString(),
      status: ApplicationStatus.fromValue(map['status']?.toString()),
      employerNote: (map['employerNote'] ?? '').toString(),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseDate(map['updatedAt']) : null,
    );
  }
}

class ConversationThread {
  const ConversationThread({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.employerId,
    required this.employerName,
    required this.seekerId,
    required this.seekerName,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.lastSenderId,
    this.unreadByEmployer = 0,
    this.unreadBySeeker = 0,
  });

  final String id;
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String employerId;
  final String employerName;
  final String seekerId;
  final String seekerName;
  final String lastMessage;
  final DateTime lastMessageAt;
  final String lastSenderId;
  final int unreadByEmployer;
  final int unreadBySeeker;

  ConversationThread copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    String? lastSenderId,
    int? unreadByEmployer,
    int? unreadBySeeker,
  }) {
    return ConversationThread(
      id: id,
      jobId: jobId,
      jobTitle: jobTitle,
      companyName: companyName,
      employerId: employerId,
      employerName: employerName,
      seekerId: seekerId,
      seekerName: seekerName,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      unreadByEmployer: unreadByEmployer ?? this.unreadByEmployer,
      unreadBySeeker: unreadBySeeker ?? this.unreadBySeeker,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jobId': jobId,
      'jobTitle': jobTitle,
      'companyName': companyName,
      'employerId': employerId,
      'employerName': employerName,
      'seekerId': seekerId,
      'seekerName': seekerName,
      'lastMessage': lastMessage,
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'lastSenderId': lastSenderId,
      'unreadByEmployer': unreadByEmployer,
      'unreadBySeeker': unreadBySeeker,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory ConversationThread.fromMap(Map<String, dynamic> map, {String? id}) {
    return ConversationThread(
      id: (id ?? map['id'] ?? '').toString(),
      jobId: (map['jobId'] ?? '').toString(),
      jobTitle: (map['jobTitle'] ?? '').toString(),
      companyName: (map['companyName'] ?? '').toString(),
      employerId: (map['employerId'] ?? '').toString(),
      employerName: (map['employerName'] ?? '').toString(),
      seekerId: (map['seekerId'] ?? '').toString(),
      seekerName: (map['seekerName'] ?? '').toString(),
      lastMessage: (map['lastMessage'] ?? '').toString(),
      lastMessageAt: _parseDate(map['lastMessageAt']),
      lastSenderId: (map['lastSenderId'] ?? '').toString(),
      unreadByEmployer: (map['unreadByEmployer'] as num?)?.toInt() ?? 0,
      unreadBySeeker: (map['unreadBySeeker'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String senderName;
  final UserRole senderRole;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole.value,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map, {String? id}) {
    return ChatMessage(
      id: (id ?? map['id'] ?? '').toString(),
      senderId: (map['senderId'] ?? '').toString(),
      senderName: (map['senderName'] ?? '').toString(),
      senderRole: UserRole.fromValue(map['senderRole']?.toString()),
      text: (map['text'] ?? '').toString(),
      createdAt: _parseDate(map['createdAt']),
    );
  }
}

/// Optional remote config document (`app_config/release`) editable from the
/// upcoming React Admin Panel for maintenance banners or forced updates.
class RemoteAppConfig {
  const RemoteAppConfig({
    this.maintenanceMode = false,
    this.maintenanceMessage = '',
    this.latestVersionName = '',
    this.latestVersionCode = 0,
    this.apkUrl = '',
    this.changelog = '',
    this.forceUpdate = false,
  });

  final bool maintenanceMode;
  final String maintenanceMessage;
  final String latestVersionName;
  final int latestVersionCode;
  final String apkUrl;
  final String changelog;
  final bool forceUpdate;

  factory RemoteAppConfig.fromMap(Map<String, dynamic> map) {
    return RemoteAppConfig(
      maintenanceMode: map['maintenanceMode'] == true,
      maintenanceMessage: (map['maintenanceMessage'] ?? '').toString(),
      latestVersionName: (map['latestVersionName'] ?? '').toString(),
      latestVersionCode: (map['latestVersionCode'] as num?)?.toInt() ?? 0,
      apkUrl: (map['apkUrl'] ?? '').toString(),
      changelog: (map['changelog'] ?? '').toString(),
      forceUpdate: map['forceUpdate'] == true,
    );
  }
}
