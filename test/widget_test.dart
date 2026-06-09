import 'package:flutter_test/flutter_test.dart';
import 'package:smart_parking/models/student.dart';

void main() {
  test('student model serializes correctly', () {
    const student = Student(
      rollNo: '101',
      name: 'John Doe',
      studentClass: 'TY',
      division: 'A',
      gender: 'Male',
      age: 21,
      email: 'john@gmail.com',
      password: '123456',
    );

    final map = student.toMap();

    expect(map['rollNo'], '101');
    expect(map['name'], 'John Doe');
    expect(map['class'], 'TY');
    expect(map['email'], 'john@gmail.com');
  });
}
