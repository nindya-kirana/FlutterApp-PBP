// lib/models/bill.dart

class BillItem {
  final String name;
  final int quantity;
  final double price;

  BillItem({required this.name, required this.quantity, required this.price});

  double get subtotal => quantity * price;
}

// Model untuk menyimpan hasil perhitungan akhir per orang
class MemberResult {
  final String name;
  double amountOwed;
  
  MemberResult({required this.name, this.amountOwed = 0.0});
}

// Data utama yang dioper antar layar
class SplitBillData {
  List<BillItem> items;
  double taxRate; 
  int numberOfMembers; // Jumlah orang yang diinput (Persyaratan 1)

  SplitBillData({
    this.items = const [],
    this.taxRate = 0.0,
    this.numberOfMembers = 1,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.subtotal);
  double get taxAmount => subtotal * taxRate;
  double get totalAmount => subtotal + taxAmount;
}