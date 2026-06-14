
import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import 'explore_branches_screen.dart'; 
import '../../services/rental_service.dart'; 
import '../../models/rental_model.dart';  
import '../../core/theme/app_theme.dart';
import 'unpaid_screen.dart';
import 'paid_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  late Future<List<RentalModel>> _rentalsFuture;

  @override
  void initState() {
    super.initState();
    _rentalsFuture = RentalService.getMyRentals();
  }

  Future<void> _refreshData() async {
    setState(() {
      _rentalsFuture = RentalService.getMyRentals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundGray, // Warna dasar dari AppTheme
        appBar: AppBar(
          backgroundColor: AppTheme.pureWhite,
          foregroundColor: AppTheme.primaryBlack,
          elevation: 0,
          title: const Text('Tagihan Kontrakan', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.primaryBlack),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryBlack,
            labelColor: AppTheme.primaryBlack,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Belum Lunas'),
              Tab(text: 'Riwayat Lunas'),
            ],
          ),
        ),
        
        body: FutureBuilder<List<RentalModel>>(
          future: _rentalsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppTheme.primaryBlack));
            }
            
            if (snapshot.hasError) {
              return Center(child: Text('Terjadi kesalahan: ${snapshot.error}', style: const TextStyle(color: AppTheme.textDarkGray)));
            }

            final rentals = snapshot.data ?? [];
            final unpaidRentals = rentals.where((r) => r.status == 'pending').toList();
            final paidRentals = rentals.where((r) => r.status == 'active' || r.status == 'completed').toList();

            return TabBarView(
              children: [
                RefreshIndicator(
                  color: AppTheme.primaryBlack,
                  onRefresh: _refreshData,
                  child: UnpaidTab(
                    unpaidRentals: unpaidRentals, // List yang khusus pending
                    allRentals: rentals,          // Kirim seluruh data (termasuk yang lunas) buat hitung bulan ke-berapa
                    onRefreshNeeded: _refreshData,
                  ),
                ),
                RefreshIndicator(
                  color: AppTheme.primaryBlack,
                  onRefresh: _refreshData,
                  child: PaidTab(
                    paidRentals: paidRentals,
                    allRentals: rentals,
                  ),
                ),
              ],
            );
          },
        ),

        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.primaryBlack,
          foregroundColor: AppTheme.pureWhite,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ExploreBranchesScreen(),
              ),
            );
          },
          icon: const Icon(Icons.search),
          label: const Text('Cari Kamar'),
        ),
      ),
    );
  }
}