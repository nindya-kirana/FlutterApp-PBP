import 'package:flutter/material.dart';
import '../models/bill.dart'; 
import 'ConfirmationScreen.dart'; 

class SplitScreen extends StatefulWidget {
  final SplitBillData billData;

  const SplitScreen({super.key, required this.billData});

  @override
  _SplitScreenState createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  // state[i][j] = status ceklis item ke-i oleh orang ke-j
  late List<List<bool>> _claimStatus;
  
  // Daftar hasil pembagian
  List<MemberResult> _memberResults = [];

  @override
  void initState() {
    super.initState();
    _initializeClaimStatus();
    _calculateSplit(); // Hitung awal
  }

  void _initializeClaimStatus() {
    _claimStatus = List.generate(
      widget.billData.items.length, 
      (i) => List.generate(widget.billData.numberOfMembers, (j) => false),
    );
    
    _memberResults = List.generate(
      widget.billData.numberOfMembers, 
      (i) => MemberResult(name: 'Orang ke ${i + 1}', amountOwed: 0.0),
    );
  }

  void _calculateSplit() {
    for (var result in _memberResults) {
      result.amountOwed = 0.0;
    }

    Map<int, double> memberItemClaims = Map.fromIterable(
      List.generate(widget.billData.numberOfMembers, (i) => i),
      key: (i) => i,
      value: (i) => 0.0,
    );

    for (int i = 0; i < widget.billData.items.length; i++) {
      final item = widget.billData.items[i];
      int claimersCount = 0;
      List<int> claimersIndex = [];

      for (int j = 0; j < widget.billData.numberOfMembers; j++) {
        if (_claimStatus[i][j]) {
          claimersCount++;
          claimersIndex.add(j);
        }
      }

      if (claimersCount > 0) {
        double amountPerClaimer = item.subtotal / claimersCount;
        for (int j in claimersIndex) {
          memberItemClaims[j] = memberItemClaims[j]! + amountPerClaimer;
        }
      }
    }
    
    double totalTaxPerMember = 0.0;
    if (widget.billData.numberOfMembers > 0) {
      totalTaxPerMember = widget.billData.taxAmount / widget.billData.numberOfMembers;
    }

    for (int j = 0; j < widget.billData.numberOfMembers; j++) {
      double totalOwed = memberItemClaims[j]! + totalTaxPerMember;
      _memberResults[j].amountOwed = totalOwed;
    }
    
    setState(() {});
  }
  
  // Baris Data Item
  List<TableRow> _buildDataRows() {
    return widget.billData.items.asMap().entries.map((entry) {
      int itemIndex = entry.key;
      BillItem item = entry.value;

      List<Widget> cells = [
        // Cell 1: Item Name
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: Colors.grey.shade300))),
          child: Text(item.name, style: const TextStyle(fontSize: 12)),
        ),
        // Cell 2: Item Price
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: Colors.grey.shade300))),
          child: Text(_formatRupiah(item.subtotal), textAlign: TextAlign.right, style: const TextStyle(fontSize: 12)),
        ),
      ];

      // Cell 3..N: Checkboxes for each person
      for (int memberIndex = 0; memberIndex < widget.billData.numberOfMembers; memberIndex++) {
        cells.add(
          Container(
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(color: Colors.grey.shade50, border: Border(right: BorderSide(color: Colors.grey.shade300))),
            child: Center(
              child: Checkbox(
                value: _claimStatus[itemIndex][memberIndex],
                onChanged: (bool? value) {
                  setState(() {
                    _claimStatus[itemIndex][memberIndex] = value!;
                    _calculateSplit();
                  });
                },
                activeColor: Colors.green,
              ),
            ),
          ),
        );
      }

      return TableRow(
        // Border diatur per cell untuk kontrol yang lebih baik
        children: cells,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembagian Split Bill')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Centang item yang diklaim oleh setiap orang:', 
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)
              ),
              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ClipRRect( 
                  borderRadius: BorderRadius.circular(8.0),
                  child: Table(
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: {
                      0: const IntrinsicColumnWidth(), 
                      1: const IntrinsicColumnWidth(), 
                      for (int i = 2; i < widget.billData.numberOfMembers + 2; i++)
                        i: const IntrinsicColumnWidth(),
                    },
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(color: Colors.green),
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Item Dibeli', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Harga', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                          for (int i = 0; i < widget.billData.numberOfMembers; i++)
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                'Orang ke ${i + 1}', 
                                textAlign: TextAlign.center, 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      // Data Rows
                      ..._buildDataRows(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              
              const Text('Ringkasan Tagihan Sementara:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              
              // Ringkasan Pembagian Tagihan Sementara
              ..._memberResults.map((result) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(result.name),
                      Text(_formatRupiah(result.amountOwed)),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () {
            _calculateSplit(); 
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ConfirmationScreen(memberResults: _memberResults),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Lihat Hasil Akhir', style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
      ),
    );
  }

  String _formatRupiah(double amount) {
    return 'Rp${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}