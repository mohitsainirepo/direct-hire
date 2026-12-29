import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/firebase_bootstrap.dart';
import '../core/services/app_updater_service.dart';
import '../models/app_models.dart';
import '../models/enums.dart';
import 'seed_data.dart';

class DirectHireScope extends InheritedNotifier<DirectHireController> {
  const DirectHireScope({
    super.key,
    required DirectHireController controller,
    required super.child,
  }) : super(notifier: controller);

  static DirectHireController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DirectHireScope>();
    assert(scope != null, 'DirectHireScope not found in widget tree');
    return scope!.notifier!;
  }
}

class DirectHireController extends ChangeNotifier {
  static const String _prefThemeMode = 'dh_theme_mode';
  static const String _prefSavedJobs = 'dh_saved_jobs';

  bool get isLiveFirebase => FirebaseBootstrap.isReady;

  bool _isBooting = true;
  bool get isBooting => _isBooting;

  UserProfile? _currentUser;
  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  RemoteAppConfig? _remoteConfig;
  RemoteAppConfig? get remoteConfig => _remoteConfig;

  UpdateCheckResult? _latestUpdateResult;
  UpdateCheckResult? get latestUpdateResult => _latestUpdateResult;

  List<JobPost> _jobs = [];
  List<JobApplication> _applications = [];
  List<ConversationThread> _conversations = [];
  final Map<String, List<ChatMessage>> _messages = {};
  final Set<String> _savedJobIds = {};

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _configSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _jobsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _appsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _convSub;

  List<JobPost> get allJobs => List.unmodifiable(_jobs);
  List<JobPost> get openJobs =>
      _jobs.where((j) => j.status == JobStatus.open).toList(growable: false);

  List<JobPost> get myPostedJobs {
    final uid = _currentUser?.uid;
    if (uid == null) return const [];
    return _jobs.where((j) => j.employerId == uid).toList(growable: false);
  }

  List<JobApplication> get myApplications {
    final uid = _currentUser?.uid;
    if (uid == null) return const [];
    return _applications.where((a) => a.seekerId == uid).toList(growable: false);
  }

  List<JobApplication> get receivedApplications {
    final uid = _currentUser?.uid;
    if (uid == null) return const [];
    return _applications
        .where((a) => a.employerId == uid)
        .toList(growable: false);
  }

  List<JobApplication> applicationsForJob(String jobId) {
    return _applications
        .where((a) => a.jobId == jobId)
        .toList(growable: false);
  }

  bool hasApplied(String jobId) {
    final uid = _currentUser?.uid;
    if (uid == null) return false;
    return _applications.any(
      (a) =>
          a.jobId == jobId &&
          a.seekerId == uid &&
          a.status != ApplicationStatus.withdrawn,
    );
  }

  JobApplication? myApplicationForJob(String jobId) {
    final uid = _currentUser?.uid;
    if (uid == null) return null;
    for (final app in _applications) {
      if (app.jobId == jobId && app.seekerId == uid) return app;
    }
    return null;
  }

  Set<String> get savedJobIds => Set.unmodifiable(_savedJobIds);
  bool isJobSaved(String jobId) => _savedJobIds.contains(jobId);

  List<JobPost> get savedJobs => _jobs
      .where((j) => _savedJobIds.contains(j.id))
      .toList(growable: false);

  List<ConversationThread> get myConversations {
    final user = _currentUser;
    if (user == null) return const [];
    final list = _conversations
        .where((c) => c.employerId == user.uid || c.seekerId == user.uid)
        .toList();
    list.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return list;
  }

  int get totalUnreadMessages {
    final user = _currentUser;
    if (user == null) return 0;
    int sum = 0;
    for (final c in myConversations) {
      sum += user.role == UserRole.employer
          ? c.unreadByEmployer
          : c.unreadBySeeker;
    }
    return sum;
  }

  List<ChatMessage> messagesForConversation(String conversationId) {
    return List.unmodifiable(_messages[conversationId] ?? const []);
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_prefThemeMode);
    if (savedTheme == 'dark') _themeMode = ThemeMode.dark;
    if (savedTheme == 'light') _themeMode = ThemeMode.light;
    final savedIds = prefs.getStringList(_prefSavedJobs) ?? const [];
    _savedJobIds.addAll(savedIds);

    final firebaseReady = await FirebaseBootstrap.tryInitialize();
    if (firebaseReady) {
      _subscribeRemoteConfig();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
        if (user == null) {
          _clearDataSubscriptions();
          _currentUser = null;
          _jobs = [];
          _applications = [];
          _conversations = [];
          _messages.clear();
          _isBooting = false;
          notifyListeners();
          return;
        }
        await _loadFirebaseUserProfile(user.uid, user.email ?? '');
        _subscribeLiveCollections();
        _isBooting = false;
        notifyListeners();
      });
    } else {
      _loadSeedData();
      _isBooting = false;
      notifyListeners();
    }
  }

  void _loadSeedData() {
    _jobs = SeedData.jobs();
    _applications = SeedData.applications();
    _conversations = SeedData.conversations();
    _messages
      ..clear()
      ..addAll(SeedData.messages());
  }

  void _subscribeRemoteConfig() {
    _configSub?.cancel();
    _configSub = FirebaseFirestore.instance
        .collection('app_config')
        .doc('release')
        .snapshots()
        .listen((snap) {
      if (snap.exists && snap.data() != null) {
        _remoteConfig = RemoteAppConfig.fromMap(snap.data()!);
        notifyListeners();
      }
    }, onError: (_) {});
  }

  Future<void> _loadFirebaseUserProfile(String uid, String email) async {
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      _currentUser = UserProfile.fromMap(doc.data()!, id: uid);
    } else {
      _currentUser = UserProfile(
        uid: uid,
        email: email,
        name: email.split('@').first,
        role: UserRole.jobSeeker,
      );
    }
  }

  void _subscribeLiveCollections() {
    _clearDataSubscriptions();
    final user = _currentUser;
    if (user == null) return;
    final db = FirebaseFirestore.instance;

    _jobsSub = db
        .collection('jobs')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      _jobs = snap.docs
          .map((d) => JobPost.fromMap(d.data(), id: d.id))
          .toList();
      notifyListeners();
    }, onError: (_) {});

    final appsQuery = user.role == UserRole.employer
        ? db.collection('applications').where('employerId', isEqualTo: user.uid)
        : db.collection('applications').where('seekerId', isEqualTo: user.uid);

    _appsSub = appsQuery.snapshots().listen((snap) {
      final list = snap.docs
          .map((d) => JobApplication.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _applications = list;
      notifyListeners();
    }, onError: (_) {});

    final convQuery = user.role == UserRole.employer
        ? db.collection('conversations').where('employerId', isEqualTo: user.uid)
        : db.collection('conversations').where('seekerId', isEqualTo: user.uid);

    _convSub = convQuery.snapshots().listen((snap) {
      _conversations = snap.docs
          .map((d) => ConversationThread.fromMap(d.data(), id: d.id))
          .toList();
      notifyListeners();
    }, onError: (_) {});
  }

  void _clearDataSubscriptions() {
    _jobsSub?.cancel();
    _appsSub?.cancel();
    _convSub?.cancel();
    _jobsSub = null;
    _appsSub = null;
    _convSub = null;
  }

  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    if (!isLiveFirebase) {
      return Stream.value(messagesForConversation(conversationId));
    }
    return FirebaseFirestore.instance
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => ChatMessage.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  // ---------- Preferences & Updates ----------

  Future<void> toggleThemeMode() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefThemeMode,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> toggleSaveJob(String jobId) async {
    if (_savedJobIds.contains(jobId)) {
      _savedJobIds.remove(jobId);
    } else {
      _savedJobIds.add(jobId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefSavedJobs, _savedJobIds.toList());
  }

  Future<UpdateCheckResult> checkForUpdates() async {
    final result = await AppUpdaterService.checkForUpdate(
      remoteConfig: _remoteConfig,
    );
    _latestUpdateResult = result;
    notifyListeners();
    return result;
  }

  // ---------- Authentication ----------

  void enterDemoMode(UserRole role) {
    if (_jobs.isEmpty) _loadSeedData();
    _currentUser = role == UserRole.employer
        ? SeedData.demoEmployer()
        : SeedData.demoSeeker();
    notifyListeners();
  }

  void switchDemoRole() {
    if (isLiveFirebase || _currentUser == null) return;
    final nextRole = _currentUser!.role == UserRole.employer
        ? UserRole.jobSeeker
        : UserRole.employer;
    enterDemoMode(nextRole);
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (!isLiveFirebase) {
      enterDemoMode(
        email.toLowerCase().contains('hiring') ||
                email.toLowerCase().contains('hr') ||
                email.toLowerCase().contains('employer')
            ? UserRole.employer
            : UserRole.jobSeeker,
      );
      return null;
    }
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not sign in.';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String companyName = '',
    String phone = '',
  }) async {
    if (!isLiveFirebase) {
      _currentUser = UserProfile(
        uid: 'demo-${role.value}-${DateTime.now().millisecondsSinceEpoch}',
        email: email.trim(),
        name: name.trim(),
        role: role,
        phone: phone.trim(),
        companyName: role == UserRole.employer ? companyName.trim() : '',
        verified: false,
        createdAt: DateTime.now(),
      );
      notifyListeners();
      return null;
    }
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final profile = UserProfile(
        uid: uid,
        email: email.trim(),
        name: name.trim(),
        role: role == UserRole.employer ? UserRole.employer : UserRole.jobSeeker,
        phone: phone.trim(),
        companyName: role == UserRole.employer ? companyName.trim() : '',
        createdAt: DateTime.now(),
      );
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(profile.toMap());
      _currentUser = profile;
      _subscribeLiveCollections();
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not create account.';
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    if (isLiveFirebase) {
      await FirebaseAuth.instance.signOut();
    } else {
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> updateProfile(UserProfile updated) async {
    _currentUser = updated.copyWith(updatedAt: DateTime.now());
    notifyListeners();
    if (isLiveFirebase) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(updated.uid)
          .set(updated.toMap(), SetOptions(merge: true));
    }
  }

  // ---------- Jobs ----------

  Future<JobPost> createJob({
    required String title,
    required String description,
    required List<String> requirements,
    required List<String> skills,
    required String location,
    required String category,
    required WorkMode workMode,
    required JobType jobType,
    required int salaryMin,
    required int salaryMax,
    required String experienceLevel,
    required int openings,
  }) async {
    final user = _currentUser!;
    final id = isLiveFirebase
        ? FirebaseFirestore.instance.collection('jobs').doc().id
        : 'job-${DateTime.now().millisecondsSinceEpoch}';

    final job = JobPost(
      id: id,
      employerId: user.uid,
      companyName:
          user.companyName.isNotEmpty ? user.companyName : user.name,
      companyVerified: user.verified,
      title: title.trim(),
      description: description.trim(),
      requirements: requirements,
      skills: skills,
      location: location.trim(),
      category: category,
      workMode: workMode,
      jobType: jobType,
      salaryMin: salaryMin,
      salaryMax: salaryMax,
      experienceLevel: experienceLevel.trim(),
      openings: openings,
      status: JobStatus.open,
      createdAt: DateTime.now(),
    );

    if (isLiveFirebase) {
      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(id)
          .set(job.toMap(forCreate: true));
    } else {
      _jobs = [job, ..._jobs];
      notifyListeners();
    }
    return job;
  }

  Future<void> updateJobStatus(String jobId, JobStatus status) async {
    if (isLiveFirebase) {
      await FirebaseFirestore.instance.collection('jobs').doc(jobId).update({
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      _jobs = _jobs
          .map(
            (j) => j.id == jobId
                ? j.copyWith(status: status, updatedAt: DateTime.now())
                : j,
          )
          .toList();
      notifyListeners();
    }
  }

  Future<void> deleteJob(String jobId) async {
    if (isLiveFirebase) {
      await FirebaseFirestore.instance.collection('jobs').doc(jobId).delete();
    } else {
      _jobs = _jobs.where((j) => j.id != jobId).toList();
      _applications = _applications.where((a) => a.jobId != jobId).toList();
      notifyListeners();
    }
  }

  // ---------- Applications ----------

  Future<String?> applyToJob({
    required JobPost job,
    required String coverLetter,
    required String resumeUrl,
    required String phone,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Please sign in first.';
    if (hasApplied(job.id)) return 'You have already applied for this job.';

    final appId = '${job.id}_${user.uid}';
    final application = JobApplication(
      id: appId,
      jobId: job.id,
      jobTitle: job.title,
      companyName: job.companyName,
      employerId: job.employerId,
      seekerId: user.uid,
      seekerName: user.name,
      seekerEmail: user.email,
      seekerPhone: phone.trim().isNotEmpty ? phone.trim() : user.phone,
      seekerHeadline: user.headline,
      seekerLocation: user.location,
      seekerSkills: user.skills,
      seekerExperienceYears: user.experienceYears,
      resumeUrl: resumeUrl.trim().isNotEmpty ? resumeUrl.trim() : user.resumeUrl,
      coverLetter: coverLetter.trim(),
      status: ApplicationStatus.submitted,
      createdAt: DateTime.now(),
    );

    if (isLiveFirebase) {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      batch.set(
        db.collection('applications').doc(appId),
        application.toMap(forCreate: true),
      );
      batch.update(db.collection('jobs').doc(job.id), {
        'applicantsCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } else {
      _applications = [application, ..._applications];
      _jobs = _jobs
          .map(
            (j) => j.id == job.id
                ? j.copyWith(applicantsCount: j.applicantsCount + 1)
                : j,
          )
          .toList();
      notifyListeners();
    }
    return null;
  }

  Future<void> updateApplicationStatus({
    required String applicationId,
    required ApplicationStatus status,
    String? employerNote,
  }) async {
    if (isLiveFirebase) {
      final update = <String, dynamic>{
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (employerNote != null) update['employerNote'] = employerNote.trim();
      await FirebaseFirestore.instance
          .collection('applications')
          .doc(applicationId)
          .update(update);
    } else {
      _applications = _applications
          .map(
            (a) => a.id == applicationId
                ? a.copyWith(
                    status: status,
                    employerNote: employerNote ?? a.employerNote,
                    updatedAt: DateTime.now(),
                  )
                : a,
          )
          .toList();
      notifyListeners();
    }
  }

  // ---------- Direct Messaging ----------

  Future<ConversationThread> openOrCreateConversation({
    required String jobId,
    required String jobTitle,
    required String companyName,
    required String employerId,
    required String employerName,
    required String seekerId,
    required String seekerName,
  }) async {
    final convId = '${jobId}_$seekerId';
    for (final c in _conversations) {
      if (c.id == convId) return c;
    }

    final thread = ConversationThread(
      id: convId,
      jobId: jobId,
      jobTitle: jobTitle,
      companyName: companyName,
      employerId: employerId,
      employerName: employerName,
      seekerId: seekerId,
      seekerName: seekerName,
      lastMessage: 'Conversation started',
      lastMessageAt: DateTime.now(),
      lastSenderId: _currentUser?.uid ?? '',
    );

    if (isLiveFirebase) {
      final ref =
          FirebaseFirestore.instance.collection('conversations').doc(convId);
      final existing = await ref.get();
      if (!existing.exists) {
        await ref.set(thread.toMap());
      } else if (existing.data() != null) {
        return ConversationThread.fromMap(existing.data()!, id: convId);
      }
    } else {
      _conversations = [thread, ..._conversations];
      _messages.putIfAbsent(convId, () => []);
      notifyListeners();
    }
    return thread;
  }

  Future<void> markConversationRead(String conversationId) async {
    final user = _currentUser;
    if (user == null) return;
    final field =
        user.role == UserRole.employer ? 'unreadByEmployer' : 'unreadBySeeker';

    if (isLiveFirebase) {
      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(conversationId)
          .update({field: 0}).catchError((_) {});
    } else {
      _conversations = _conversations.map((c) {
        if (c.id != conversationId) return c;
        return user.role == UserRole.employer
            ? c.copyWith(unreadByEmployer: 0)
            : c.copyWith(unreadBySeeker: 0);
      }).toList();
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final user = _currentUser;
    final trimmed = text.trim();
    if (user == null || trimmed.isEmpty) return;

    final now = DateTime.now();
    final msgId = isLiveFirebase
        ? FirebaseFirestore.instance
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .doc()
            .id
        : 'msg-${now.millisecondsSinceEpoch}';

    final message = ChatMessage(
      id: msgId,
      senderId: user.uid,
      senderName: user.role == UserRole.employer && user.companyName.isNotEmpty
          ? user.companyName
          : user.name,
      senderRole: user.role,
      text: trimmed,
      createdAt: now,
    );

    if (isLiveFirebase) {
      final db = FirebaseFirestore.instance;
      final convRef = db.collection('conversations').doc(conversationId);
      final batch = db.batch();
      batch.set(convRef.collection('messages').doc(msgId), message.toMap());
      batch.update(convRef, {
        'lastMessage': trimmed,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': user.uid,
        if (user.role == UserRole.employer)
          'unreadBySeeker': FieldValue.increment(1)
        else
          'unreadByEmployer': FieldValue.increment(1),
      });
      await batch.commit();
    } else {
      final list = List<ChatMessage>.from(_messages[conversationId] ?? []);
      list.add(message);
      _messages[conversationId] = list;
      _conversations = _conversations.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(
          lastMessage: trimmed,
          lastMessageAt: now,
          lastSenderId: user.uid,
          unreadByEmployer: user.role == UserRole.employer
              ? c.unreadByEmployer
              : c.unreadByEmployer + 1,
          unreadBySeeker: user.role == UserRole.employer
              ? c.unreadBySeeker + 1
              : c.unreadBySeeker,
        );
      }).toList();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _configSub?.cancel();
    _clearDataSubscriptions();
    super.dispose();
  }
}
