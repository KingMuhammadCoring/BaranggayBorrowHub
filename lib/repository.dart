import 'package:flutter/foundation.dart';
import 'models.dart';
import 'dart:math';

class Repository extends ChangeNotifier {
  final List<Item> _items = [];
  final List<BorrowRequest> _requests = [];

  List<Item> get items => List.unmodifiable(_items);
  List<BorrowRequest> get requests => List.unmodifiable(_requests);

  final Random _rand = Random();

  Repository() {
    // Initialize with sample items
    _initializeSampleItems();
  }

  void _initializeSampleItems() {
    _items.addAll([
      Item(id: 'chair_001', name: 'Chair', quantity: 50),
      Item(id: 'table_001', name: 'Table', quantity: 20),
      Item(id: 'sound_001', name: 'Sound System', quantity: 3),
      Item(id: 'tent_001', name: 'Tent', quantity: 5),
      Item(id: 'lights_001', name: 'Lights', quantity: 15),
    ]);
  }

  void addItem(String name, int qty) {
    final id = DateTime.now().millisecondsSinceEpoch.toString() + _rand.nextInt(999).toString();
    _items.add(Item(id: id, name: name, quantity: qty));
    notifyListeners();
  }

  void updateItemQuantity(String id, int qty) {
    final it = _items.firstWhere((e) => e.id == id, orElse: () => throw Exception('Item not found'));
    it.quantity = qty;
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void createRequest(BorrowRequest req) {
    _requests.add(req);
    notifyListeners();
  }

  void approveRequest(String requestId) {
    final r = _requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.approved;
    // reduce inventory
    r.items.forEach((itemId, qty) {
      final idx = _items.indexWhere((i) => i.id == itemId);
      if (idx != -1) {
        final it = _items[idx];
        it.quantity = (it.quantity - qty).clamp(0, 999999);
      }
    });
    notifyListeners();
  }

  void declineRequest(String requestId) {
    final r = _requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.declined;
    notifyListeners();
  }

  void markReturned(String requestId) {
    final r = _requests.firstWhere((x) => x.id == requestId);
    r.status = RequestStatus.returned;
    // return items to stock
    r.items.forEach((itemId, qty) {
      final idx = _items.indexWhere((i) => i.id == itemId);
      if (idx != -1) {
        final it = _items[idx];
        it.quantity = it.quantity + qty;
      }
    });
    notifyListeners();
  }

  String getItemName(String itemId) {
    final item = _items.firstWhere((i) => i.id == itemId, orElse: () => Item(id: itemId, name: 'Unknown'));
    return item.name;
  }
}

final Repository repo = Repository();
