import 'package:flutter/material.dart';
import '../models/bill.dart'; 
import 'SplitScreen.dart'; 

class BillDetailsScreen extends StatefulWidget {
  const BillDetailsScreen({super.key});

  @override
  _BillDetailsScreenState createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  int _numberOfPeople = 1; 
  double _taxRate = 0.0; 
  List<BillItem> _items = [];
  
  // Controller untuk input item baru
  final _itemNameController = TextEditingController();
  final _itemQuantityController = TextEditingController(text: '1'); 
  final _itemPriceController = TextEditingController();

  void _addItem() {
    final name = _itemNameController.text;
    final quantity = int.tryParse(_itemQuantityController.text) ?? 1;
    final price = double.tryParse(_itemPriceController.text) ?? 0.0;
    
    if (name.isNotEmpty && price > 0 && quantity > 0) {
      setState(() {
        _items.add(BillItem(name: name, quantity: quantity, price: price));
      });
      _itemNameController.clear();
      _itemQuantityController.text = '1';
      _itemPriceController.clear();
    }
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }
  
  SplitBillData _buildBillData() {
    return SplitBillData(
      items: _items,
      taxRate: _taxRate,
      numberOfMembers: _numberOfPeople,
    );
  }

  @override
  Widget build(BuildContext context) {
    final billData = _buildBillData();
    
    return Scaffold(
      appBar: AppBar(title: const Text('Input Tagihan Split Bill')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Input Jumlah Orang
            TextFormField(
              initialValue: _numberOfPeople.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Orang',
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  _numberOfPeople = int.tryParse(val) ?? 1;
                  if (_numberOfPeople < 1) _numberOfPeople = 1;
                });
              },
            ),
            
            const SizedBox(height: 16),

            // Input Pajak (Menerima 0 atau nilai positif)
            TextFormField(
              initialValue: (_taxRate * 100).toStringAsFixed(0),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Persentase Pajak (%)',
                suffixText: '%',
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                // Pajak bisa 0% atau lebih. Tidak ada validasi minimum.
                setState(() {
                  double? taxInput = double.tryParse(val);
                  if (taxInput != null && taxInput >= 0) {
                    _taxRate = taxInput / 100.0;
                  } else if (val.isEmpty) {
                    _taxRate = 0.0;
                  }
                });
              },
            ),

            const SizedBox(height: 24),
            const Text('Daftar Item Dibeli:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),

            // Form Input Item Baru
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _itemNameController,
                    decoration: const InputDecoration(hintText: 'Nama Item'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _itemQuantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Jml'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _itemPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Harga (Rp)'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.green),
                  onPressed: _addItem,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Daftar Item yang Sudah Diinput
            ..._items.asMap().entries.map((entry) {
              int idx = entry.key;
              BillItem item = entry.value;
              return ListTile(
                title: Text('${item.name} x${item.quantity}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_formatRupiah(item.subtotal)),
                    IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                      onPressed: () => _removeItem(idx),
                    ),
                  ],
                ),
              );
            }).toList(),
            
            const Divider(height: 30),

            // Ringkasan Perhitungan
            _buildBillSummary('Subtotal', billData.subtotal),
            _buildBillSummary('Pajak (${(billData.taxRate * 100).toStringAsFixed(0)}%)', billData.taxAmount),
            const Divider(thickness: 2, height: 20),
            _buildBillSummary('Jumlah total', billData.totalAmount, isTotal: true),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: _items.isNotEmpty && _numberOfPeople > 0
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SplitScreen(billData: _buildBillData()),
                    ),
                  );
                }
              : null, 
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Lanjutkan ke Pembagian', style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
      ),
    );
  }

  Widget _buildBillSummary(String title, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(_formatRupiah(amount), style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  String _formatRupiah(double amount) {
    return 'Rp${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}