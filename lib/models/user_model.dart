class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String studentId;
  final String program;
  final int year;
  final String? photoUrl;
  final String? profileImageBase64;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.studentId,
    required this.program,
    required this.year,
    this.photoUrl,
    this.profileImageBase64,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        uid: json['uid'] as String,
        email: json['email'] as String,
        fullName: json['fullName'] as String,
        studentId: json['studentId'] as String,
        program: json['program'] as String,
        year: (json['year'] as num).toInt(),
        photoUrl: json['photoUrl'] as String?,
        profileImageBase64: json['profileImageBase64'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'studentId': studentId,
      'program': program,
      'year': year,
      'createdAt': createdAt.toIso8601String(),
    };
    // Only include photo fields when non-null to avoid overwriting existing data
    if (photoUrl != null) map['photoUrl'] = photoUrl;
    if (profileImageBase64 != null) map['profileImageBase64'] = profileImageBase64;
    return map;
  }

  UserModel copyWith({
    String? fullName,
    String? studentId,
    String? program,
    int? year,
    String? photoUrl,
    String? profileImageBase64,
  }) =>
      UserModel(
        uid: uid,
        email: email,
        fullName: fullName ?? this.fullName,
        studentId: studentId ?? this.studentId,
        program: program ?? this.program,
        year: year ?? this.year,
        photoUrl: photoUrl ?? this.photoUrl,
        profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
        createdAt: createdAt,
      );
}
