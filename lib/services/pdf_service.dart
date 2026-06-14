import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfInvoiceService {
  
  // Helper lokal penambah titik ribuan rupiah
  static String _formatKeRupiah(int nomor) {
    return nomor.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  static Future<void> generateReportPDF({
    required List<dynamic> rentals,
    required int totalRevenue,
  }) async {
    final pdf = pw.Document();

    // =========================================================================
    // 1. LOGIKA UTAMA: AGGREGATION & GROUPING DATA PER ORANG / KAMAR
    // =========================================================================
    Map<String, Map<String, dynamic>> dataPerOrang = {};

    for (var rental in rentals) {
      String roomId = rental['room_id'].toString();
      var user = rental['user'];
      String userId = user != null ? user['id'].toString() : 'guest';
      
      // Bikin kunci unik gabungan ID Kamar dan ID User
      String keyKey = "${roomId}_$userId";

      int hargaBulan = int.tryParse(rental['total_price'].toString()) ?? 0;
      int dibayar = int.tryParse(rental['amount_paid'].toString()) ?? 0;

      if (!dataPerOrang.containsKey(keyKey)) {
        // Jika data orang/kamar ini belum terdaftar, kita buatkan wadah barunya bray
        dataPerOrang[keyKey] = {
          'room_id': rental['room_id'],
          'user': user,
          'cabang': rental['branch_name'] ?? rental['cabang'] ?? 'Dramaga Asri 1',
          'start_date': rental['start_date'],
          'harga_per_bulan': hargaBulan, // Nilai satu slot bulanan
          'total_akhir': hargaBulan,
          'yang_dilunasi': dibayar,
          'total_bulan': 1, // Hitung akumulasi masa sewa
        };
      } else {
        // Jika sudah ada, kita kumpulkan dan jumlahkan nominalnya ke atas bray!
        dataPerOrang[keyKey]!['total_akhir'] += hargaBulan;
        dataPerOrang[keyKey]!['yang_dilunasi'] += dibayar;
        dataPerOrang[keyKey]!['total_bulan'] += 1;
      }
    }

    
    List<Map<String, dynamic>> finalReportList = dataPerOrang.values.toList();
   
    finalReportList.sort((a, b) => (a['room_id'] ?? 0).compareTo(b['room_id'] ?? 0));

    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape, // Landscape biar muat lega kesamping
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            pw.Text(
              'LAPORAN KEUANGAN & DATA PENYEWAAN KONTRAKAN (PER ORANG)',
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Sistem Rekapitulasi Kolektif Kontrakan Dramaga Asri | Format Akuntansi',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 1.5, color: PdfColors.black),
            pw.SizedBox(height: 16),

            // TABEL KAS UTAMA
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              columnWidths: {
                0: const pw.FixedColumnWidth(25),  // No
                1: const pw.FlexColumnWidth(2.2), // Nama
                2: const pw.FlexColumnWidth(1.8), // No Telp
                3: const pw.FlexColumnWidth(1.8), // Cabang
                4: const pw.FixedColumnWidth(60),  // Kamar
                5: const pw.FlexColumnWidth(1.6), // Mulai Sewa
                6: const pw.FlexColumnWidth(1.4), // Masa Sewa
                7: const pw.FlexColumnWidth(1.8), // Harga Perbulan
                8: const pw.FlexColumnWidth(1.8), // Total Akhir
                9: const pw.FlexColumnWidth(1.8), // Yang Sudah Dilunasi
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey900),
                  children: [
                    _buildHeaderCell('No'),
                    _buildHeaderCell('Nama'),
                    _buildHeaderCell('No Telp'),
                    _buildHeaderCell('Cabang'),
                    _buildHeaderCell('Kamar'),
                    _buildHeaderCell('Mulai Sewa'),
                    _buildHeaderCell('Masa Sewa'),
                    _buildHeaderCell('Harga/Bln'),
                    _buildHeaderCell('Total Akhir'),
                    _buildHeaderCell('Dilunasi'),
                  ],
                ),
                
                ...finalReportList.asMap().entries.map((entry) {
                  int idx = entry.key + 1;
                  var rowData = entry.value;
                  
                  var user = rowData['user'];
                  String nama = user != null ? user['name'] ?? 'Penyewa' : 'Penyewa';
                  String telp = user != null ? user['phone'] ?? user['no_telp'] ?? '-' : '-';

                  String tglMulai = "-";
                  try {
                    DateTime startDate = DateTime.parse(rowData['start_date'].toString());
                    tglMulai = "${startDate.day.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.year}";
                  } catch (_) {
                    tglMulai = rowData['start_date'].toString().split('T')[0];
                  }

                  return pw.TableRow(
                    children: [
                      _buildDataCell(idx.toString(), align: pw.TextAlign.center),
                      _buildDataCell(nama),
                      _buildDataCell(telp, align: pw.TextAlign.center),
                      _buildDataCell(rowData['cabang']),
                      _buildDataCell('Kamar #${rowData['room_id']}', align: pw.TextAlign.center),
                      _buildDataCell(tglMulai, align: pw.TextAlign.center),
                      _buildDataCell('${rowData['total_bulan']} Bulan', align: pw.TextAlign.center), 
                      _buildDataCell('Rp ${_formatKeRupiah(rowData['harga_per_bulan'])}', align: pw.TextAlign.right),
                      _buildDataCell('Rp ${_formatKeRupiah(rowData['total_akhir'])}', align: pw.TextAlign.right),
                      _buildDataCell('Rp ${_formatKeRupiah(rowData['yang_dilunasi'])}', align: pw.TextAlign.right, isBold: true, color: PdfColors.green700),
                    ],
                  );
                }),
              ],
            ),
            
            // =========================================================================
            // SOLUSI TOTALAN: KELUARKAN DARI TABLE, BIKIN KOTAK TOTALAN MANDIRI DI BAWAHNYA
            // =========================================================================
            pw.SizedBox(height: 15),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
                border: pw.Border(
                  top: pw.BorderSide(color: PdfColors.black, width: 1.5),
                  bottom: pw.BorderSide(color: PdfColors.black, width: 1.5),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment:  pw.MainAxisAlignment.end,
                children: [
                  pw.Text(
                    'TOTAL PENDAPATAN BERSIH (TOTAL UANG MASUK):   ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.black),
                  ),
                  pw.Text(
                    'Rp ${_formatKeRupiah(totalRevenue)}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13, color: PdfColors.blue800),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    // Kirim data ke printer spooler HP bray
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Kontrakan_Kolektif_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  static pw.Widget _buildHeaderCell(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 8.5),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _buildDataCell(String text, {pw.TextAlign align = pw.TextAlign.left, bool isBold = false, PdfColor color = PdfColors.black}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, color: color),
        textAlign: align,
      ),
    );
  }
}