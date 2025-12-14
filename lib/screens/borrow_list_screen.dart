import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../repository.dart';
import '../models.dart';

class BorrowListScreen extends StatefulWidget {
  final User? user;
  BorrowListScreen({this.user});

  @override
  _BorrowListScreenState createState() => _BorrowListScreenState();
}

class _BorrowListScreenState extends State<BorrowListScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int _residentTabIndex = 0; // 0 = browse, 1 = pending, 2 = history

  @override
  void initState() {
    super.initState();
    repo.addListener(_onRepo);
    _tabController = TabController(length: 3, vsync: this);
  }

  void _onRepo() => setState(() {});

  @override
  void dispose() {
    _tabController.dispose();
    repo.removeListener(_onRepo);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.user?.role == UserRole.admin;

    if (isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text('Manage Requests')),
        body: _adminView(),
      );
    } else {
      // Resident with tabs
      return Scaffold(
        appBar: AppBar(
          title: Text('Borrow Items'),
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'Browse'),
              Tab(text: 'Pending'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _borrowView(),
            _pendingView(),
            _historyView(),
          ],
        ),
      );
    }
  }

  Widget _borrowView() {
    return ListView(
      children: repo.items.map((it) {
        return Card(
          child: ListTile(
            title: Text(it.name),
            subtitle: Text('Available: ${it.quantity}'),
            trailing: it.quantity > 0
                ? ElevatedButton(
                    child: Text('Request'),
                    onPressed: () => _showRequestDialog(it),
                  )
                : Text('Unavailable'),
          ),
        );
      }).toList(),
    );
  }

  void _showRequestDialog(Item item) async {
    final qtyCtrl = TextEditingController(text: '1');
    final purposeCtrl = TextEditingController();
    final placeCtrl = TextEditingController();
    DateTime from = DateTime.now();
    DateTime to = DateTime.now().add(Duration(days: 1));

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Request ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Quantity')),
            TextField(controller: purposeCtrl, decoration: InputDecoration(labelText: 'Purpose')),
            TextField(controller: placeCtrl, decoration: InputDecoration(labelText: 'Place')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text) ?? 1;
              final id = DateTime.now().millisecondsSinceEpoch.toString();
              final req = BorrowRequest(
                id: id,
                borrowerName: widget.user?.name ?? 'Anonymous',
                purpose: purposeCtrl.text,
                place: placeCtrl.text,
                dateFrom: from,
                dateTo: to,
                items: {item.id: qty},
              );
              repo.createRequest(req);
              Navigator.pop(ctx);
              // Show success dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogCtx) => AlertDialog(
                  title: Text('Success'),
                  content: Text('Your request has been submitted!'),
                  actions: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: Text('Okay'),
                    ),
                  ],
                ),
              );
            },
            child: Text('Submit'),
          ),
        ],
      ),
    );
  }

  Widget _pendingView() {
    final userName = widget.user?.name ?? '';
    final pendingReqs = repo.requests
        .where((r) => r.borrowerName == userName && r.status == RequestStatus.pending)
        .toList();

    if (pendingReqs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No pending requests', style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
    }

    return ListView(
      children: pendingReqs.map((r) {
        return Card(
          margin: EdgeInsets.all(8),
          child: ListTile(
            title: Text(r.purpose),
            subtitle: Text('Items: ${r.items.keys.map((id) => repo.getItemName(id)).join(", ")}'),
            trailing: Text('Pending', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }

  Widget _historyView() {
    final userName = widget.user?.name ?? '';
    final historyReqs = repo.requests
        .where((r) =>
            r.borrowerName == userName &&
            (r.status == RequestStatus.approved || r.status == RequestStatus.declined || r.status == RequestStatus.returned))
        .toList();

    if (historyReqs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No request history', style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
    }

    return ListView(
      children: historyReqs.map((r) {
        final statusColor = r.status == RequestStatus.returned
            ? Colors.green
            : r.status == RequestStatus.approved
                ? Colors.blue
                : Colors.red;
        return Card(
          margin: EdgeInsets.all(8),
          child: ListTile(
            title: Text(r.purpose),
            subtitle: Text('Items: ${r.items.keys.map((id) => repo.getItemName(id)).join(", ")}'),
            trailing: Text(
              r.status.toString().split('.').last.toUpperCase(),
              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _adminView() {
    return ListView.builder(
      itemCount: repo.requests.length,
      itemBuilder: (context, index) {
        final r = repo.requests[index];
        return Card(
          child: ListTile(
            title: Text('${r.borrowerName} — ${r.purpose}'),
            subtitle: Text('Status: ${describeEnum(r.status)}'),
            trailing: r.status == RequestStatus.pending
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    TextButton(onPressed: () => repo.declineRequest(r.id), child: Text('Decline')),
                    ElevatedButton(onPressed: () => repo.approveRequest(r.id), child: Text('Approve')),
                  ])
                : r.status == RequestStatus.approved
                    ? ElevatedButton(onPressed: () => repo.markReturned(r.id), child: Text('Mark Returned'))
                    : null,
          ),
        );
      },
    );
  }
}