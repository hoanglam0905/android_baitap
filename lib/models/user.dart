class User {
  final int? id;
  final String email;
  final String password;
  final String studentId;
  final String fullName;
  final String gender;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.studentId,
    required this.fullName,
    required this.gender,
  });

  // Convert a User object into a Map object for database insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'student_id': studentId,
      'full_name': fullName,
      'gender': gender,
    };
  }

  // Extract a User object from a Database Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      email: map['email'] as String,
      password: map['password'] as String,
      studentId: map['student_id'] as String,
      fullName: map['full_name'] as String,
      gender: map['gender'] as String,
    );
  }
}
