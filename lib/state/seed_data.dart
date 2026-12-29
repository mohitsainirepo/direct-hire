import '../models/app_models.dart';
import '../models/enums.dart';

class SeedData {
  SeedData._();

  static const String demoSeekerUid = 'demo-seeker-1';
  static const String demoEmployerUid = 'demo-employer-1';

  static final List<String> jobCategories = [
    'All',
    'Engineering',
    'Sales & Growth',
    'Design',
    'Operations',
    'Finance',
    'Marketing',
    'Support',
  ];

  static UserProfile demoSeeker() => UserProfile(
        uid: demoSeekerUid,
        email: 'arjun.mehta@example.com',
        name: 'Arjun Mehta',
        role: UserRole.jobSeeker,
        phone: '+91 98765 43210',
        headline: 'Flutter & Mobile App Developer',
        location: 'Chandigarh',
        bio:
            '3+ years building fast Android and iOS apps with Flutter, Firebase, and clean REST integrations. Looking to join a product team directly.',
        skills: const ['Flutter', 'Dart', 'Firebase', 'REST APIs', 'Git', 'UI/UX'],
        experienceYears: 3,
        expectedSalary: '₹8L – ₹12L / yr',
        resumeUrl: 'https://example.com/resumes/arjun-mehta.pdf',
        openToWork: true,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
      );

  static UserProfile demoEmployer() => UserProfile(
        uid: demoEmployerUid,
        email: 'hiring@nexustech.in',
        name: 'Priya Sharma',
        role: UserRole.employer,
        phone: '+91 98111 22334',
        companyName: 'NexusTech Solutions',
        companyIndustry: 'Software & SaaS',
        companySize: '50–200 employees',
        companyWebsite: 'https://nexustech.in',
        companyLocation: 'Mohali, Punjab',
        companyDescription:
            'Fast-growing B2B product company building workflow tools for Indian MSMEs and logistics teams.',
        verified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
      );

  static List<JobPost> jobs() {
    final now = DateTime.now();
    return [
      JobPost(
        id: 'job-101',
        employerId: demoEmployerUid,
        companyName: 'NexusTech Solutions',
        companyVerified: true,
        title: 'Senior Flutter Developer',
        description:
            'Own our flagship Android & iOS mobile app used by 40,000+ businesses across India. You will work directly with the founders and product designers to ship weekly updates.',
        requirements: const [
          '2+ years shipping production Flutter apps',
          'Strong experience with Firebase Auth & Cloud Firestore',
          'Comfortable with state management, caching, and offline UX',
          'Bonus: Kotlin/Android MethodChannel experience',
        ],
        skills: const ['Flutter', 'Dart', 'Firebase', 'Firestore', 'Android'],
        location: 'Mohali, Punjab',
        category: 'Engineering',
        workMode: WorkMode.hybrid,
        jobType: JobType.fullTime,
        salaryMin: 900000,
        salaryMax: 1500000,
        experienceLevel: '2-5 years',
        openings: 2,
        status: JobStatus.open,
        featured: true,
        applicantsCount: 3,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      JobPost(
        id: 'job-102',
        employerId: 'emp-2',
        companyName: 'GreenField Agro Labs',
        companyVerified: true,
        title: 'Regional Sales Executive',
        description:
            'Build direct distributor and retailer relationships across Punjab and Haryana. Attractive travel allowance and performance incentives paid monthly.',
        requirements: const [
          '1+ year in B2B or field sales',
          'Fluent in Hindi, Punjabi, and English',
          'Own two-wheeler preferred for client visits',
        ],
        skills: const ['B2B Sales', 'Negotiation', 'CRM', 'Field Operations'],
        location: 'Ludhiana, Punjab',
        category: 'Sales & Growth',
        workMode: WorkMode.onsite,
        jobType: JobType.fullTime,
        salaryMin: 420000,
        salaryMax: 650000,
        experienceLevel: '1-3 years',
        openings: 4,
        status: JobStatus.open,
        featured: true,
        applicantsCount: 8,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      JobPost(
        id: 'job-103',
        employerId: demoEmployerUid,
        companyName: 'NexusTech Solutions',
        companyVerified: true,
        title: 'Product Designer (UI/UX)',
        description:
            'Craft intuitive mobile and web admin dashboards for our growing suite of business products. Design systems, Figma prototyping, and quick user testing.',
        requirements: const [
          'Strong mobile + web dashboard portfolio',
          'Proficiency in Figma components & auto-layout',
          'Ability to collaborate directly with engineers',
        ],
        skills: const ['Figma', 'UI/UX', 'Design Systems', 'Prototyping'],
        location: 'Remote (India)',
        category: 'Design',
        workMode: WorkMode.remote,
        jobType: JobType.fullTime,
        salaryMin: 700000,
        salaryMax: 1200000,
        experienceLevel: '1-4 years',
        openings: 1,
        status: JobStatus.open,
        featured: false,
        applicantsCount: 2,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      JobPost(
        id: 'job-104',
        employerId: 'emp-3',
        companyName: 'FinPulse Capital',
        companyVerified: true,
        title: 'Accounts & GST Executive',
        description:
            'Manage daily bookkeeping, GST filings, vendor reconciliations, and monthly MIS reports for our fintech operations.',
        requirements: const [
          'B.Com / M.Com with hands-on Tally & Excel experience',
          'Solid understanding of GST returns and TDS',
          'High attention to detail and deadline discipline',
        ],
        skills: const ['Tally Prime', 'GST Filing', 'Excel', 'Accounting'],
        location: 'Delhi NCR',
        category: 'Finance',
        workMode: WorkMode.onsite,
        jobType: JobType.fullTime,
        salaryMin: 360000,
        salaryMax: 540000,
        experienceLevel: '1-3 years',
        openings: 2,
        status: JobStatus.open,
        featured: false,
        applicantsCount: 5,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      JobPost(
        id: 'job-105',
        employerId: 'emp-4',
        companyName: 'SwiftRoute Logistics',
        companyVerified: false,
        title: 'Warehouse Operations Coordinator',
        description:
            'Coordinate daily dispatch schedules, stock counts, and fleet handovers at our Bengaluru fulfillment hub.',
        requirements: const [
          'Experience in dispatch or inventory operations',
          'Comfortable using mobile stock apps and spreadsheets',
        ],
        skills: const ['Inventory', 'Dispatch', 'Operations', 'Excel'],
        location: 'Bengaluru, Karnataka',
        category: 'Operations',
        workMode: WorkMode.onsite,
        jobType: JobType.fullTime,
        salaryMin: 300000,
        salaryMax: 480000,
        experienceLevel: '0-2 years',
        openings: 3,
        status: JobStatus.open,
        featured: false,
        applicantsCount: 11,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      JobPost(
        id: 'job-106',
        employerId: 'emp-5',
        companyName: 'BrightScale Digital',
        companyVerified: true,
        title: 'Performance Marketing Intern',
        description:
            'Learn Meta Ads, Google Ads, and conversion analytics directly with senior strategists. Full-time conversion offer based on performance.',
        requirements: const [
          'Final-year student or recent graduate',
          'Curiosity about digital ads and landing pages',
        ],
        skills: const ['Meta Ads', 'Google Ads', 'Analytics', 'Copywriting'],
        location: 'Remote (India)',
        category: 'Marketing',
        workMode: WorkMode.remote,
        jobType: JobType.internship,
        salaryMin: 180000,
        salaryMax: 240000,
        experienceLevel: 'Fresher',
        openings: 2,
        status: JobStatus.open,
        featured: false,
        applicantsCount: 14,
        createdAt: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  static List<JobApplication> applications() {
    final now = DateTime.now();
    return [
      JobApplication(
        id: 'app-1',
        jobId: 'job-101',
        jobTitle: 'Senior Flutter Developer',
        companyName: 'NexusTech Solutions',
        employerId: demoEmployerUid,
        seekerId: demoSeekerUid,
        seekerName: 'Arjun Mehta',
        seekerEmail: 'arjun.mehta@example.com',
        seekerPhone: '+91 98765 43210',
        seekerHeadline: 'Flutter & Mobile App Developer',
        seekerLocation: 'Chandigarh',
        seekerSkills: const ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
        seekerExperienceYears: 3,
        resumeUrl: 'https://example.com/resumes/arjun-mehta.pdf',
        coverLetter:
            'I built two production Flutter + Firebase apps including an in-app APK auto-updater. Excited to contribute to NexusTech directly!',
        status: ApplicationStatus.shortlisted,
        employerNote: 'Strong Flutter + Firebase background. Schedule call.',
        createdAt: now.subtract(const Duration(hours: 4)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      JobApplication(
        id: 'app-2',
        jobId: 'job-101',
        jobTitle: 'Senior Flutter Developer',
        companyName: 'NexusTech Solutions',
        employerId: demoEmployerUid,
        seekerId: 'seeker-2',
        seekerName: 'Neha Verma',
        seekerEmail: 'neha.verma@example.com',
        seekerPhone: '+91 99887 66554',
        seekerHeadline: 'Mobile Engineer • Flutter & Kotlin',
        seekerLocation: 'Pune',
        seekerSkills: const ['Flutter', 'Kotlin', 'Firebase', 'CI/CD'],
        seekerExperienceYears: 4,
        resumeUrl: 'https://example.com/resumes/neha-verma.pdf',
        coverLetter:
            '4 years building scalable cross-platform apps with automated Play Store and direct APK release pipelines.',
        status: ApplicationStatus.reviewing,
        createdAt: now.subtract(const Duration(hours: 9)),
      ),
      JobApplication(
        id: 'app-3',
        jobId: 'job-103',
        jobTitle: 'Product Designer (UI/UX)',
        companyName: 'NexusTech Solutions',
        employerId: demoEmployerUid,
        seekerId: 'seeker-3',
        seekerName: 'Rohan Kapoor',
        seekerEmail: 'rohan.kapoor@example.com',
        seekerPhone: '+91 97123 45678',
        seekerHeadline: 'UI/UX Designer • SaaS & Mobile',
        seekerLocation: 'Gurugram',
        seekerSkills: const ['Figma', 'Design Systems', 'User Research'],
        seekerExperienceYears: 2,
        coverLetter:
            'Designed B2B SaaS dashboards and Android apps for logistics startups.',
        status: ApplicationStatus.submitted,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<ConversationThread> conversations() {
    final now = DateTime.now();
    return [
      ConversationThread(
        id: 'job-101_$demoSeekerUid',
        jobId: 'job-101',
        jobTitle: 'Senior Flutter Developer',
        companyName: 'NexusTech Solutions',
        employerId: demoEmployerUid,
        employerName: 'Priya Sharma',
        seekerId: demoSeekerUid,
        seekerName: 'Arjun Mehta',
        lastMessage:
            'Hi Arjun! We loved your Flutter + Firebase profile. Are you free for a quick call tomorrow at 11 AM?',
        lastMessageAt: now.subtract(const Duration(minutes: 42)),
        lastSenderId: demoEmployerUid,
        unreadByEmployer: 0,
        unreadBySeeker: 1,
      ),
    ];
  }

  static Map<String, List<ChatMessage>> messages() {
    final now = DateTime.now();
    return {
      'job-101_$demoSeekerUid': [
        ChatMessage(
          id: 'm1',
          senderId: demoSeekerUid,
          senderName: 'Arjun Mehta',
          senderRole: UserRole.jobSeeker,
          text:
              'Hello Priya, I just applied for the Senior Flutter Developer role. Happy to share a demo APK of my recent work.',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        ChatMessage(
          id: 'm2',
          senderId: demoEmployerUid,
          senderName: 'Priya Sharma',
          senderRole: UserRole.employer,
          text:
              'Hi Arjun! We loved your Flutter + Firebase profile. Are you free for a quick call tomorrow at 11 AM?',
          createdAt: now.subtract(const Duration(minutes: 42)),
        ),
      ],
    };
  }
}
