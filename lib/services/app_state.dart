import 'package:flutter/foundation.dart';
import '../models/item.dart';
import '../models/borrow_request.dart';

class AppState extends ChangeNotifier {
  final List<Item> items = [];
  final List<BorrowRequest> requests = [];
  String currentUserName = 'Guest User';
  bool isAdmin = false;

  static AppState createWithSampleData() {
    final s = AppState();
    s.items.addAll([
      Item(
          id: DateTime.now().microsecondsSinceEpoch.toString() + "_1",
          name: 'Chair',
          quantity: 50),
      Item(
          id: DateTime.now().microsecondsSinceEpoch.toString() + "_2",
          name: 'Table',
          quantity: 20),
      Item(
          id: DateTime.now().microsecondsSinceEpoch.toString() + "_3",
          name: 'Tent',
          quantity: 5),
      Item(
          id: DateTime.now().microsecondsSinceEpoch.toString() + "_4",
          name: 'Sound System',
          quantity: 2),
    ]);
    return s;
  }

  void setUser(String name, {bool admin = false}) {
    currentUserName = name;
    isAdmin = admin;
    notifyListeners();
  }

  void addItem(String name, int qty) {
    items.add(Item(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        quantity: qty));
    notifyListeners();
  }

  void updateItemQuantity(String id, int newQty) {
    final it = items.firstWhere((i) => i.id == id);
    it.quantity = newQty;
    notifyListeners();
  }

  void removeItem(String id) {
    items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void submitRequest({
    required String itemId,
    required String itemName,
    required String borrowerName,
    required String purpose,
    required String whereToUse,
    required DateTime dateFrom,
    required DateTime dateTo,
    required int quantity,
    String? notes,
  }) {
    final req = BorrowRequest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      itemId: itemId,
      itemName: itemName,
      borrowerName: borrowerName,
      purpose: purpose,
      whereToUse: whereToUse,
      dateFrom: dateFrom,
      dateTo: dateTo,
      quantity: quantity,
      notes: notes,
    );
    requests.add(req);
    notifyListeners();
  }

  void approveRequest(String requestId) {
    final r = requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.Approved;
    // reduce inventory
    final item = items.firstWhere((i) => i.id == r.itemId);
    item.quantity = (item.quantity - r.quantity).clamp(0, 99999);
    notifyListeners();
  }

  void declineRequest(String requestId) {
    final r = requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.Declined;
    notifyListeners();
  }

  void markBorrowed(String requestId) {
    final r = requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.Borrowed;
    notifyListeners();
  }

  void markReturned(String requestId, {String? remarks}) {
    final r = requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.Returned;
    final item = items.firstWhere((i) => i.id == r.itemId);
    item.quantity += r.quantity;
    notifyListeners();
  }
}
