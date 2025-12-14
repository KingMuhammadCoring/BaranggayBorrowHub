import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models.dart';

/// Firestore-backed data service. Assumes firestore collections `items` and `requests`.
class FirebaseDataService {
  final FirebaseFirestore _db;
  final StreamController<List<BorrowRequest>> _requestsController = StreamController.broadcast();
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  FirebaseDataService._(this._db) {
    _listenRequests();
  }

  static Future<FirebaseDataService> create() async {
    final db = FirebaseFirestore.instance;
    return FirebaseDataService._(db);
  }

  void _listenRequests() {
    _sub = _db.collection('requests').snapshots().listen((snap) {
      final list = snap.docs.map((d) {
        final data = d.data();
        final items = <String, int>{};
        if (data['requestedItems'] != null) {
          try {
            final m = Map<String, dynamic>.from(data['requestedItems']);
            m.forEach((k, v) => items[k] = (v as num).toInt());
          } catch (_) {}
        } else if (data['items'] != null) {
          try {
            final m = Map<String, dynamic>.from(data['items']);
            m.forEach((k, v) => items[k] = (v as num).toInt());
          } catch (_) {}
        }

        RequestStatus status = RequestStatus.pending;
        if (data['approved'] != null) {
          status = (data['approved'] as bool) ? RequestStatus.approved : RequestStatus.pending;
        } else if (data['status'] != null) {
          final s = data['status'] as String;
          status = RequestStatus.values.firstWhere((e) => e.toString().split('.').last == s, orElse: () => RequestStatus.pending);
        }

        DateTime dateFrom = DateTime.now();
        DateTime dateTo = DateTime.now();
        try { if (data['dateFrom'] != null) dateFrom = DateTime.parse(data['dateFrom']); } catch (_) {}
        try { if (data['dateTo'] != null) dateTo = DateTime.parse(data['dateTo']); } catch (_) {}

        return BorrowRequest(
          id: d.id,
          borrowerName: data['borrowerName'] ?? '',
          purpose: data['purpose'] ?? '',
          place: data['place'] ?? '',
          dateFrom: dateFrom,
          dateTo: dateTo,
          items: items,
          status: status,
        );
      }).toList();
      if (!_requestsController.isClosed) _requestsController.add(list);
    }, onError: (e) {
      // ignore: avoid_print
      print('Firestore listen error: $e');
    });
  }

  Stream<List<BorrowRequest>> streamBorrowRequests() => _requestsController.stream;

  Future<String> addBorrowRequest(BorrowRequest req) async {
    final doc = await _db.collection('requests').add({
      'borrowerName': req.borrowerName,
      'purpose': req.purpose,
      'place': req.place,
      'dateFrom': req.dateFrom.toIso8601String(),
      'dateTo': req.dateTo.toIso8601String(),
      'requestedItems': req.items,
      'approved': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
    return doc.id;
  }

  Future<String> addItem(Item item) async {
    final doc = await _db.collection('items').doc(item.id).set({
      'itemName': item.name,
      'availableQuantity': item.quantity,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    }).then((_) => item.id);
    return doc;
  }

  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    await _db.collection('requests').doc(requestId).update({'status': status.toString().split('.').last});
  }

  Future<void> approveRequest(String requestId) async {
    final docRef = _db.collection('requests').doc(requestId);
    final doc = await docRef.get();
    if (!doc.exists) return;
    final data = doc.data() ?? {};
    final itemsMap = (data['requestedItems'] != null) ? Map<String, dynamic>.from(data['requestedItems']) : Map<String, dynamic>.from(data['items'] ?? {});
    final batch = _db.batch();
    for (final entry in itemsMap.entries) {
      final itemId = entry.key;
      final qty = (entry.value as num).toInt();
      final itemRef = _db.collection('items').doc(itemId);
      batch.update(itemRef, {'availableQuantity': FieldValue.increment(-qty), 'updatedAt': DateTime.now().toIso8601String()});
    }
    batch.update(docRef, {'approved': true, 'updatedAt': DateTime.now().toIso8601String()});
    await batch.commit();
  }

  Future<void> markRequestReturned(String requestId) async {
    final docRef = _db.collection('requests').doc(requestId);
    final doc = await docRef.get();
    if (!doc.exists) return;
    final data = doc.data() ?? {};
    final itemsMap = (data['requestedItems'] != null) ? Map<String, dynamic>.from(data['requestedItems']) : Map<String, dynamic>.from(data['items'] ?? {});
    final batch = _db.batch();
    for (final entry in itemsMap.entries) {
      final itemId = entry.key;
      final qty = (entry.value as num).toInt();
      final itemRef = _db.collection('items').doc(itemId);
      batch.update(itemRef, {'availableQuantity': FieldValue.increment(qty), 'updatedAt': DateTime.now().toIso8601String()});
    }
    batch.update(docRef, {'approved': false, 'updatedAt': DateTime.now().toIso8601String()});
    await batch.commit();
  }

  void dispose() {
    _sub?.cancel();
    _requestsController.close();
  }
}
