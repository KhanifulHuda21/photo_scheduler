import 'package:flutter/material.dart';
import '../../services/client_service.dart';

class ClientFormPage extends StatefulWidget {
  final Map<String, dynamic>? client;
  const ClientFormPage({super.key, this.client});

  @override
  State<ClientFormPage> createState() => _ClientFormPageState();
}

class _ClientFormPageState extends State<ClientFormPage> {
  final service = ClientService();

  final namaCtrl = TextEditingController();
  final noHpCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final paketCtrl = TextEditingController();
  final vendorMuaCtrl = TextEditingController();
  final vendorDekorCtrl = TextEditingController();

  DateTime? tanggal;

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      namaCtrl.text = widget.client!['nama'] ?? '';
      noHpCtrl.text = widget.client!['no_hp'] ?? '';
      alamatCtrl.text = widget.client!['alamat'] ?? '';
      paketCtrl.text = widget.client!['paket_foto'] ?? '';
      vendorMuaCtrl.text = widget.client!['vendor_makeup'] ?? '';
      vendorDekorCtrl.text = widget.client!['vendor_dekorasi'] ?? '';
      tanggal = widget.client!['tanggal_acara'] != null
          ? DateTime.parse(widget.client!['tanggal_acara'])
          : null;
    }
  }

  Future<void> pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: tanggal ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() => tanggal = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client == null ? 'Tambah Klien' : 'Edit Klien'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            TextField(
              controller: noHpCtrl,
              decoration: const InputDecoration(labelText: 'No HP'),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: alamatCtrl,
              decoration: const InputDecoration(labelText: 'Alamat'),
            ),
            TextField(
              controller: paketCtrl,
              decoration: const InputDecoration(labelText: 'Paket Foto'),
            ),
            TextField(
              controller: vendorMuaCtrl,
              decoration: const InputDecoration(labelText: 'Vendor MUA'),
            ),
            TextField(
              controller: vendorDekorCtrl,
              decoration: const InputDecoration(labelText: 'Vendor Dekorasi'),
            ),

            const SizedBox(height: 12),

            /// TANGGAL ACARA
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(
                tanggal == null
                    ? 'Pilih Tanggal Acara'
                    : 'Tanggal: ${tanggal!.toIso8601String().substring(0, 10)}',
              ),
              onPressed: pilihTanggal,
            ),

            const SizedBox(height: 24),

            /// SIMPAN
            ElevatedButton(
              onPressed: () async {
                if (namaCtrl.text.isEmpty || tanggal == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nama & tanggal wajib diisi'),
                    ),
                  );
                  return;
                }

                final data = {
                  'nama': namaCtrl.text,
                  'no_hp': noHpCtrl.text,
                  'alamat': alamatCtrl.text,
                  'paket_foto': paketCtrl.text,
                  'vendor_makeup': vendorMuaCtrl.text,
                  'vendor_dekorasi': vendorDekorCtrl.text,
                  'tanggal_acara': tanggal!.toIso8601String(),
                };

                if (widget.client == null) {
                  await service.addClient(data);
                } else {
                  await service.updateClient(
                    widget.client!['id'],
                    data,
                  );
                }

                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
