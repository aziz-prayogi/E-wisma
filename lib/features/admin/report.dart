import 'package:flutter/material.dart';
import 'package:sewa_kontrakan/core/theme/app_theme.dart';
import 'package:sewa_kontrakan/services/rental_service.dart';
import '../../config/format_helper.dart';
import '../../services/pdf_service.dart';

class AdminReportTab extends StatefulWidget {
  const AdminReportTab({super.key});

  @override
  State<AdminReportTab> createState() => _AdminReportTabState();
}

class _AdminReportTabState extends State<AdminReportTab> {
  late Future<Map<String, dynamic>> _reportFuture;

  @override
  void initState() {
    super.initState();
    _refreshReport();
  }

  void _refreshReport() {
    setState(() {
      _reportFuture = RentalService.getAdminReports();
    });
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _reportFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppTheme.backgroundGray,
            body: Center(child: CircularProgressIndicator(color: AppTheme.primaryBlack)),
          );
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!['success'] == false) {
          return Scaffold(
            backgroundColor: AppTheme.backgroundGray,
            body: Center(
              child: Text('Gagal memuat laporan', style: AppTheme.lightTheme.textTheme.bodyLarge),
            ),
          );
        }
        final data = snapshot.data!;
        final rentals = List.from(data['rentals']);
        rentals.sort((a, b) => a['id'].compareTo(b['id']));
        
        final totalRevenue = data['total_revenue'];
        return Scaffold(
          backgroundColor: AppTheme.backgroundGray, 
          body: RefreshIndicator(
            color: AppTheme.primaryBlack,
            onRefresh: () async => _refreshReport(),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlack,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Pendapatan Bersih',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${(totalRevenue as int).toRupiah()}',
                        style: const TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('Daftar Sewa & Penghuni', style: AppTheme.lightTheme.textTheme.titleLarge),
                const SizedBox(height: 12),
                
                if (rentals.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text('Belum ada data penyewaan.', style: TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  ...rentals.map((rental) {
                    bool isPaid = rental['status'] == 'active' || rental['status'] == 'completed';
                    
                    final user = rental['user'];
                    String namaPenyewa = user != null ? user['name'] ?? 'Penyewa' : 'Penyewa';
                    String noTelp = user != null ? user['phone'] ?? user['no_telp'] ?? '-' : '-';

                    final rentalsForThisRoom = rentals.where((r) => r['room_id'] == rental['room_id']).toList();
                    int bulanKe = rentalsForThisRoom.indexOf(rental) + 1;

                    DateTime startDate = DateTime.parse(rental['start_date'].toString());
                    int targetMonth = startDate.month + bulanKe;
                    int targetYear = startDate.year + (targetMonth - 1) ~/ 12;
                    targetMonth = (targetMonth - 1) % 12 + 1;
                    
                    String tglMulai = "${startDate.day.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.year}";
                    String tenggatWaktu = "${startDate.day.toString().padLeft(2, '0')}-${targetMonth.toString().padLeft(2, '0')}-$targetYear";
                    

                    return Card(
                      color: AppTheme.pureWhite,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppTheme.borderLightGray),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isPaid ? Icons.check_circle : Icons.pending_actions,
                            color: isPaid ? Colors.green : Colors.orange,
                          ),
                        ),
                        title: Text(
                          'Kamar #${rental['room_id']} (Bln $bulanKe) - $namaPenyewa', 
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mulai: $tglMulai', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 2),
                            Text(
                              'Tenggat: $tenggatWaktu', 
                              style: TextStyle(
                                color: isPaid ? Colors.grey : Colors.red, 
                                fontSize: 12, 
                                fontWeight: isPaid ? FontWeight.normal : FontWeight.w600
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '📞 Hub: $noTelp', 
                              style: const TextStyle(color: AppTheme.primaryBlack, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Tagihan: Rp ${(rental['total_price'] as int).toRupiah()}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isPaid ? AppTheme.primaryBlack : Colors.grey,
                              ),
                            ),
                            Text(
                              'Dibayar: Rp ${rental['amount_paid'] != null ? (rental['amount_paid'] as int).toRupiah() : 0}', 
                              style: const TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              isPaid ? 'Lunas' : 'Belum Lunas',
                              style: TextStyle(
                                color: isPaid ? Colors.green : Colors.orange, 
                                fontSize: 11, 
                                fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryBlack,
            foregroundColor: AppTheme.pureWhite,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Unduh PDF'),
            onPressed: () {
              PdfInvoiceService.generateReportPDF(
                rentals: rentals, 
                totalRevenue: totalRevenue,
              );
            },
          ),
        );
      },
    );
  }
}
