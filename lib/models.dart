import 'package:flutter/foundation.dart';

enum UserRole { resident, admin }

class User {
  String name;
  String address;
  String contact;
  String email;
  String barangay;
  DateTime? dateOfBirth;
  final UserRole role;

  User({
    required this.name,
    this.address = '',
    this.contact = '',
    this.email = '',
    this.barangay = 'Barangay Sirawan',
    this.dateOfBirth,
    this.role = UserRole.resident,
  });
}

class Item {
  String id;
  String name;
  int quantity;

  Item({required this.id, required this.name, this.quantity = 0});
}

enum RequestStatus { pending, approved, declined, borrowed, returned }

class BorrowRequest {
  String id;
  String borrowerName;
  String purpose;
  String place;
  DateTime dateFrom;
  DateTime dateTo;
  Map<String, int> items; // itemId -> qty
  RequestStatus status;

  BorrowRequest({
    required this.id,
    required this.borrowerName,
    required this.purpose,
    required this.place,
    required this.dateFrom,
    required this.dateTo,
    required this.items,
    this.status = RequestStatus.pending,
  });
}
