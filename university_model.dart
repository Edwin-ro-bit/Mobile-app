class UniversityModel {
  final String id;
  final String name;
  final String emailDomain;

  UniversityModel({
    required this.id,
    required this.name,
    required this.emailDomain,
  });

  factory UniversityModel.fromMap(Map<String, dynamic> map, String docId) {
    return UniversityModel(
      id: docId,
      name: map['name'] as String,
      emailDomain: map['email_domain'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email_domain': emailDomain,
    };
  }
}
