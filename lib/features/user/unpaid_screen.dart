import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sewa_kontrakan/config/format_helper.dart';
import 'package:sewa_kontrakan/core/theme/app_theme.dart';
import 'package:sewa_kontrakan/services/rental_service.dart';
import '../../models/rental_model.dart';  



class UnpaidTab extends StatelessWidget {
  final List<RentalModel> unpaidRentals;
  final List<RentalModel> allRentals;  
  final VoidCallback onRefreshNeeded;

  const UnpaidTab({
    super.key, 
    required this.unpaidRentals, 
    required this.allRentals, 
    required this.onRefreshNeeded,
  });

  void _showPaymentForm(BuildContext context, RentalModel rental) {
    final ImagePicker picker = ImagePicker();
    
    // 1. INPUT FORMATTER AWAL: Otomatis isi form pakai Sisa Tagihan + Format Titik Rupiah
    int sisaTagihan = rental.totalPrice - rental.amountPaid;
    final TextEditingController amountController = TextEditingController(text: sisaTagihan.toRupiah());
    
    File? selectedImage;
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: AppTheme.pureWhite, 
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) { // Mengubah nama menjadi sheetContext untuk menghindari context shadowing
        return StatefulBuilder(
          builder: (BuildContext statefulContext, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(statefulContext).viewInsets.bottom,
                left: 24, right: 24, top: 24,
              ),
              child: SingleChildScrollView( 
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Konfirmasi Pembayaran', style: AppTheme.lightTheme.textTheme.titleLarge),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppTheme.primaryBlack), 
                          onPressed: () => Navigator.pop(sheetContext) // Pakai sheetContext
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Text('Sewa Kamar ID: #${rental.roomId}', style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),

                    const Text('Nominal Yang Ditransfer', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDarkGray)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      // 2. INPUT FORMATTER REAL-TIME: Otomatis memunculkan titik ribuan saat user mengetik manual
                      inputFormatters: [
                        RupiahInputFormatter(),
                      ],
                      decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        hintText: 'Masukkan jumlah uang',
                      ), 
                    ),
                    const SizedBox(height: 24),

                    // Area Info Rekening
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundGray,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderLightGray),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Transfer ke rekening berikut:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          SizedBox(height: 8),
                          Text('BCA - 0123456789', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryBlack)),
                          Text('a.n. Kontrakan Dramaga Asri', style: TextStyle(color: AppTheme.textDarkGray)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ==========================================
                    // UPLOAD BUKTI TRANSFER
                    // ==========================================
                    const Text('Unggah Bukti Transfer', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDarkGray)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                        if (image != null) setState(() => selectedImage = File(image.path));
                      },
                      child: Container(
                        width: double.infinity,
                        height: 150,
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          border: Border.all(color: AppTheme.borderLightGray, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(selectedImage!, fit: BoxFit.cover, width: double.infinity),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('Tap untuk pilih foto', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ==========================================
                    // TOMBOL KIRIM PEMBAYARAN
                    // ==========================================
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: AppTheme.lightTheme.elevatedButtonTheme.style, 
                        onPressed: (selectedImage == null || isUploading) ? null : () async {
                          if (amountController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nominal wajib diisi!')));
                            return;
                          }

                          // 3. PEMBERSIH TITIK: Hapus titik rupiah agar kembali jadi integer murni sebelum dikirim ke Golang
                          String cleanAmount = amountController.text.replaceAll('.', '').trim();
                          int inputAmount = int.tryParse(cleanAmount) ?? 0;

                          setState(() => isUploading = true);

                          bool isSuccess = await RentalService.uploadPaymentProof(rental.id, inputAmount, selectedImage!);

                          if (!context.mounted) return;
                          setState(() => isUploading = false);

                          if (isSuccess) {
                            Navigator.pop(sheetContext); // Tutup BottomSheet pakai sheetContext
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Bukti terkirim! Menunggu konfirmasi admin.'), backgroundColor: Colors.green),
                            );
                            onRefreshNeeded(); // Refresh halaman utama
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gagal mengirim bukti transfer. Coba lagi.'), backgroundColor: Colors.red),
                            );
                          }
                        },
                        child: isUploading 
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppTheme.pureWhite, strokeWidth: 2))
                            : const Text('Kirim Pembayaran', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 24), 
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    if (unpaidRentals.isEmpty) {
      return const Center(child: Text('Yuk Mulai menyewa kontrakan dari kami', style: TextStyle(color: AppTheme.textDarkGray)));
    }

    // Mengurutkan data secara kronologis berdasarkan ID terkecil
    unpaidRentals.sort((a, b) => a.id.compareTo(b.id));
    allRentals.sort((a, b) => a.id.compareTo(b.id));
    final firstRental = unpaidRentals[0];
    final rentalsForThisRoomTotal = allRentals.where((r) => r.roomId == firstRental.roomId).toList();
    int totalMasaSewaBulan = rentalsForThisRoomTotal.length; 
    DateTime startDate = DateTime.parse(firstRental.startDate);
    int endMonth = startDate.month + totalMasaSewaBulan;
    int endYear = startDate.year + (endMonth - 1) ~/ 12;
    endMonth = (endMonth - 1) % 12 + 1;

    // Format tampilan biar rapi (DD-MM-YYYY)
    String tglMulai = "${startDate.day.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.year}";
    String tglBerakhir = "${startDate.day.toString().padLeft(2, '0')}-${endMonth.toString().padLeft(2, '0')}-$endYear";

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 16.0, right: 16.0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.pureWhite,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderLightGray),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(
                      'Mulai Sewa: $tglMulai',
                      style: const TextStyle(color: AppTheme.primaryBlack, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.event_busy, size: 14, color: Colors.red),
                    const SizedBox(width: 6),
                    // KODE TAMBAHAN BERAKHIRNYA MASA SEWA LU BRAY
                    Text(
                      'Berakhir Sewa: $tglBerakhir',
                      style: const TextStyle(color: AppTheme.textDarkGray, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: unpaidRentals.length,
            itemBuilder: (context, index) {
          
              final rental = unpaidRentals[index];
          
              final rentalsForThisRoom = allRentals.where((r) => r.roomId == rental.roomId).toList();
              int bulanKe = rentalsForThisRoom.indexOf(rental) + 1;
          
              final unpaidForThisRoom = unpaidRentals.where((r) => r.roomId == rental.roomId).toList();
              bool canPay = unpaidForThisRoom.indexOf(rental) == 0; 
          
          
              int sisaTagihan = rental.totalPrice - rental.amountPaid;
          
              return Card(
                color: AppTheme.pureWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppTheme.borderLightGray),
                ),
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // UPDATE: Menampilkan nomor bulan ke-berapa secara dinamis bray
                            Text(
                              'Sewa Kamar #${rental.roomId} (Bulan ke-$bulanKe)',
                              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            
                            if (rental.amountPaid > 0) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Sudah dicicil: Rp ${rental.amountPaid.toRupiah()}',
                                style: const TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                            
                            const SizedBox(height: 8),
                            Text(
                              'Rp ${sisaTagihan.toRupiah()}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.primaryBlack),
                            ),
          
                            if (!canPay) ...[
                              const SizedBox(height: 6),
                              const Row(
                                children: [
                                  Icon(Icons.lock, color: Colors.red, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'Lunasi bulan sebelumnya dahulu',
                                    style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ]
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canPay ? AppTheme.primaryBlack : Colors.grey[300],
                          foregroundColor: canPay ? AppTheme.pureWhite : Colors.grey[600],
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: canPay 
                            ? () => _showPaymentForm(context, rental)
                            : null, // Di Flutter, mengeset onPressed ke null otomatis men-disable tombol
                        child: const Text('Bayar'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
