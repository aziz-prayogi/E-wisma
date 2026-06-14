import 'package:flutter/material.dart';
import 'package:sewa_kontrakan/config/format_helper.dart';
import '../../models/room_model.dart';
import '../../services/room_service.dart';
import 'add_room_screen.dart';
import 'edit_room_screen.dart';

class ManageRoomsScreen extends StatefulWidget {
  final int branchId; // Tambahan ID cabang untuk fetch API
  final String branchName;

  const ManageRoomsScreen({
    super.key, 
    required this.branchId, 
    required this.branchName
  });

  @override
  State<ManageRoomsScreen> createState() => _ManageRoomsScreenState();
}

class _ManageRoomsScreenState extends State<ManageRoomsScreen> {
  late Future<List<RoomModel>> _roomsFuture;

  @override
  void initState() {
    super.initState();
    _refreshRooms();
  }

  void _refreshRooms() {
    setState(() {
      _roomsFuture = RoomService.getRoomsByBranch(widget.branchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kamar - ${widget.branchName}'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshRooms();
        },
        child: FutureBuilder<List<RoomModel>>(
          future: _roomsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.black));
            }

            if (snapshot.hasError) {
              return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
            }

            final rooms = snapshot.data ?? [];

            if (rooms.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 300),
                  Center(child: Text('Belum ada kamar di cabang ini.', style: TextStyle(color: Colors.grey))),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                
                // Cek ketersediaan data penyewa dari Model
                // (Jika backend Golang belum mengirimkan relasi data tenant, ini akan di-skip dengan aman)
                final String? currentTenant = null; 
                final String? upcomingTenant = null;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.black12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER: NAMA KAMAR & STATUS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              room.roomNumber,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            _buildStatusChip(room.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Rp ${room.pricePerMonth.toRupiah()} / bulan',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(color: Colors.black12),
                        ),

                        // INFORMASI PENYEWA SAAT INI (Akan muncul jika API mengirimkan data penyewa)
                        if (currentTenant != null) ...[
                          const Text('Penyewa Saat Ini:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 16),
                              const SizedBox(width: 8),
                              Text(currentTenant, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],

                        // INFORMASI PENYEWA BERIKUTNYA
                        if (upcomingTenant != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Akan Masuk Berikutnya:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 16),
                                    const SizedBox(width: 8),
                                    Text(upcomingTenant, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.grey),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditRoomScreen(room: room), // Kirim data kamar
                                  ),
                                ).then((_) => _refreshRooms()); // Refresh otomatis
                              },
                            ),

                            // TOMBOL HAPUS (Pakai logika Clean Pop-up yang kemaren kita buat)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () async {
                                final bool? confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus Kamar?'),
                                    content: Text('Yakin mau menghapus kamar ${room.roomNumber}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Ya, Hapus'),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  // Panggil service untuk mendelete kamar di Golang
                                  bool success = await RoomService.deleteRoom(room.id);
                                  
                                  if (!mounted) return; // Satpam pendeteksi halaman aktif
                                  
                                  if (success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Kamar berhasil dihapus!'), 
                                        backgroundColor: Colors.green
                                      ),
                                    );
                                    
                                    // ==========================================
                                    // 3. KUNCI OTOMATIS REFRESH DI SINI BRAY!
                                    // ==========================================
                                    _refreshRooms(); 
                                    // ==========================================
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Gagal menghapus kamar.'), 
                                        backgroundColor: Colors.red
                                      ),
                                    );
                                  }
                                }
                              }
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddRoomScreen(
                branchId: widget.branchId,     // Ambil dari variabel layar saat ini
                branchName: widget.branchName, // Ambil dari variabel layar saat ini
              ),
            ),
          ).then((_) => _refreshRooms()); // Refresh otomatis pas balik!
        },
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kamar'),
      ),
    );
  }

  // Fungsi bantuan untuk membuat label status berwarna
  Widget _buildStatusChip(String status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'available':
        bgColor = Colors.green[100]!;
        textColor = Colors.green[800]!;
        label = 'Kosong';
        break;
      case 'occupied':
        bgColor = Colors.grey[200]!;
        textColor = Colors.black87;
        label = 'Terisi';
        break;
      case 'booked':
        bgColor = Colors.orange[100]!;
        textColor = Colors.deepOrange;
        label = 'Di-booking';
        break;
      default:
        bgColor = Colors.grey[100]!;
        textColor = Colors.grey;
        label = status; // Jika ada status lain, tampilkan apa adanya
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}