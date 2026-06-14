import 'package:flutter/material.dart';
import 'package:sewa_kontrakan/core/theme/app_theme.dart';
import 'package:sewa_kontrakan/services/admin_service.dart';
import '../../config/format_helper.dart'; // Pastikan path helper rupiah ini benar

class AdminHomeTab extends StatefulWidget {
  const AdminHomeTab({super.key});

  @override
  State<AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends State<AdminHomeTab> {
  bool _isLoading = true;
  List<dynamic> _pendingPayments = [];
  List<dynamic> _pendingBookings = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData(showFullLoading: true); // Pertama kali buka wajib loading penuh
  }

  Future<void> _loadDashboardData({bool showFullLoading = false}) async {
    if (showFullLoading) {
      setState(() => _isLoading = true);
    }
    
    final payments = await AdminService.getPendingPayments();
    final bookings = await AdminService.getPendingRentals();
    
    if (mounted) {
      setState(() {
        _pendingPayments = payments;
        _pendingBookings = bookings;
        _isLoading = false; // Mematikan loading
      });
    }
  }

  // Pop-up Cek Bukti Pembayaran
  void _showProofDialog(BuildContext context, Map<String, dynamic> payment) {
    String proofUrl = payment['receipt_url'] ?? 
                      payment['ReceiptURL'] ?? 
                      payment['receipt'] ?? '';
    
    if (proofUrl.startsWith('/')) {
      proofUrl = proofUrl.substring(1);
    }
    
    String fullImageUrl = 'http://10.0.2.2:8080/$proofUrl'; 

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.pureWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Bukti Transfer', style: AppTheme.lightTheme.textTheme.titleLarge),
                const SizedBox(height: 16),
                
                if (proofUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      fullImageUrl,
                      height: 350,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          height: 150,
                          child: Center(child: Text('Gagal memuat file gambar struk', style: TextStyle(color: Colors.grey))),
                        );
                      },
                    ),
                  )
                else
                  const SizedBox(
                    height: 100,
                    child: Center(child: Text('Nama file gambar kosong di database', style: TextStyle(color: Colors.grey))),
                  ),
                  
                const SizedBox(height: 24),
                
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.end, 
                    spacing: 8.0, 
                    runSpacing: 8.0, 
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext), 
                        child: const Text('Tutup', style: TextStyle(color: Colors.grey)),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        onPressed: () async {
                          Navigator.pop(dialogContext); 
                          bool success = await AdminService.verifyPayment(payment['id'], 'rejected');
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pembayaran Ditolak!'), backgroundColor: Colors.red),
                            );
                            _loadDashboardData();
                          }
                        }, 
                        child: const Text('Tolak'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: AppTheme.pureWhite),
                        onPressed: () async {
                          Navigator.pop(dialogContext); 
                          bool success = await AdminService.verifyPayment(payment['id'], 'verified');
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar( // <--- Aman pakai context utama
                              const SnackBar(content: Text('Pembayaran berhasil disetujui!'), backgroundColor: Colors.green),
                            );
                            _loadDashboardData(); // <--- SEKARANG INI PASTI JALAN BRAY!
                          }
                        },
                        child: const Text('Setujui'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Pop-up Detail Sewa Baru / KTP
  void _showBookingDetailDialog(BuildContext context, Map<String, dynamic> booking) {
    String ktpUrl = booking['ktp_url'] ?? booking['KtpURL'] ?? '';
    if (ktpUrl.startsWith('/')) {
      ktpUrl = ktpUrl.substring(1);
    }
    String fullImageUrl = 'http://10.0.2.2:8080/$ktpUrl'; 

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.pureWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cek Identitas (KTP)', style: AppTheme.lightTheme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Kamar ID: #${booking['room_id']} | Durasi: ${booking['duration_months'] ?? booking['duration'] ?? '-'} bln',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                
                if (ktpUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      fullImageUrl,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          height: 150,
                          child: Center(child: Text('Gagal memuat foto KTP', style: TextStyle(color: Colors.grey))),
                        );
                      },
                    ),
                  )
                else
                  const SizedBox(
                    height: 150,
                    child: Center(child: Text('Tidak ada foto KTP', style: TextStyle(color: Colors.grey))),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.end, 
                    spacing: 8.0,
                    runSpacing: 8.0, 
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext), 
                        child: const Text('Tutup', style: TextStyle(color: Colors.grey)),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        onPressed: () async {
                          Navigator.pop(dialogContext);
                          bool success = await AdminService.verifyRental(booking['id'], 'rejected');
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pengajuan Ditolak!'), backgroundColor: Colors.red),
                            );
                            _loadDashboardData(); // <--- JALAN SEMPURNA
                          }
                        }, 
                        child: const Text('Tolak'),
                      ),
                      ElevatedButton(
                        style: AppTheme.lightTheme.elevatedButtonTheme.style, // Pakai tombol hitam AppTheme
                        onPressed: () async {
                          Navigator.pop(dialogContext);
                          bool success = await AdminService.verifyRental(booking['id'], 'approved');
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('KTP Valid! Tagihan diteruskan ke User.'), backgroundColor: Colors.green),
                            );
                            _loadDashboardData(); // <--- JALAN SEMPURNA
                          }
                        },
                        child: const Text('KTP Valid'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryBlack));
    }
    return RefreshIndicator(
      color: AppTheme.primaryBlack,
      onRefresh: () => _loadDashboardData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.receipt_long, color: AppTheme.textDarkGray),
                SizedBox(width: 8),
                Text(
                  'Menunggu Verifikasi Pembayaran',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryBlack),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_pendingPayments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('Tidak ada pembayaran tertunda.', style: TextStyle(color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _pendingPayments.length,
                itemBuilder: (context, index) {
                  final payment = _pendingPayments[index];
                  int paymentAmount = int.tryParse(payment['amount'].toString()) ?? 0;

                  return Card(
                    color: AppTheme.pureWhite,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: AppTheme.borderLightGray),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text('Sewa ID: #${payment['rental_id']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlack)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Rp ${paymentAmount.toRupiah()}', style: const TextStyle(color: AppTheme.textDarkGray, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _showProofDialog(context, payment),
                        style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
                          padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
                        ),
                        child: const Text('Cek Bukti'),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 32),
            const Row(
              children: [
                Icon(Icons.person_add, color: AppTheme.textDarkGray),
                SizedBox(width: 8),
                Text(
                  'Pengajuan Sewa Baru (Cek KTP)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryBlack),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_pendingBookings.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('Tidak ada pengajuan sewa baru.', style: TextStyle(color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _pendingBookings.length,
                itemBuilder: (context, index) {
                  final booking = _pendingBookings[index];
                  int totalPrice = int.tryParse(booking['total_price'].toString()) ?? 0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    color: AppTheme.pureWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: AppTheme.borderLightGray),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Kamar ID #${booking['room_id']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryBlack)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange[50],
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                                ),
                                child: const Text(
                                  'Cek KTP',
                                  style: TextStyle(color: Colors.deepOrange, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Mulai: ${booking['start_date'].toString().split('T')[0]}', style: const TextStyle(color: AppTheme.textDarkGray)),
                          Text('Durasi: ${booking['duration_months'] ?? booking['duration'] ?? '-'} Bulan', style: const TextStyle(color: AppTheme.textDarkGray),),
                          Text('Total: Rp ${totalPrice.toRupiah()}', style: const TextStyle(color: AppTheme.textDarkGray, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
                                padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
                              ),
                              onPressed: () => _showBookingDetailDialog(context, booking),
                              child: const Text('Cek KTP & Detail'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}