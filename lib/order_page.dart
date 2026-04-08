import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'dart:io';
import 'order_detail_page.dart';
import 'package:intl/intl.dart';

class OrderListPage extends StatefulWidget {
  final DatabaseHelper dbHelper;
  const OrderListPage({super.key, required this.dbHelper});

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  final _eventNmCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _brideCtrl = TextEditingController();
  final _groomCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  String _searchQuery = "";
  int? _selectedVenueId;
  String _status = 'Active';

  String _formatCurrency(dynamic amount) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
    return formatter.format(double.tryParse(amount.toString()) ?? 0);
  }

  void _showOrderForm({bool isEdit = false, Map<String, dynamic>? existingOrder}) async {
    if (isEdit && existingOrder != null) {
      _eventNmCtrl.text = existingOrder['eventName'] ?? '';
      _dateCtrl.text = existingOrder['eventDate'] ?? '';
      _timeCtrl.text = existingOrder['eventTime'] ?? '';
      _descCtrl.text = existingOrder['description'] ?? '';
      _brideCtrl.text = existingOrder['brideName'] ?? '';
      _groomCtrl.text = existingOrder['groomName'] ?? '';
      _budgetCtrl.text = existingOrder['budget']?.toString() ?? '';
      _selectedVenueId = existingOrder['venueId'];
      _status = existingOrder['status'] ?? 'Active';
    } else {
      _clearFields();
    }

    List<Map<String, dynamic>> venues = await widget.dbHelper.queryVenues();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, 
            top: 20, left: 24, right: 24
          ),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 60, height: 6, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 25),
              Text(isEdit ? "Edit Wedding Order" : "New Wedding Order", 
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF914350))),
              const SizedBox(height: 25),
              
              _buildField(_eventNmCtrl, "Event Name", icon: Icons.celebration),

              // --- DROPDOWN VENUE (ANTI GARIS KUNING / OVERFLOW) ---
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // Padding ditambah biar lega
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: _selectedVenueId,
                    hint: const Row(
                      children: [
                        Icon(Icons.location_city, color: Color(0xFF914350), size: 24),
                        SizedBox(width: 15),
                        Text("Select Venue", style: TextStyle(fontSize: 16, color: Colors.black54)),
                      ],
                    ),
                    itemHeight: null, // Dibuat null supaya tinggi menyesuaikan isi secara otomatis
                    menuMaxHeight: 400, // Membatasi tinggi menu dropdown saat dibuka
                    items: venues.map((v) {
                      return DropdownMenuItem<int>(
                        value: v['id'] as int,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12), // Memberi ruang antar item
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: (v['imageUrl'] != null && File(v['imageUrl']).existsSync())
                                    ? Image.file(File(v['imageUrl']), width: 80, height: 80, fit: BoxFit.cover)
                                    : Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.image, size: 30)),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min, // Biar gak maksa menu jadi tinggi banget
                                  children: [
                                    Text(v['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 4),
                                    Text("${v['location']}", style: TextStyle(fontSize: 13, color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 2),
                                    Text("Capacity: ${v['capacity']} pax", style: const TextStyle(fontSize: 12, color: Color(0xFF914350), fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setModalState(() => _selectedVenueId = val),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: GestureDetector(onTap: () => _selectDate(context, setModalState), child: AbsorbPointer(child: _buildField(_dateCtrl, "Date", icon: Icons.calendar_today)))),
                  const SizedBox(width: 15),
                  Expanded(child: GestureDetector(onTap: () => _selectTime(context, setModalState), child: AbsorbPointer(child: _buildField(_timeCtrl, "Time", icon: Icons.access_time)))),
                ],
              ),
              _buildField(_brideCtrl, "Bride Name", icon: Icons.female),
              _buildField(_groomCtrl, "Groom Name", icon: Icons.male),
              _buildField(_budgetCtrl, "Budget", isNumber: true, icon: Icons.payments_outlined),
              
              const SizedBox(height: 10),
              const Text("Order Status", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ['Active', 'Complete', 'Canceled'].map((s) => Row(
                  children: [
                    Radio<String>(value: s, groupValue: _status, activeColor: const Color(0xFF914350), onChanged: (v) => setModalState(() => _status = v!)),
                    Text(s, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 10),
                  ],
                )).toList(),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF914350), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), 
                    padding: const EdgeInsets.symmetric(vertical: 20) 
                  ),
                  onPressed: () async {
                    if (_selectedVenueId == null) return;
                    final data = {
                      'eventName': _eventNmCtrl.text,
                      'eventDate': _dateCtrl.text,
                      'eventTime': _timeCtrl.text,
                      'venueId': _selectedVenueId,
                      'brideName': _brideCtrl.text,
                      'groomName': _groomCtrl.text,
                      'budget': double.tryParse(_budgetCtrl.text) ?? 0.0,
                      'status': _status,
                      'description': _descCtrl.text,
                    };
                    if (isEdit) {
                      await widget.dbHelper.updateOrder(existingOrder!['id'], data);
                    } else {
                      data['orderID'] = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                      await widget.dbHelper.insertOrder(data);
                    }
                    if (mounted) { Navigator.pop(context); setState(() {}); }
                  },
                  child: Text(isEdit ? "UPDATE ORDER" : "CREATE ORDER", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ),
              const SizedBox(height: 30),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showOrderForm(),
        backgroundColor: const Color(0xFFD46A76),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: widget.dbHelper.queryOrders(),
          builder: (context, snapshot) {
            final allOrders = snapshot.data ?? [];
            final orders = allOrders.where((o) {
              final q = _searchQuery.toLowerCase();
              return o['eventName'].toLowerCase().contains(q) || 
                     o['brideName'].toLowerCase().contains(q);
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Center(
                  child: Text("Sinamot Wedding", 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF914350))),
                ),
                const SizedBox(height: 20),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: "Search bride or event...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      const Text("Wedding Records", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text("${orders.length} found", style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                Expanded(
                  child: orders.isEmpty 
                    ? const Center(child: Text("No records found", style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final item = orders[index];
                          return FutureBuilder<Map<String, dynamic>?>(
                            future: widget.dbHelper.getVenueById(item['venueId'] ?? 0),
                            builder: (context, vSnap) {
                              final venue = vSnap.data;
                              return _buildOrderCard(item, venue);
                            },
                          );
                        },
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> item, Map<String, dynamic>? venue) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrderDetailPage(order: item, dbHelper: widget.dbHelper))),
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                child: (venue != null && venue['imageUrl'] != '' && File(venue['imageUrl']).existsSync())
                    ? Image.file(File(venue['imageUrl']), width: 110, height: 135, fit: BoxFit.cover)
                    : Container(width: 110, height: 135, color: Colors.grey[200], child: const Icon(Icons.apps, color: Colors.grey)),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSmallStatus(item['status']),
                          Text(item['eventDate'], style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(item['eventName'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text("${item['brideName']} & ${item['groomName']}", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatCurrency(item['budget']), style: const TextStyle(color: Color(0xFF914350), fontWeight: FontWeight.bold, fontSize: 13)),
                          GestureDetector(
                            onTap: () => _showOrderForm(isEdit: true, existingOrder: item),
                            child: const Icon(Icons.edit_note, size: 24, color: Color(0xFF914350)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmallStatus(String status) {
    Color color = status == 'Active' ? Colors.blue : (status == 'Complete' ? Colors.green : Colors.red);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, {bool isNumber = false, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 22, color: const Color(0xFF914350)),
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, StateSetter setModalState) async {
    final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2101));
    if (picked != null) setModalState(() => _dateCtrl.text = DateFormat('dd MMM yyyy').format(picked));
  }

  Future<void> _selectTime(BuildContext context, StateSetter setModalState) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setModalState(() => _timeCtrl.text = picked.format(context));
  }

  void _clearFields() {
    _eventNmCtrl.clear(); _dateCtrl.clear(); _timeCtrl.clear(); _brideCtrl.clear(); _groomCtrl.clear(); _budgetCtrl.clear(); _descCtrl.clear();
    _selectedVenueId = null; _status = 'Active';
  }
}