import 'package:flutter/material.dart';

import '../../services/client_service.dart';
import '../../services/booking_service.dart';
import '../../services/finance_service.dart';
import '../../services/notification_service.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final clientService = ClientService();
  final bookingService = BookingService();
  final financeService = FinanceService();

  List<Map<String, dynamic>> clients = [];
  Map<String, dynamic>? selectedClient;

  final hargaCtrl = TextEditingController();
  final dpCtrl = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    clients = await clientService.getClients();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            /// CLIENT
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(
                labelText: 'Client',
                border: OutlineInputBorder(),
              ),
              items: clients.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(c['nama']),
                );
              }).toList(),
              onChanged: (v) => setState(() => selectedClient = v),
            ),

            const SizedBox(height: 12),

            _readOnlyField(
              label: 'Tanggal',
              value: selectedClient?['tanggal_acara'],
            ),

            const SizedBox(height: 12),

            _readOnlyField(
              label: 'Lokasi',
              value: selectedClient?['alamat'],
            ),

            const SizedBox(height: 12),

            _readOnlyField(
              label: 'Paket',
              value: selectedClient?['paket_foto'],
            ),

            const SizedBox(height: 12),

            /// HARGA
            TextField(
              controller: hargaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Paket',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            /// DP
            TextField(
              controller: dpCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'DP',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading ? null : _saveBooking,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Simpan Booking'),
            ),
          ],
        ),
      ),
    );
  }

  /// =============================
  /// SIMPAN BOOKING (FINAL)
  /// =============================
  Future<void> _saveBooking() async {
    if (selectedClient == null) return;

    setState(() => loading = true);

    try {
      final harga = int.parse(hargaCtrl.text);
      final dp = dpCtrl.text.isEmpty ? 0 : int.parse(dpCtrl.text);

      if (dp > harga) {
        throw Exception('DP tidak boleh lebih dari harga');
      }

      // 1️⃣ SIMPAN BOOKING (STATUS DEFAULT)
      final booking = await bookingService.addBooking(
        clientId: selectedClient!['id'],
        tanggal: selectedClient!['tanggal_acara'],
        lokasi: selectedClient!['alamat'],
      );

      // 2️⃣ SIMPAN KEUANGAN (AUTO STATUS)
      await financeService.addFinance(
        bookingId: booking['id'],
        harga: harga,
        dp: dp,
      );

      // 3️⃣ NOTIFIKASI
      final tanggalAcara =
          DateTime.parse(selectedClient!['tanggal_acara']);

      await NotificationService.scheduleBookingReminder(
        bookingId: booking['id'],
        clientName: selectedClient!['nama'],
        eventDate: tanggalAcara,
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Widget _readOnlyField({required String label, String? value}) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: value ?? '-'),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
