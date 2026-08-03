class UserModel {
  final String uid;
  final String name;
  final String university;
  final String universityId;
  final String? phone;
  final String email;
  final String? photoUrl;
  final double rating;
  final int totalRatings;
  final String? studentId;
  final bool isVerified;
  final String status;
  final bool isAdmin;
  final int purchaseCount;
  final int totalSpent;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.university,
    required this.universityId,
    required this.email,
    this.phone,
    this.photoUrl,
    this.rating = 0.0,
    this.totalRatings = 0,
    this.studentId,
    this.isVerified = false,
    this.status = 'active',
    this.isAdmin = false,
    this.purchaseCount = 0,
    this.totalSpent = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      name: map['name'] as String,
      university: map['university'] as String,
      universityId:
          map['university_id'] as String? ??
          map['universityId'] as String? ??
          '',
      email: map['email'] as String,
      phone: map['phone'] as String?,
      photoUrl: map['photo'] as String? ?? map['profilePhotoUrl'] as String?,
      rating:
          (map['rating'] as num? ?? map['ratings'] as num?)?.toDouble() ?? 0.0,
      totalRatings:
          (map['total_ratings'] as int? ?? map['totalRatings'] as int?) ?? 0,
      studentId: map['student_id'] as String? ?? map['studentId'] as String?,
      isVerified:
          (map['is_verified'] as bool? ?? map['isVerified'] as bool?) ?? false,
      status: (map['status'] as String?) ?? 'active',
      isAdmin: (map['is_admin'] as bool? ?? map['isAdmin'] as bool?) ?? false,
      purchaseCount:
          (map['purchase_count'] as int? ?? map['purchaseCount'] as int?) ?? 0,
      totalSpent:
          (map['total_spent'] as int? ?? map['totalSpent'] as int?) ?? 0,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : (map['createdAt'] is DateTime
                ? map['createdAt'] as DateTime
                : (map['created_at'] is String
                      ? DateTime.parse(map['created_at'] as String)
                      : DateTime.now())),
      updatedAt: map['updated_at'] is DateTime
          ? map['updated_at'] as DateTime
          : (map['updatedAt'] is DateTime
                ? map['updatedAt'] as DateTime
                : null),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'university': university,
      'university_id': universityId,
      'email': email,
      'phone': phone,
      'photo': photoUrl,
      'profilePhotoUrl': photoUrl,
      'rating': rating,
      'ratings': rating,
      'total_ratings': totalRatings,
      'totalRatings': totalRatings,
      'student_id': studentId,
      'studentId': studentId,
      'is_verified': isVerified,
      'isVerified': isVerified,
      'status': status,
      'is_admin': isAdmin,
      'isAdmin': isAdmin,
      'purchase_count': purchaseCount,
      'purchaseCount': purchaseCount,
      'total_spent': totalSpent,
      'totalSpent': totalSpent,
      'created_at': createdAt,
      'createdAt': createdAt,
      'updated_at': updatedAt,
      'updatedAt': updatedAt,
    };
  }

  UserModel copyWith({
    String? name,
    String? university,
    String? universityId,
    String? phone,
    String? email,
    String? photoUrl,
    double? rating,
    int? totalRatings,
    String? studentId,
    bool? isVerified,
    String? status,
    bool? isAdmin,
    int? purchaseCount,
    int? totalSpent,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      university: university ?? this.university,
      universityId: universityId ?? this.universityId,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      studentId: studentId ?? this.studentId,
      isVerified: isVerified ?? this.isVerified,
      status: status ?? this.status,
      isAdmin: isAdmin ?? this.isAdmin,
      purchaseCount: purchaseCount ?? this.purchaseCount,
      totalSpent: totalSpent ?? this.totalSpent,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
