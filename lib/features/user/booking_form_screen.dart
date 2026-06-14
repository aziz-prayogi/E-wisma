import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sewa_kontrakan/config/format_helper.dart';
import '../../services/rental_service.dart'; // Pastikan path import ini sesuai

class BookingFormScreen extends StatefulWidget {
  final int roomId; // Tambahan wajib untuk dikirim ke API Golang
  final String roomNumber;
  final int pricePerMonth;

  const BookingFormScreen({
    super.key,
    required this.roomId,
    required this.roomNumber,
    required this.pricePerMonth,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  int _selectedDuration = 1; // Default 1 bulan
  DateTime? _startDate;
  
  // State untuk KTP dan Loading
  File? _selectedKtp;
  bool _isSubmitting = false;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    int totalPrice = widget.pricePerMonth * _selectedDuration;
  
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulir Booking'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // INFO KAMAR
            Card(
              color: Colors.grey[100],
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.black12),
              ),
              child: ListTile(
                title: const Text('Kamar Pilihan', style: TextStyle(color: Colors.grey, fontSize: 12)),
                subtitle: Text(
                  widget.roomNumber,
                  style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                trailing: Text(
                  'Rp ${widget.pricePerMonth.toRupiah()} / bln',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // DURASI SEWA
            const Text('Durasi Sewa', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _selectedDuration,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('1 Bulan')),
                DropdownMenuItem(value: 3, child: Text('3 Bulan')), // Tambahan opsi 3 bulan
                DropdownMenuItem(value: 6, child: Text('6 Bulan')),
                DropdownMenuItem(value: 12, child: Text('12 Bulan')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedDuration = value;
                  });
                }
              },
            ),
            const SizedBox(height: 24),

            // TANGGAL MASUK
            const Text('Rencana Tanggal Masuk', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)), // Max booking 3 bulan ke depan
                );
                if (selected != null) {
                  setState(() {
                    _startDate = selected;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black38),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _startDate == null 
                          ? 'Pilih tanggal...' 
                          : '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}',
                      style: TextStyle(color: _startDate == null ? Colors.grey : Colors.black),
                    ),
                    const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // UPLOAD KTP
            const Text('Upload KTP (Wajib)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  setState(() {
                    _selectedKtp = File(image.path);
                  });
                }
              },
              child: Container(
                width: double.infinity,
                height: _selectedKtp == null ? 150 : 200,
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  border: Border.all(color: Colors.black26, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(8),
                ),
                // Jika KTP sudah dipilih, tampilkan gambarnya
                child: _selectedKtp != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _selectedKtp!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file, size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Tap untuk unggah foto KTP', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      // BOTTOM NAVIGATION BAR (TOTAL & SUBMIT)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.black12)),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Pembayaran', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(
                    'Rp ${totalPrice.toRupiah()}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: _isSubmitting 
                  ? null 
                  : () async {
                      // 1. Validasi Input
                      if (_startDate == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Mohon pilih tanggal masuk terlebih dahulu')),
                        );
                        return;
                      }
                      if (_selectedKtp == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Mohon unggah foto KTP untuk verifikasi')),
                        );
                        return;
                      }
                      
                      // 2. Set Loading
                      setState(() {
                        _isSubmitting = true;
                      });
                      
                      // 3. Tembak API Golang
                      bool isSuccess = await RentalService.createRental(
                        roomId: widget.roomId,
                        durationMonths: _selectedDuration,
                        totalPrice: totalPrice,
                        ktpImage: _selectedKtp!,
                      );
                      
                      if (!context.mounted) return;

                      setState(() {
                        _isSubmitting = false;
                      });

                      // 4. Handle Response
                      if (isSuccess) {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => AlertDialog(
                            title: const Text('booking berhasil! '),
                            content: const Text('pengajuan sewa anda telah dikirim. admin akan mengecek KTP Anda terlebih dahulu sebelum pembayaran dibuka.'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  // Tutup dialog dan kembali ke halaman utama (pop sampai root)
                                  Navigator.of(context).popUntil((route) => route.isFirst);
                                },
                                child: const Text('Ke Beranda'),
                              ),
                            ],
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gagal memproses sewa. Silakan coba lagi.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Kirim Pengajuan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}