import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../repository.dart';
import '../models.dart';
import '../services/firebase_data_service.dart';

class RequestStatusScreen extends StatefulWidget {
  @override
  _RequestStatusScreenState createState() => _RequestStatusScreenState();
}

class _RequestStatusScreenState extends State<RequestStatusScreen> {
  FirebaseDataService? _fs = null;

  @override
  void initState() {
    super.initState();
    FirebaseDataService.create().then((s) {
      setState(() => _fs = s);
    }).catchError((e) {
      // ignore: avoid_print
      print('FirebaseDataService init error: $e');
    });
    repo.addListener(_onRepo);
  }
  @override
  void dispose() {
    repo.removeListener(_onRepo);
    _fs?.dispose();
    super.dispose();
  }

  void _onRepo() => setState(() {});

  void _initializeSampleRequests() {
    if (repo.requests.isEmpty) {
      repo.createRequest(
        BorrowRequest(
          id: 'req_001',
          borrowerName: 'Juan Dela Cruz',
          purpose: 'Barangay event setup',
          place: 'Barangay Sirawan',
          dateFrom: DateTime.now(),
          dateTo: DateTime.now().add(Duration(days: 2)),
          items: {repo.items[0].id: 20},
        ),
      );
      repo.createRequest(
        BorrowRequest(
          id: 'req_002',
          borrowerName: 'Maria Santos',
          purpose: 'Community gathering',
          place: 'Barangay Sirawan',
          dateFrom: DateTime.now(),
          dateTo: DateTime.now().add(Duration(days: 1)),
          items: {repo.items[1].id: 5},
        ),
      );
      repo.createRequest(
        BorrowRequest(
          id: 'req_003',
          borrowerName: 'Pedro Garcia',
          purpose: 'Karaoke night',
          place: 'Barangay Sirawan',
          dateFrom: DateTime.now().add(Duration(days: 1)),
          dateTo: DateTime.now().add(Duration(days: 3)),
          items: {repo.items[2].id: 1},
        ),
      );
      repo.createRequest(
        BorrowRequest(
          id: 'req_004',
          borrowerName: 'Rosa Reyes',
          purpose: 'Wedding reception',
          place: 'Barangay Sirawan',
          dateFrom: DateTime.now().add(Duration(days: 5)),
          dateTo: DateTime.now().add(Duration(days: 8)),
          items: {repo.items[3].id: 1},
        ),
      );
    }
  }

  // remove duplicate dispose (handled above)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        title: Text('Borrow Requests', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 4,
      ),
      body: StreamBuilder<List<BorrowRequest>>(
        stream: _fs?.streamBorrowRequests() ?? Stream<List<BorrowRequest>>.value(repo.requests),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No borrow requests yet',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final r = list[index];
              final isApproved = r.status == RequestStatus.approved;
              final isDeclined = r.status == RequestStatus.declined;
              final isPending = r.status == RequestStatus.pending;

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.borrowerName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  r.purpose,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isApproved
                                  ? Colors.green.shade100
                                  : isDeclined
                                      ? Colors.red.shade100
                                      : Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isPending ? 'Pending' : isApproved ? 'Approved' : 'Declined',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isApproved
                                    ? Colors.green.shade700
                                    : isDeclined
                                        ? Colors.red.shade700
                                        : Colors.orange.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),

                      Text(
                        'Items:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      SizedBox(height: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: r.items.entries.map((entry) {
                          String itemName = entry.key;
                          try {
                            itemName = repo.items.firstWhere((item) => item.id == entry.key).name;
                          } catch (_) {}
                          return Padding(
                            padding: EdgeInsets.only(left: 12, bottom: 4),
                            child: Text(
                              '• $itemName (Qty: ${entry.value})',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 12),

                      Text(
                        'Duration: ${_formatDate(r.dateFrom)} - ${_formatDate(r.dateTo)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Location: ${r.place}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 16),

                      if (isPending)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                    try {
                                    if (_fs != null) {
                                      await _fs!.approveRequest(r.id);
                                    } else {
                                      repo.approveRequest(r.id);
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Request approved'),
                                        backgroundColor: Colors.green.shade600,
                                      ),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: ${e.toString()}')),
                                    );
                                  }
                                },
                                icon: Icon(Icons.check),
                                label: Text('Approve'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade600,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                    try {
                                    if (_fs != null) {
                                      await _fs!.updateRequestStatus(r.id, RequestStatus.declined);
                                    } else {
                                      repo.declineRequest(r.id);
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Request declined'),
                                        backgroundColor: Colors.red.shade600,
                                      ),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: ${e.toString()}')),
                                    );
                                  }
                                },
                                icon: Icon(Icons.close),
                                label: Text('Decline'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (isApproved)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                    try {
                                    if (_fs != null) {
                                      await _fs!.markRequestReturned(r.id);
                                    } else {
                                      repo.markReturned(r.id);
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Marked returned'),
                                        backgroundColor: Colors.blue.shade600,
                                      ),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: ${e.toString()}')),
                                    );
                                  }
                                },
                                icon: Icon(Icons.undo),
                                label: Text('Mark Returned'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade600,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}

