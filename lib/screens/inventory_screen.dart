import 'package:flutter/material.dart';
import '../repository.dart';
import '../models.dart';

class InventoryScreen extends StatefulWidget {
  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Inventory Management')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(children: [
              Expanded(child: TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Item name'))),
              SizedBox(width: 8),
              Container(width: 100, child: TextField(controller: _qtyCtrl, decoration: InputDecoration(labelText: 'Qty'), keyboardType: TextInputType.number)),
              SizedBox(width: 8),
              ElevatedButton(onPressed: () {
                final name = _nameCtrl.text.trim();
                final qty = int.tryParse(_qtyCtrl.text) ?? 0;
                if (name.isEmpty) return;
                repo.addItem(name, qty);
                _nameCtrl.clear();
                _qtyCtrl.clear();
              }, child: Text('Add'))
            ]),
            SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: repo.items.length,
                itemBuilder: (context, index) {
                  final it = repo.items[index];
                  return Card(
                    child: ListTile(
                      title: Text(it.name),
                      subtitle: Text('Qty: ${it.quantity}'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(icon: Icon(Icons.remove_circle), onPressed: () {
                          repo.updateItemQuantity(it.id, (it.quantity - 1).clamp(0, 99999));
                        }),
                        IconButton(icon: Icon(Icons.add_circle), onPressed: () {
                          repo.updateItemQuantity(it.id, it.quantity + 1);
                        }),
                        IconButton(icon: Icon(Icons.delete), onPressed: () {
                          repo.removeItem(it.id);
                        })
                      ]),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
