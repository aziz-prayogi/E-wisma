import 'package:flutter/material.dart';
import '../../services/room_service.dart';

class AddRoomScreen extends StatefulWidget {
  final int branchId;
  final String branchName;

  const AddRoomScreen({super.key, required this.branchId, required this.branchName});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberController = TextEditingController();
  final _priceController = TextEditingController();
  
  bool _isLoading = false;

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    bool isSuccess = await RoomService.createRoom(
      branchId: widget.branchId,
      roomNumber: _roomNumberController.text,
      pricePerMonth: int.parse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')), // Bersihkan format angka
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamar berhasil ditambahkan!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true); // Kembali sambil kirim sinyal 'true' buat refresh
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menambahkan kamar.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tambah Kamar - ${widget.branchName}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _roomNumberController,
                decoration: const InputDecoration(labelText: 'Nomor Kamar (ex: A-01)', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Nomor kamar wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga per Bulan (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
                validator: (value) => value!.isEmpty ? 'Harga wajib diisi' : null,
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
                    : const Text('Simpan Kamar', style: TextStyle(fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}