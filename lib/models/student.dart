class Student {
  const Student({
    required this.rollNo,
    required this.name,
    required this.studentClass,
    required this.division,
    required this.gender,
    required this.age,
    required this.email,
    required this.password,
  });

  final String rollNo;
  final String name;
  final String studentClass;
  final String division;
  final String gender;
  final int age;
  final String email;
  final String password;

  factory Student.fromMap(String id, Map<String, dynamic> map) {
    return Student(
      rollNo: id,
      name: map['name'] as String? ?? '',
      studentClass: map['class'] as String? ?? '',
      division: map['division'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'rollNo': rollNo,
      'class': studentClass,
      'division': division,
      'gender': gender,
      'age': age,
      'email': email,
      'password': password,
    };
  }
}
