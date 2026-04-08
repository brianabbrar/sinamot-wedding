import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'db_helper.dart';

class VenueListPage extends StatefulWidget {
  final DatabaseHelper dbHelper;
  const VenueListPage({super.key, required this.dbHelper});

  @override
  State<VenueListPage> createState() => _VenueListPageState();
}

class _VenueListPageState extends State<VenueListPage> {
  final _vNameCtrl = TextEditingController();
  final _vLocCtrl = TextEditingController();
  final _vCapCtrl = TextEditingController();
  final _vFacCtrl = TextEditingController(); // Controller Baru untuk Fasilitas
  final _searchCtrl = TextEditingController(); // Controller Baru untuk Search
  
  File? _selectedImage;
  String _searchQuery = "";

  // Fungsi Form (Bisa untuk Add atau Edit)
  void _showVenueForm({int? id, Map<String, dynamic>? existingData}) {
    if (existingData != null) {
      _vNameCtrl.text = existingData['name'] ?? '';
      _vLocCtrl.text = existingData['location'] ?? '';
      _vCapCtrl.text = existingData['capacity'] ?? '';
      _vFacCtrl.text = existingData['facilities'] ?? ''; // Load data fasilitas
      _selectedImage = (existingData['imageUrl'] != null && existingData['imageUrl'].isNotEmpty) 
          ? File(existingData['imageUrl']) : null;
    } else {
      _vNameCtrl.clear(); _vLocCtrl.clear(); _vCapCtrl.clear(); 
      _vFacCtrl.clear(); _selectedImage = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(builder: (context, setModalState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
        child: SingleChildScrollView( // Tambahkan scroll agar tidak overflow saat keyboard muncul
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(id == null ? "Add New Venue" : "Edit Venue", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: () async {
                final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (img != null) setModalState(() => _selectedImage = File(img.path));
              },
              child: Container(
                height: 120, width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                child: _selectedImage == null 
                  ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey) 
                  : ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.file(_selectedImage!, fit: BoxFit.cover)),
              ),
            ),
            const SizedBox(height: 15),
            _buildTextField(_vNameCtrl, "Venue Name"),
            const SizedBox(height: 10),
            _buildTextField(_vLocCtrl, "Location"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildTextField(_vCapCtrl, "Capacity", isNumber: true)),
              ],
            ),
            const SizedBox(height: 10),
            _buildTextField(_vFacCtrl, "Facilities (e.g. AC, Parking, Catering)", maxLines: 2),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF914350), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () async {
                  final data = {
                    'name': _vNameCtrl.text,
                    'location': _vLocCtrl.text,
                    'capacity': _vCapCtrl.text,
                    'facilities': _vFacCtrl.text, // Simpan data fasilitas
                    'rating': existingData?['rating'] ?? '5.0',
                    'imageUrl': _selectedImage?.path ?? ''
                  };

                  if (id == null) {
                    await widget.dbHelper.insertVenue(data);
                  } else {
                    await widget.dbHelper.updateVenue(id, data);
                  }
                  
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {});
                  }
                },
                child: Text(id == null ? "Save Venue" : "Update Venue", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ]),
        ),
      )),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, {bool isNumber = false, int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showVenueForm(),
        backgroundColor: const Color(0xFFD46A76),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: widget.dbHelper.queryVenues(),
          builder: (context, snapshot) {
            // Filter data berdasarkan query pencarian
            final allVenues = snapshot.data ?? [];
            final venues = allVenues.where((v) {
              return v['name'].toLowerCase().contains(_searchQuery.toLowerCase()) || 
                     v['location'].toLowerCase().contains(_searchQuery.toLowerCase());
            }).toList();

            return Column(
              children: [
                const SizedBox(height: 20),
                const Center(child: Text("Sinamot Wedding", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF914350)))),
                const SizedBox(height: 20),
                
                // --- SEARCH BOX ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: "Search venue or location...",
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
                      const Text("Wedding Venues", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text("${venues.length} found", style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                
                Expanded(
                  child: venues.isEmpty 
                    ? const Center(child: Text("No venues found"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: venues.length,
                        itemBuilder: (context, index) {
                          final item = venues[index];
                          return Dismissible(
                            key: Key(item['id'].toString()),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (direction) async {
                              // DIALOG ARE YOU SURE
                              return await showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Delete Venue?"),
                                  content: Text("Are you sure you want to delete ${item['name']}?"),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              );
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 25),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete, color: Colors.white),
                                  Text("Delete", style: TextStyle(color: Colors.white, fontSize: 10))
                                ],
                              ),
                            ),
                            onDismissed: (direction) async {
                              await widget.dbHelper.deleteVenue(item['id']);
                              setState(() {});
                            },
                            child: GestureDetector(
                              onTap: () => _showVenueForm(id: item['id'], existingData: item),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                height: 135, // Tinggi sedikit ditambah untuk fasilitas
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                                child: Row(children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                                    child: (item['imageUrl'] == null || item['imageUrl'].isEmpty || !File(item['imageUrl']).existsSync()) 
                                      ? Container(width: 110, color: Colors.grey[300], child: const Icon(Icons.image)) 
                                      : Image.file(File(item['imageUrl']), width: 110, height: 135, fit: BoxFit.cover),
                                  ),
                                  Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(item['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1),
                                    const SizedBox(height: 2),
                                    Text(item['location'], style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1),
                                    const SizedBox(height: 5),
                                    // DISPLAY FASILITAS
                                    Text(
                                      "✨ ${item['facilities'] ?? 'No facilities listed'}", 
                                      style: TextStyle(fontSize: 10, color: Colors.blueGrey[700], fontStyle: FontStyle.italic),
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                    ),
                                    const Spacer(),
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: const Color(0xFFFFE4E6), borderRadius: BorderRadius.circular(5)),
                                        child: Text("${item['capacity']} pax", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF914350))),
                                      ),
                                      
                                    ]),
                                  ]))),
                                ]),
                              ),
                            ),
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
}