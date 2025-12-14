enum RequestStatus { Pending, Approved, Declined, Borrowed, Returned }

class BorrowRequest {
  final String id;
  final String itemId;
  final String itemName;
  final String borrowerName;
  final String purpose;
  final String whereToUse;
  final DateTime dateFrom;
  final DateTime dateTo;
  final int quantity;
  final String? notes;
  RequestStatus status;
  final DateTime createdAt;

  BorrowRequest({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.borrowerName,
    required this.purpose,
    required this.whereToUse,
    required this.dateFrom,
    required this.dateTo,
    required this.quantity,
    this.notes,
    this.status = RequestStatus.Pending,
    DateTime? createdAt,
  }) : this.createdAt = createdAt ?? DateTime.now();
}
