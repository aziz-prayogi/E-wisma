
import 'package:flutter/material.dart';
import 'package:sewa_kontrakan/features/admin/add_branch_screen.dart';
import 'package:sewa_kontrakan/features/admin/edit_branch_screen.dart';
import 'package:sewa_kontrakan/features/admin/manage_rooms_screen.dart';
import 'package:sewa_kontrakan/models/room_model.dart';
import 'package:sewa_kontrakan/services/branch_service.dart';
import 'package:sewa_kontrakan/services/room_service.dart';


class AdminPropertyTab extends StatefulWidget {
  const AdminPropertyTab({super.key});

  @override
  State<AdminPropertyTab> createState() => _AdminPropertyTabState();
}

class _AdminPropertyTabState extends State<AdminPropertyTab> {
  late Future<List<dynamic>> _branchesFuture;

  @override
  void initState() {
    super.initState();
    _refreshBranches();
  }

  void _refreshBranches() {
    setState(() {
      _branchesFuture = BranchService.getBranches(); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshBranches();
        },
        child: FutureBuilder<List<dynamic>>(
          future: _branchesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.black));
            }

            if (snapshot.hasError) {
              return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
            }

            final branches = snapshot.data ?? [];

            if (branches.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 300),
                  Center(child: Text('Belum ada cabang kontrakan. Silakan tambah.', style: TextStyle(color: Colors.grey))),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: branches.length,
              itemBuilder: (context, index) {
                final branch = branches[index];
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  color: const Color(0xFFF9F9F9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.black12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              branch.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    
                                    builder: (context) => EditBranchScreen(branch: branch), 
                                  ),
                                ).then((_) => _refreshBranches()); // Refresh otomatis pas balik
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                              onPressed: () async {
                                // 1. Tampilkan Pop-up dan TUNGGU jawabannya (true / false)
                                final bool? confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext dialogContext) => AlertDialog(
                                    title: const Text('Hapus Cabang?'),
                                    content: Text('Yakin mau menghapus cabang ${branch.name}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(dialogContext, false), // Kalau batal, kirim false
                                        child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red, 
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () => Navigator.pop(dialogContext, true), // Kalau yakin, kirim true
                                        child: const Text('Ya, Hapus'),
                                      ),
                                    ],
                                  ),
                                );                               
                                if (confirm == true) {
                                  bool success = await BranchService.deleteBranch(branch.id);
                                  if (!mounted) return;
                                  if (success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Cabang berhasil dihapus!'), 
                                        backgroundColor: Colors.green
                                      ),
                                    );
                                    _refreshBranches(); 
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Gagal menghapus cabang.'), 
                                        backgroundColor: Colors.red
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                branch.address,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Divider(color: Colors.black12),
                        ),
                        FutureBuilder<List<RoomModel>>(
                          future: RoomService.getRoomsByBranch(branch.id),
                          builder: (context, roomSnapshot) {
                            if (roomSnapshot.connectionState == ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                              );
                            }

                            // deklarasi awal
                            int totalRooms = 0;
                            int availableRooms = 0;
                            int occupiedRooms = 0;

                            if (roomSnapshot.hasData) {
                              final rooms = roomSnapshot.data!;
                              totalRooms = rooms.length;
                              // hitung yang statusnya 'available'
                              availableRooms = rooms.where((r) => r.status == 'available').length;
                              // sisanya berarti terisi/booked
                              occupiedRooms = totalRooms - availableRooms;
                            }

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatColumn('Total Kamar', totalRooms.toString(), Colors.black),
                                _buildStatColumn('Terisi', occupiedRooms.toString(), Colors.black54),
                                _buildStatColumn('Kosong', availableRooms.toString(), Colors.green),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ManageRoomsScreen(
                                    branchId: branch.id, 
                                    branchName: branch.name, 
                                  ),
                                ),
                              );
                            },
                            child: const Text('Kelola Kamar'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Cabang'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddBranchScreen(),
            ),
          ).then((value) {
            _refreshBranches();
          });
        },
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
