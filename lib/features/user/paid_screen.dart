

import 'package:flutter/material.dart';
import 'package:sewa_kontrakan/config/format_helper.dart';
import 'package:sewa_kontrakan/core/theme/app_theme.dart';
import 'package:sewa_kontrakan/models/rental_model.dart';


class PaidTab extends StatelessWidget {
  final List<RentalModel> paidRentals;
  final List<RentalModel> allRentals; // Menampung semua data sewa

  const PaidTab({super.key, required this.paidRentals, required this.allRentals});

  @override
  Widget build(BuildContext context) {
    if (paidRentals.isEmpty) {
      return const Center(child: Text('Belum ada riwayat pembayaran.', style: TextStyle(color: AppTheme.textDarkGray)));
    }

    // Urutkan data secara kronologis berdasarkan ID terkecil
    paidRentals.sort((a, b) => a.id.compareTo(b.id));
    allRentals.sort((a, b) => a.id.compareTo(b.id));

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: paidRentals.length,
      itemBuilder: (context, index) {
        final rental = paidRentals[index];
        String shortDate = rental.startDate.split('T')[0];

        final rentalsForThisRoom = allRentals.where((r) => r.roomId == rental.roomId).toList();
        int bulanKe = rentalsForThisRoom.indexOf(rental) + 1;
        // =========================================================

        return Card(
          color: AppTheme.backgroundGray, // Warna pembeda card lunas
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // UPDATE: Menampilkan nomor bulan ke-berapa yang sudah lunas bray
                    Text(
                      'Sewa Kamar #${rental.roomId} (Bulan ke-$bulanKe)',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDarkGray),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mulai: $shortDate',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    // UPDATE: Menambahkan .toRupiah() biar ada titiknya rapi
                    Text(
                      'Rp ${rental.totalPrice.toRupiah()}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.green),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}