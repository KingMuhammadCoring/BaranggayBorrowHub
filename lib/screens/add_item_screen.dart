import 'package:flutter/material.dart';
import '../repository.dart';
import '../models.dart';

class AddItemScreen extends StatefulWidget {
  final Item? editItem;
  AddItemScreen({this.editItem});

  @override
  _AddItemScreenState createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.editItem != null) {
      _nameCtrl.text = widget.editItem!.name;
      _qtyCtrl.text = widget.editItem!.quantity.toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editItem != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Item' : 'Add New Item')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: 'Item Name'),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              decoration: InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              child: Text(editing ? 'Save' : 'Add Item'),
              onPressed: () {
                final name = _nameCtrl.text.trim();
                final qty = int.tryParse(_qtyCtrl.text) ?? 0;
                if (name.isEmpty) return;
                if (editing) {
                  repo.updateItemQuantity(widget.editItem!.id, qty);
                  widget.editItem!.name = name;
                  // name change won't be notified unless we call notify
                  repo.notifyListeners();
                } else {
                  repo.addItem(name, qty);
                }
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}