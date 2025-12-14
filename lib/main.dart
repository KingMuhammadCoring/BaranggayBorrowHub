import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'services/firebase_data_service.dart';
import 'repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // ignore: avoid_print
    print('Firebase.initializeApp() error: $e');
  }
  runApp(BarangayBorrowHubApp());
}

class BarangayBorrowHubApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barangay BorrowHub',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: DebugWrapper(child: LoginScreen()),
    );
  }
}

/// Simple wrapper that overlays a debug FloatingActionButton to seed test data.
class DebugWrapper extends StatefulWidget {
  final Widget child;
  const DebugWrapper({required this.child, Key? key}) : super(key: key);

  @override
  _DebugWrapperState createState() => _DebugWrapperState();
}

class _DebugWrapperState extends State<DebugWrapper> {
  FirebaseDataService? _fs;

  @override
  void initState() {
    super.initState();
    FirebaseDataService.create().then((s) {
      setState(() => _fs = s);
    }).catchError((e) {
      // ignore: avoid_print
      print('FirebaseDataService init error: $e');
    });
  }
  bool _seeding = false;

  Future<void> _seedTestData() async {
    if (_seeding) return;
    setState(() => _seeding = true);
    try {
      final items = [
        Item(id: 'chair_001', name: 'Chair', quantity: 50),
        Item(id: 'table_001', name: 'Table', quantity: 20),
        Item(id: 'sound_001', name: 'Sound System', quantity: 3),
      ];
    
      for (final it in items) {
        try {
          if (_fs != null) {
            await _fs!.addItem(it);
          } else {
            repo.addItem(it.name, it.quantity);
          }
        } catch (_) {
          // ignore duplicate/missing
        }
      }

      final req = BorrowRequest(
        id: '',
        borrowerName: 'Debug User',
        purpose: 'Test seed',
        place: 'Debug Place',
        dateFrom: DateTime.now(),
        dateTo: DateTime.now().add(Duration(days: 1)),
        items: {'chair_001': 2},
      );

      String docId = '';
      if (_fs != null) {
        docId = await _fs!.addBorrowRequest(req);
      } else {
        final newId = DateTime.now().millisecondsSinceEpoch.toString();
        final newReq = BorrowRequest(
          id: newId,
          borrowerName: req.borrowerName,
          purpose: req.purpose,
          place: req.place,
          dateFrom: req.dateFrom,
          dateTo: req.dateTo,
          items: Map.from(req.items),
        );
        repo.createRequest(newReq);
        docId = newId;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Seeded request $docId')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Seed error: $e')));
    } finally {
      setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          right: 16,
          bottom: 24,
          child: FloatingActionButton.extended(
            heroTag: 'debug-seed',
            onPressed: _seeding ? null : _seedTestData,
            icon: Icon(Icons.bug_report),
            label: Text(_seeding ? 'Seeding...' : 'Seed Test'),
          ),
        ),
      ],
    );
  }
}