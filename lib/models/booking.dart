import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  const Booking({
    required this.bookingId,
    required this.rollNo,
    required this.slotId,
    required this.date,
    required this.status,
    required this.vehicleNumber,
    required this.vehicleType,
    this.timestamp,
  });

  final String bookingId;
  final String rollNo;
  final String slotId;
  final String date;
  final String status;
  final String vehicleNumber;
  final String vehicleType;
  final Timestamp? timestamp;

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      bookingId: id,
      rollNo: map['rollNo'] as String? ?? '',
      slotId: map['slotId'] as String? ?? '',
      date: map['date'] as String? ?? '',
      status: map['status'] as String? ?? 'active',
      vehicleNumber: map['vehicleNumber'] as String? ?? '',
      vehicleType: map['vehicleType'] as String? ?? '',
      timestamp: map['timestamp'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'rollNo': rollNo,
      'slotId': slotId,
      'date': date,
      'status': status,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType,
      'timestamp': timestamp,
    };
  }
}
