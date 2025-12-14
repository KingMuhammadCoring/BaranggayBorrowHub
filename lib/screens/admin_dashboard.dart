import 'package:flutter/material.dart';
import '../repository.dart';
import '../models.dart';
import 'inventory_screen.dart';
import 'borrow_list_screen.dart';

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final totalItems = repo.items.fold<int>(0, (p, e) => p + e.quantity);
    final borrowedToday = repo.requests.where((r) => r.dateFrom.day == DateTime.now().day && r.status == RequestStatus.borrowed).length;
    final pending = repo.requests.where((r) => r.status == RequestStatus.pending).length;
    final overdue = repo.requests.where((r) => r.status == RequestStatus.borrowed && r.dateTo.isBefore(DateTime.now())).length;

    return Scaffold(
      appBar: AppBar(title: Text('Admin Dashboard')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(child: ListTile(title: Text('Total stock'), trailing: Text('$totalItems'))),
            Card(child: ListTile(title: Text('Borrowed today'), trailing: Text('$borrowedToday'))),
            Card(child: ListTile(title: Text('Pending requests'), trailing: Text('$pending'))),
            Card(child: ListTile(title: Text('Overdue returns'), trailing: Text('$overdue'))),
            SizedBox(height: 12),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InventoryScreen())), child: Text('Manage Inventory')),
            SizedBox(height: 8),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BorrowListScreen())), child: Text('Process Requests')),
          ],
        ),
      ),
    );
  }
}
