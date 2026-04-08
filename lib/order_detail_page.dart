import 'package:flutter/material.dart';
import 'dart:io';
import 'db_helper.dart';
import 'package:intl/intl.dart'; // Library untuk format mata uang

class OrderDetailPage extends StatelessWidget {
  final Map<String, dynamic> order;
  final DatabaseHelper dbHelper;
  const OrderDetailPage({super.key, required this.order, required this.dbHelper});

  Future<Map<String, dynamic>?> _getVenue() async {
    // Mengambil data detail venue berdasarkan ID yang tersimpan di order
    return await dbHelper.getVenueById(order['venueId'] ?? 0);
  }

  // Fungsi untuk format angka ke Rupiah (Ribuan)
  String _formatCurrency(dynamic amount) {
    double value = 0.0;
    if (amount is double) value = amount;
    if (amount is int) value = amount.toDouble();
    if (amount is String) value = double.tryParse(amount) ?? 0.0;

    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'IDR ',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _getVenue(),
        builder: (context, snapshot) {
          final venue = snapshot.data;
          final String imgPath = venue?['imageUrl'] ?? '';
          final String facilities = venue?['facilities'] ?? 'No Facilities';

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                backgroundColor: const Color(0xFF914350),
                flexibleSpace: FlexibleSpaceBar(
                  background: (imgPath.isNotEmpty && File(imgPath).existsSync())
                      ? Image.file(File(imgPath), fit: BoxFit.cover)
                      : Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, size: 100, color: Colors.white),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order['eventName'] ?? '',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(venue?['location'] ?? 'Location not set',
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // --- CHIPS: Capacity & Facilities ---
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildChip(Icons.people, "${venue?['capacity'] ?? 0} Capacity"),
                            const SizedBox(width: 10),
                            _buildChip(Icons.layers, facilities), 
                          ],
                        ),
                      ),

                      const Divider(height: 40),
                      const Text("Wedding Detail",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      
                      // Menampilkan Detail Lengkap (Termasuk Tanggal & Waktu)
                      _buildDetailRow("Order ID", order['orderID']),
                      _buildDetailRow("Event Date", order['eventDate']), 
                      _buildDetailRow("Event Time", order['eventTime']), 
                      _buildDetailRow("Bride Name", order['brideName']),
                      _buildDetailRow("Groom Name", order['groomName']),
                      _buildDetailRow("Total Budget", _formatCurrency(order['budget'])), // Format Ribuan
                      _buildDetailRow("Order Status", order['status']),
                      
                      const SizedBox(height: 25),
                      const Text("Notes / Description",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        (order['description'] == null || order['description'] == "") 
                        ? "No additional notes provided." 
                        : order['description'], 
                        style: const TextStyle(color: Colors.grey, height: 1.5)
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }

  // Widget untuk membuat Chip (Capacity & Facilities)
  Widget _buildChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA), 
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF914350)),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // Widget untuk membuat baris detail label : value
  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              value ?? '-', 
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}