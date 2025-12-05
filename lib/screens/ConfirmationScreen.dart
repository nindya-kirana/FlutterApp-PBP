import 'package:flutter/material.dart';
import '../models/bill.dart'; 

class ConfirmationScreen extends StatelessWidget {
  final List<MemberResult> memberResults;

  const ConfirmationScreen({super.key, required this.memberResults});

  @override
  Widget build(BuildContext context) {
    final totalTagihan = memberResults.fold(0.0, (sum, result) => sum + result.amountOwed);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Split Bill')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, size: 80, color: Colors.green), 
                    SizedBox(height: 16),
                    Text('Pembagian Tagihan Selesai', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 20),
                  ],
                ),
              ),

              const Text(
                'Jumlah Tagihan Keseluruhan:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text(
                _formatRupiah(totalTagihan),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              
              const Divider(height: 40),
              
              // Rincian Hasil Pembagian (Requirement 3)
              const Text('Rincian Tagihan Per Orang:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              // Daftar hasil: Orang ke N memiliki tagihan sekian
              ...memberResults.map((result) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${result.name}:', 
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                        ),
                        Text(
                          _formatRupiah(result.amountOwed), 
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRupiah(double amount) {
    return 'Rp${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}