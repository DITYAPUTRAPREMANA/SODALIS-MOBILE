class BorrowerProfile {
  const BorrowerProfile({
    required this.id,
    this.userId,
    required this.fullName,
    required this.email,
    this.phone = '+62 812-3456-7890',
    this.university = 'Universitas Udayana',
    this.major = 'Computer Science',
    this.nim = '2105551001',
    this.semester = 6,
    this.gpa = 3.78,
    this.sks = 21,
    this.attendanceRate = 96.0,
    this.aiTrustScore = 745,
    this.scoreTier = 'TIER 1 • LOW RISK',
    this.creditLimit = 25000000,
    this.usedLimit = 5000000,
    this.isVerified = true,
    this.bankAccount,
    this.bankName,
  });

  final String id;
  final String? userId;
  final String fullName;
  final String email;
  final String phone;
  final String university;
  final String major;
  final String nim;
  final int semester;
  final double gpa;
  final int sks;
  final double attendanceRate;
  final int aiTrustScore;
  final String scoreTier;
  final int creditLimit;
  final int usedLimit;
  final bool isVerified;
  final String? bankAccount;
  final String? bankName;

  int get availableLimit => (creditLimit - usedLimit).clamp(0, creditLimit);

  factory BorrowerProfile.fromJson(Map<String, dynamic> json) {
    return BorrowerProfile(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      fullName: json['full_name'] as String? ?? 'Aditya Pratama Putra',
      email: json['email'] as String? ?? 'aditya@student.unud.ac.id',
      phone: json['phone'] as String? ?? '+62 812-3456-7890',
      university: json['university'] as String? ?? 'Universitas Udayana',
      major: json['major'] as String? ?? 'Computer Science',
      nim: json['nim'] as String? ?? '2105551001',
      semester: (json['semester'] as num?)?.toInt() ?? 6,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 3.78,
      sks: (json['sks'] as num?)?.toInt() ?? 21,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 96.0,
      aiTrustScore: (json['ai_trust_score'] as num?)?.toInt() ?? 745,
      scoreTier: json['score_tier'] as String? ?? 'TIER 1 • LOW RISK',
      creditLimit: (json['credit_limit'] as num?)?.toInt() ?? 25000000,
      usedLimit: (json['used_limit'] as num?)?.toInt() ?? 5000000,
      isVerified: json['is_verified'] as bool? ?? true,
      bankAccount: json['bank_account'] as String?,
      bankName: json['bank_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userId != null) 'user_id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'university': university,
      'major': major,
      'nim': nim,
      'semester': semester,
      'gpa': gpa,
      'sks': sks,
      'attendance_rate': attendanceRate,
      'ai_trust_score': aiTrustScore,
      'score_tier': scoreTier,
      'credit_limit': creditLimit,
      'used_limit': usedLimit,
      'is_verified': isVerified,
      if (bankAccount != null) 'bank_account': bankAccount,
      if (bankName != null) 'bank_name': bankName,
    };
  }

  BorrowerProfile copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? email,
    String? phone,
    String? university,
    String? major,
    String? nim,
    int? semester,
    double? gpa,
    int? sks,
    double? attendanceRate,
    int? aiTrustScore,
    String? scoreTier,
    int? creditLimit,
    int? usedLimit,
    bool? isVerified,
    String? bankAccount,
    String? bankName,
  }) {
    return BorrowerProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      university: university ?? this.university,
      major: major ?? this.major,
      nim: nim ?? this.nim,
      semester: semester ?? this.semester,
      gpa: gpa ?? this.gpa,
      sks: sks ?? this.sks,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      aiTrustScore: aiTrustScore ?? this.aiTrustScore,
      scoreTier: scoreTier ?? this.scoreTier,
      creditLimit: creditLimit ?? this.creditLimit,
      usedLimit: usedLimit ?? this.usedLimit,
      isVerified: isVerified ?? this.isVerified,
      bankAccount: bankAccount ?? this.bankAccount,
      bankName: bankName ?? this.bankName,
    );
  }

  static const defaultProfile = BorrowerProfile(
    id: '00000000-0000-0000-0000-000000000001',
    fullName: 'Aditya Pratama Putra',
    email: 'aditya@student.unud.ac.id',
    phone: '+62 812-3456-7890',
    university: 'Universitas Udayana',
    major: 'Computer Science',
    nim: '2105551001',
    semester: 6,
    gpa: 3.78,
    sks: 21,
    attendanceRate: 96.0,
    aiTrustScore: 745,
    scoreTier: 'TIER 1 • LOW RISK',
    creditLimit: 25000000,
    usedLimit: 5000000,
    isVerified: true,
  );
}
