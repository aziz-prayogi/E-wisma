import 'package:flutter/material.dart';
import '../../services/coupon_service.dart';

class AddCouponScreen extends StatefulWidget {
  const AddCouponScreen({super.key});

  @override
  State<AddCouponScreen> createState() => _AddCouponScreenState();
}

class _AddCouponScreenState extends State<AddCouponScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _valueController = TextEditingController();
  
  String _discountType = 'percentage'; // Default tipe diskon
  DateTime? _selectedDate;
  bool _isLoading = false;

  // Fungsi untuk memunculkan kalender bawaan Flutter
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)), // Default 1 bulan dari sekarang
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal kadaluarsa dulu!'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Format tanggal manual ke YYYY-MM-DD biar Golang nggak ngambek
    String formattedDate = "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";

    // === INI DIA YANG NEMBAK API POST KE GOLANG ===
    bool isSuccess = await CouponService.createCoupon(
      code: _codeController.text,
      discountType: _discountType,
      discountValue: int.parse(_valueController.text.replaceAll(RegExp(r'[^0-9]'), '')),
      expiryDate: formattedDate,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kupon berhasil ditambahkan!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true); // Tutup layar dan kembali ke dashboard
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menambahkan kupon.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Kupon Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Kode Kupon (Contoh: MABASPECIAL)', 
                  border: OutlineInputBorder()
                ),
                validator: (value) => value!.isEmpty ? 'Kode kupon wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              
              // Dropdown untuk milih tipe diskon (Persen atau Nominal Fixed)
              DropdownButtonFormField<String>(
                value: _discountType,
                decoration: const InputDecoration(labelText: 'Tipe Diskon', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'percentage', child: Text('Persentase (%)')),
                  DropdownMenuItem(value: 'fixed', child: Text('Nominal Rupiah (Rp)')),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    _discountType = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _discountType == 'percentage' ? 'Besaran Persen (1-100)' : 'Potongan Harga (Rp)', 
                  border: const OutlineInputBorder()
                ),
                validator: (value) => value!.isEmpty ? 'Nilai diskon wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Tombol Pilih Tanggal Kadaluarsa
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Kadaluarsa',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_selectedDate == null 
                          ? 'Pilih Tanggal' 
                          : "${_selectedDate!.day}-${_selectedDate!.month}-${_selectedDate!.year}"),
                      const Icon(Icons.calendar_today, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                  onPressed: _isLoading ? null : _submitData,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('Simpan Kupon', style: TextStyle(fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}