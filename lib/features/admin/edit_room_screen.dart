import 'package:flutter/material.dart';
import '../../services/room_service.dart';


class EditRoomScreen extends StatefulWidget {
  final dynamic room; // Menangkap data kamar

  const EditRoomScreen({super.key, required this.room});

  @override
  State<EditRoomScreen> createState() => _EditRoomScreenState();
}

class _EditRoomScreenState extends State<EditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _roomNumberController;
  late TextEditingController _priceController;
  late String _status;
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _roomNumberController = TextEditingController(text: widget.room['room_number']);
    _priceController = TextEditingController(text: widget.room['price_per_month'].toString());
    _status = widget.room['status'] ?? 'available';
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    bool isSuccess = await RoomService.updateRoom(
      id: widget.room['id'],
      roomNumber: _roomNumberController.text,
      pricePerMonth: int.parse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')),
      status: _status,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamar berhasil diupdate!'), backgroundColor: Colors.blue),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal update kamar.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Kamar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _roomNumberController,
                decoration: const InputDecoration(labelText: 'Nomor Kamar', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga per Bulan (Rp)', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status Kamar', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Kosong (Available)')),
                  DropdownMenuItem(value: 'occupied', child: Text('Terisi (Occupied)')),
                  DropdownMenuItem(value: 'maintenance', child: Text('Perbaikan (Maintenance)')),
                ],
                onChanged: (val) => setState(() => _status = val!),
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
                    : const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}