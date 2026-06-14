import 'package:flutter/material.dart';
import 'package:sewa_kontrakan/config/format_helper.dart';
import '../../models/branch_model.dart';
import '../../models/room_model.dart';
import '../../services/room_service.dart';
import 'booking_form_screen.dart'; // Pastikan mengimport halaman form yang baru bray

class RoomListScreen extends StatefulWidget {
  final BranchModel branch;

  const RoomListScreen({super.key, required this.branch});

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  late Future<List<RoomModel>> _roomsFuture;

  @override
  void initState() {
    super.initState();
    _roomsFuture = RoomService.getRoomsByBranch(widget.branch.id);
  }

  // Fungsi untuk menyegarkan daftar kamar setelah kembali dari form booking
  void _refreshRooms() {
    setState(() {
      _roomsFuture = RoomService.getRoomsByBranch(widget.branch.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kamar di ${widget.branch.name}'),
      ),
      body: FutureBuilder<List<RoomModel>>(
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
            return const Center(
              child: Text(
                'Belum ada kamar di cabang ini.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              
              bool isAvailable = room.status == 'available';
              Color statusColor = isAvailable ? Colors.green : Colors.red;
              String statusText = isAvailable ? 'Tersedia' : 'Disewa / Booked';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.bed, size: 40, color: Colors.black54),
                      ),
                      const SizedBox(width: 16),
                      
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kamar ${room.roomNumber}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${(room.pricePerMonth).toRupiah()} / bulan',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: statusColor),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      if (isAvailable)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            // === SEKARANG LANGSUNG PINDAH HALAMAN KE FORM BOOKING ===
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingFormScreen(
                                  roomId: room.id,
                                  roomNumber: room.roomNumber,
                                  pricePerMonth: room.pricePerMonth,
                                ),
                              ),
                            ).then((_) {
                              // Saat user kembali dari halaman form booking, otomatis refresh daftar kamar
                              _refreshRooms();
                            });
                          },
                          child: const Text('Sewa'),
                        )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}