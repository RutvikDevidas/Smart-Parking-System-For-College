import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking.dart';
import '../models/student.dart';

class FirestoreService {
  FirestoreService._();

  static final instance = FirestoreService._();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _students =>
      _firestore.collection('students');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection('bookings');

  Future<void> registerStudent(Student student) async {
    try {
      final existing = await _students.doc(student.rollNo).get();
      if (existing.exists) {
        throw Exception('Roll number already registered.');
      }
      await _students.doc(student.rollNo).set(student.toMap());
    } on FirebaseException catch (error) {
      throw Exception(_mapFirebaseError(error));
    }
  }

  Future<Student> loginStudent({
    required String rollNo,
    required String password,
  }) async {
    try {
      final snapshot = await _students.doc(rollNo).get();
      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception('No student found for this roll number.');
      }

      final student = Student.fromMap(snapshot.id, snapshot.data()!);
      if (student.password != password) {
        throw Exception('Incorrect password. Please try again.');
      }
      return student;
    } on FirebaseException catch (error) {
      throw Exception(_mapFirebaseError(error));
    }
  }

  Stream<Student> streamStudent(String rollNo) {
    return _students.doc(rollNo).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw Exception('Student profile not found.');
      }
      return Student.fromMap(snapshot.id, data);
    });
  }

  Future<void> updateStudentProfile({
    required String rollNo,
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _students.doc(rollNo).update({
        'name': name,
        'email': email,
        'password': password,
      });
    } on FirebaseException catch (error) {
      throw Exception(_mapFirebaseError(error));
    }
  }

  Stream<List<Booking>> streamBookingsForDate(String date) {
    return _bookings
        .where('date', isEqualTo: date)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<Booking>> streamUserBookings(String rollNo) {
    return _bookings
        .where('rollNo', isEqualTo: rollNo)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => Booking.fromMap(doc.id, doc.data()))
                  .toList()
                ..sort((a, b) => b.date.compareTo(a.date)),
        );
  }

  Stream<Booking?> streamCurrentActiveBooking(String rollNo) {
    return _bookings
        .where('rollNo', isEqualTo: rollNo)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) {
          final docs =
              snapshot.docs
                  .map((doc) => Booking.fromMap(doc.id, doc.data()))
                  .toList()
                ..sort((a, b) => b.date.compareTo(a.date));
          if (docs.isEmpty) {
            return null;
          }
          return docs.first;
        });
  }

  Future<void> createBooking({
    required String rollNo,
    required String slotId,
    required String date,
    required String vehicleNumber,
    required String vehicleType,
  }) async {
    try {
      final activeUserBooking = await _bookings
          .where('rollNo', isEqualTo: rollNo)
          .where('date', isEqualTo: date)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();
      if (activeUserBooking.docs.isNotEmpty) {
        throw Exception('You already have a booking for $date.');
      }

      final docId = '${date}_$slotId';
      final slotRef = _bookings.doc(docId);
      final slotSnapshot = await slotRef.get();
      if (slotSnapshot.exists) {
        final data = slotSnapshot.data();
        if (data != null && data['status'] == 'active') {
          throw Exception('Slot $slotId is already booked on $date.');
        }
      }

      await slotRef.set({
        'bookingId': docId,
        'rollNo': rollNo,
        'slotId': slotId,
        'date': date,
        'status': 'active',
        'vehicleNumber': vehicleNumber,
        'vehicleType': vehicleType,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw Exception(_mapFirebaseError(error));
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _bookings.doc(bookingId).update({'status': 'cancelled'});
    } on FirebaseException catch (error) {
      throw Exception(_mapFirebaseError(error));
    }
  }

  Future<void> deleteBooking(String bookingId) async {
    try {
      await _bookings.doc(bookingId).delete();
    } on FirebaseException catch (error) {
      throw Exception(_mapFirebaseError(error));
    }
  }

  String _mapFirebaseError(FirebaseException error) {
    if (error.code == 'unavailable') {
      return 'Firestore is offline or Firebase is not configured correctly. Add your real values in lib/firebase_options.dart and use Chrome for the web configuration.';
    }
    return error.message ?? 'A Firestore error occurred.';
  }
}
