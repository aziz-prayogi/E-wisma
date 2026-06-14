import 'package:flutter/material.dart';
import '../../models/branch_model.dart';
import '../../services/branch_service.dart';
import 'room_list_screen.dart'; // Nanti kita aktifkan untuk masuk ke daftar kamar

class ExploreBranchesScreen extends StatefulWidget {
  const ExploreBranchesScreen({super.key});

  @override
  State<ExploreBranchesScreen> createState() => _ExploreBranchesScreenState();
}

class _ExploreBranchesScreenState extends State<ExploreBranchesScreen> {
  late Future<List<BranchModel>> _branchesFuture;

  @override
  void initState() {
    super.initState();
    // Panggil API saat halaman dibuka
    _branchesFuture = BranchService.getBranches();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi Kontrakan'),
      ),
      body: FutureBuilder<List<BranchModel>>(
        future: _branchesFuture,
        builder: (context, snapshot) {
          // 1. Jika sedang loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }
          
          // 2. Jika terjadi error
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          // 3. Jika data berhasil ditarik tapi kosong
          final branches = snapshot.data ?? [];
          if (branches.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada cabang kontrakan yang tersedia.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // 4. Jika data ada, tampilkan dalam bentuk List
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: branches.length,
            itemBuilder: (context, index) {
              final branch = branches[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RoomListScreen(branch: branch),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ikon Bangunan
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.apartment, size: 40, color: Colors.black54),
                        ),
                        const SizedBox(width: 16),
                        
                        // Detail Cabang
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                branch.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                       branch.address,
                                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                branch.description,
                                style: const TextStyle(fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        
                        // Panah ke kanan
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Icon(Icons.chevron_right, color: Colors.grey),
                        )
                      ],
                    ),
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